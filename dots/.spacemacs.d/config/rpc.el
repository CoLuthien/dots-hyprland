;;; rpc.el --- tramp-rpc: fast, corruption-resistant remote access -*- lexical-binding: t; -*-

;; EXPERIMENTAL replacement for shell-based TRAMP on the heavy remote-dev
;; workflow (builder2).  Coexists with /ssh: -- opt in per file by using the
;; `rpc' method: /rpc:builder2:/path instead of /ssh:builder2:/path.
;;
;; Why: a /ssh: connection multiplexes every file op over ONE serial shell and
;; parses prompt-delimited *text* output.  A command abandoned mid-read (C-g, or
;; a `while-no-input' idle op) leaves stale prompt/exit markers in the channel,
;; so the next read desyncs -- the recurring
;;   'tramp_stat_file_attributes ... does not return a valid Lisp expression'
;; corruption, which cascades into a 100% CPU hang.  tramp-rpc instead talks to a
;; persistent Rust server over MessagePack-RPC with length-prefixed binary
;; framing (self-delimiting -> an interrupted message cannot desync the stream)
;; and supports batched/parallel requests, so vc/dired/git stay fast.
;;
;; Requirement: Tramp >= 2.8.1.4 (`garam/rpc-minimum-tramp-version').  Emacs 30.2
;; bundles 2.7.3, so a newer Tramp has to come from GNU ELPA -- which works by sitting
;; EARLIER on `load-path' than the built-in.  tramp-rpc itself is an ordinary
;; package (declared in `dotspacemacs-additional-packages', config/layers.el):
;; its Package-Requires pulls in that Tramp plus msgpack, and its autoloads
;; register the `rpc' method lazily.  The one thing package management cannot do
;; here is win the load-order race -- that is what the bootstrap below is for.
;;
;; To back this out: remove the two garam/setup-rpc* calls from init.el and drop
;; the tramp-rpc entry from config/layers.el.

(require 'cl-lib)

(defconst garam/rpc-minimum-tramp-version "2.8.1.4"
  "Oldest Tramp `tramp-rpc' accepts.  Emacs 30.2 bundles 2.7.3.")

(defun garam/rpc--elpa-tramp-directory ()
  "Return the ELPA `tramp' install directory, or nil when it is not installed."
  (configuration-layer/get-elpa-package-install-directory 'tramp))

(defun garam/rpc--install-elpa-tramp ()
  "Install `tramp' from GNU ELPA now and return its directory.
Signals when the package is unavailable or the install leaves no directory."
  (require 'package)
  (unless package--initialized
    (package-initialize 'noactivate))
  ;; Refresh unconditionally rather than only when `tramp' is missing from the
  ;; cache.  GNU ELPA serves only the current version of each package, so a
  ;; stale `archive-contents' names a tarball that has already been superseded
  ;; and the download 404s.  This path runs only when ELPA Tramp is absent
  ;; altogether, so the cost is paid once.
  (package-refresh-contents)
  ;; Install the archive descriptor, not the bare symbol: `package-install'
  ;; given a symbol asks for "any version", sees the built-in 2.7.3 and reports
  ;; the package as already installed without downloading anything.
  (let ((desc (cadr (assq 'tramp package-archive-contents)))
        ;; Take tramp-archive's handlers out of the way for the untar.  The
        ;; ELPA Tramp tarball ships test fixtures named foo.iso/, foo.zip and
        ;; foo.tar.gz; `tramp-archive-autoload-file-name-handler' claims those
        ;; names and rebinds `default-directory' to `temporary-file-directory'
        ;; (tramp-archive.el:381), so the `expand-file-name' in
        ;; `package-untar-buffer' resolves them under /tmp and the "everything
        ;; extracts into DIR" check fails with "does not untar cleanly".
        ;; Let-bound, so the handlers are back in place afterwards.
        (file-name-handler-alist
         (rassq-delete-all
          'tramp-archive-file-name-handler
          (rassq-delete-all
           'tramp-archive-autoload-file-name-handler
           (copy-sequence file-name-handler-alist)))))
    (unless desc
      (user-error "GNU ELPA has no `tramp' package"))
    (package-install desc 'dont-select)
    (or (garam/rpc--elpa-tramp-directory)
        (user-error "ELPA Tramp installed but its directory was not found"))))

(defun garam/rpc-shadow-builtin-tramp ()
  "Put the ELPA Tramp ahead of Emacs' built-in one on `load-path'.

package.el normally arranges this by itself, in `package-activate-all', which
Emacs 27+ runs before init.el -- early enough that nothing can `require' the
built-in Tramp first.  Spacemacs disables that (`package-enable-at-startup' is
nil in ~/.emacs.d/early-init.el) and activates packages itself, in
`configuration-layer//configure-packages', which is far too late.

So this runs from `configuration-layer-pre-load-hook' instead: the earliest
point where `package-user-dir' is already set (by
`configuration-layer/initialize') yet no layer file or package has been loaded,
so nothing has pulled in Tramp yet.  Spacemacs installs declared packages later
in the same function, so on a fresh machine Tramp is fetched here rather than
losing the race and costing a restart.  Any failure leaves the stock /ssh:
setup untouched instead of breaking startup."
  (condition-case err
      (cond
       ((version< emacs-version "30.1")
        (display-warning
         'garam
         (format "tramp-rpc disabled: Emacs %s is older than 30.1; /ssh: remains available"
                 emacs-version)
         :warning))
       ((and (featurep 'tramp)
             (boundp 'tramp-version)
             (version< tramp-version garam/rpc-minimum-tramp-version))
        (display-warning
         'garam
         (format "Built-in Tramp %s was already loaded; /rpc: unavailable this session"
                 tramp-version)
         :warning))
       (t
        ;; `directory-file-name' to match the convention of the other
        ;; `load-path' entries, so package.el cannot add a second copy later.
        (let ((dir (directory-file-name
                    (or (garam/rpc--elpa-tramp-directory)
                        (garam/rpc--install-elpa-tramp)))))
          (add-to-list 'load-path dir)
          (message "tramp-rpc: shadowing built-in Tramp with %s" dir))))
    (error
     (display-warning
      'garam
      (format "ELPA Tramp shadowing failed: %S -- /ssh: unaffected" err)
      :error))))

(defun garam/setup-rpc-bootstrap ()
  "Schedule `garam/rpc-shadow-builtin-tramp' on the first Spacemacs load hook.
Called from `dotspacemacs/user-init', which runs before
`configuration-layer/load' and therefore before that hook fires."
  (add-hook 'configuration-layer-pre-load-hook
            #'garam/rpc-shadow-builtin-tramp))

(defun garam/rpc-fix-download-header-separator (orig url dest)
  "Repair the header/body separator regexp in `tramp-rpc-deploy--download-file'.

Upstream 0.13.0 splits the HTTP response on the regexp \"^\\\\r?\\\\n\", but
Emacs regexps have no \\r or \\n escapes -- a backslash before an ordinary
character just matches that character, so it searches for a line beginning
with an optional `r' followed by `n' and never finds the blank line.  Every
release download therefore dies with \"Malformed HTTP response\", falls through
to the cargo build, and fails again because a package install ships no Rust
sources.  0.12.0 did not have this code.

Rewrite only that exact literal, and only for the duration of the call, so this
becomes a no-op the moment upstream fixes it.  Not yet reported to
https://github.com/ArthurHeymans/emacs-tramp-rpc -- worth filing.  Drop this
advice, and its `advice-add' in `garam/setup-rpc', once a fixed release is out."
  (cl-letf* ((real (symbol-function 're-search-forward))
             ((symbol-function 're-search-forward)
              (lambda (regexp &rest args)
                (apply real
                       (if (equal regexp "^\\r?\\n") "^\r?\n" regexp)
                       args))))
    (funcall orig url dest)))

(defun garam/setup-rpc ()
  "Configure tramp-rpc deployment + remote lsp hardening.
Runs from `dotspacemacs/user-config'."
  ;; tramp-rpc is autoloaded, so it is NOT loaded yet at user-config time -- the
  ;; 262K body arrives on the first /rpc: access.  Defer anything that touches
  ;; its variables rather than testing `featurep', which would silently skip.
  (with-eval-after-load 'tramp-rpc
    ;; Obtain the server binary by DOWNLOADING the prebuilt musl release asset
    ;; matching the *remote* arch (then scp it over), rather than building the
    ;; local x86_64 source tree -- builder2's arch may differ, and the ELPA
    ;; install ships lisp/ only.  `download' skips the cargo build path entirely.
    (setq tramp-rpc-deploy-git-build-policy 'download))

  (with-eval-after-load 'tramp-rpc-deploy
    (advice-add 'tramp-rpc-deploy--download-file :around
                #'garam/rpc-fix-download-header-separator
                '((name . garam/rpc-download-header-separator))))

  ;; README: diff-hl misbehaves in remote dired; disable it over remote.
  (with-eval-after-load 'diff-hl
    (setq diff-hl-disable-on-remote t))

  ;; --- Remote lsp hardening (method-neutral: /rpc: and /ssh: alike) --------
  ;; A remote clangd freezes Emacs not because it can't background-index, but
  ;; because Emacs's single-threaded lsp client drowns in what a project-wide
  ;; index emits, and because lsp's file watchers walk the whole remote tree.
  ;; Both are gated on `file-remote-p', so this applies to any tramp method.

  (with-eval-after-load 'lsp-clangd
    ;; Stop remote clangd from crawling all of compile_commands.json on start.
    ;; `--background-index=false' still indexes files as you open them (their
    ;; headers included), so xref within opened files works; it just skips the
    ;; project-wide flood.  `--log=error' quiets its progress chatter.
    (advice-add 'lsp-clients--clangd-command :filter-return
                (lambda (cmd)
                  (if (file-remote-p default-directory)
                      (append cmd '("--background-index=false" "--log=error"))
                    cmd))
                '((name . garam/clangd-remote-args))))

  (with-eval-after-load 'lsp-mode
    ;; File watchers cannot be gated per-buffer (the registration is handled in
    ;; the workspace process filter, which reads the GLOBAL value), and inotify
    ;; does not cross ssh/rpc usefully anyway.  The tree walk they trigger is
    ;; what walks the giant remote directory on connect, so turn them off.
    (setq lsp-enable-file-watchers nil)
    (add-hook 'lsp-before-initialize-hook #'garam/lsp-harden-remote))

  ;; Stop recentf from stat-ing remote files.  `recentf-cleanup' walks the
  ;; whole recent list checking each file still exists; with many /rpc: and
  ;; /ssh: entries that is a stat storm over the serial remote channel, which
  ;; is what freezes Emacs on *every file open* (the "Cleaning up the recentf
  ;; list..." that shows up right when it hangs).  `never' stops the automatic
  ;; cleanup, and putting `file-remote-p' first in `recentf-keep' means any
  ;; remote entry is kept WITHOUT a readability stat if a cleanup does run.
  (with-eval-after-load 'recentf
    (setq recentf-auto-cleanup 'never)
    (setq recentf-keep
          (cons 'file-remote-p (remq 'file-remote-p recentf-keep))))

  ;; Format-on-save: route remote buffers through clangd, keep clang-format
  ;; locally.  The clang-format binary shells out with `call-process-region',
  ;; which cannot run over TRAMP -- on a remote buffer it either uses the wrong
  ;; (local) style or fails outright ("RPC Failed to spawn process: No such file
  ;; or directory").  clangd already has the buffer open and honours the remote
  ;; `.clang-format', so format through it instead.  This wraps the SAME hook
  ;; the c/c++ layer installs, so it fires exactly where/when clang-format-on-
  ;; save is already enabled.
  (when (fboundp 'spacemacs//clang-format-on-save)
    (advice-add 'spacemacs//clang-format-on-save :around
                #'garam/clang-format-on-save-remote-via-lsp
                '((name . garam/clang-format-on-save-remote-lsp)))))

(defun garam/clang-format-on-save-remote-via-lsp (orig &rest args)
  "Format-on-save: clangd for remote lsp buffers, clang-format binary locally.
Advice `:around' `spacemacs//clang-format-on-save'.  On a remote (TRAMP)
buffer the clang-format binary cannot run, so format through clangd; errors
are swallowed so a formatting failure never blocks the save.  Local buffers
fall through to the original clang-format behaviour."
  (cond
   ((file-remote-p default-directory)
    (if (bound-and-true-p lsp-mode)
        (condition-case err
            (lsp-format-buffer)
          (error (message "remote lsp format-on-save skipped: %S"
                          (error-message-string err))))
      (message "remote format-on-save needs LSP; skipped formatting")))
   ((executable-find "clang-format")
    (apply orig args))
   (t
    (message "clang-format not installed; skipped format-on-save (M-x garam/doctor)"))))

(defun garam/lsp-harden-remote ()
  "Tame per-buffer lsp round-trips for remote (TRAMP) buffers only.
A single ssh/rpc channel is serial; on-type formatting, symbol highlight,
signature help, lenses and modeline code actions each add a request per
keystroke/motion and pile up over the wire.  Disable them for remote
buffers; local sessions keep the full feature set.  Runs from
`lsp-before-initialize-hook' for every client, including the `-tramp'
remote variants (clangd-tramp, ...)."
  (when (file-remote-p default-directory)
    (setq-local lsp-enable-on-type-formatting nil
                lsp-enable-symbol-highlighting nil
                lsp-lens-enable nil
                lsp-modeline-code-actions-enable nil
                lsp-signature-auto-activate nil
                lsp-idle-delay 1.0
                lsp-response-timeout 30)))

;;; rpc.el ends here
