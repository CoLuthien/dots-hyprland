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
;; Requirement: Tramp >= 2.8.1.4.  Emacs 30.2 bundles 2.7.3, so vendor/ ships
;; Tramp 2.8.2.1 (GNU ELPA) + msgpack.el + tramp-rpc/lisp as portable source. The
;; bootstrap puts them at the FRONT of `load-path' before Tramp is first loaded
;; so the newer Tramp shadows the built-in.  To back this out: remove the two
;; garam/setup-rpc* calls from init.el (and optionally delete vendor/).

(defun garam/setup-rpc-bootstrap ()
  "Load the vendored Tramp 2.8.2.1 + msgpack + tramp-rpc stack, early.

Must run BEFORE Tramp is first loaded so the vendored Tramp shadows the
built-in 2.7.3 (tramp-rpc requires >= 2.8.1.4).  Wired into
`dotspacemacs/user-init', the earliest Spacemacs hook.  Defensive: if the
built-in Tramp is already loaded, or anything else fails, it warns and
leaves the stock /ssh: setup untouched instead of breaking startup."
  (if (version< emacs-version "30.1")
      (display-warning
       'garam
       (format "tramp-rpc disabled: Emacs %s is older than 30.1; /ssh: remains available"
               emacs-version)
       :warning)
    (condition-case err
        (progn
          (when (and (featurep 'tramp)
                     (boundp 'tramp-version)
                     (version< tramp-version "2.8.1.4"))
            (user-error
             "Built-in Tramp %s already loaded; run garam/setup-rpc-bootstrap earlier"
             tramp-version))
          (dolist (d '("tramp-2.8.2.1" "msgpack" "tramp-rpc"))
            (add-to-list 'load-path (expand-file-name d garam/vendor-directory)))
          (require 'tramp)
          (unless (version<= "2.8.1.4" tramp-version)
            (user-error "Vendored Tramp not picked up (loaded %s)" tramp-version))
          (require 'tramp-rpc)
          (message "tramp-rpc: loaded (Tramp %s, rpc method %s)"
                   tramp-version
                   (if (assoc "rpc" tramp-methods) "ready" "MISSING")))
      (error
       (display-warning 'garam
                        (format "tramp-rpc bootstrap failed: %S -- /ssh: unaffected" err)
                        :error)))))

(defun garam/setup-rpc ()
  "Configure tramp-rpc deployment + remote lsp hardening.
Runs from `dotspacemacs/user-config'."
  (when (featurep 'tramp-rpc)
    ;; Obtain the server binary by DOWNLOADING the prebuilt musl release asset
    ;; matching the *remote* arch (then scp it over), rather than building the
    ;; local x86_64 source tree -- builder2's arch may differ, and vendor/ ships
    ;; lisp/ only.  `download' skips the cargo build path entirely.
    (setq tramp-rpc-deploy-git-build-policy 'download)
    ;; README: diff-hl misbehaves in remote dired; disable it over remote.
    (with-eval-after-load 'diff-hl
      (setq diff-hl-disable-on-remote t)))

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
