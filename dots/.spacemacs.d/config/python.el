;;; python.el --- Python language server (Zuban) -*- lexical-binding: t; -*-

;; Zuban (https://github.com/zubanls/zuban) is a Rust-based Python language
;; server and type checker by the author of Jedi.  Install it into the active
;; Python environment with `pip install zuban', which provides the `zuban'
;; executable.  The LSP server is started with `zuban server'.

;; Declared so the `setq' in `garam/lsp-unset-ruff-multi-root' below is a plain
;; dynamic assignment even before lsp-ruff.el defines the `defcustom'.
(defvar lsp-ruff-multi-root)

(defun garam/lsp-disable-file-watchers-on-remote ()
  "Disable lsp-mode file watchers for the current buffer when it is remote.
A single TRAMP (ssh) connection is not reentrant, but lsp-mode's file
watchers walk the whole project tree with asynchronous `file-attributes'
calls.  Over TRAMP those collide on the one channel and corrupt its
output, surfacing as `tramp_stat_file_attributes ... does not return a
valid Lisp expression: '''.  Run from `lsp-before-initialize-hook', before
client capabilities are computed (`lsp--client-capabilities'), so the
server is never told we support `didChangeWatchedFiles' and no watcher is
registered.  inotify does not cross ssh anyway, so nothing is lost."
  (when (file-remote-p default-directory)
    (setq-local lsp-enable-file-watchers nil)))

(defun garam/lsp-unset-ruff-multi-root ()
  "Stop lsp-mode's multi-root bookkeeping from killing `ruff server'.
`lsp--find-multiroot-workspace' notifies `workspace/didChangeWorkspaceFolders'
without first checking that the workspace reached the `initialized' status --
unlike `lsp--open-in-workspace' right below it, which does check.  `ruff
server' requires the `initialized' notification to be the very first message
after its `initialize' reply and aborts on anything else with

  Failed to start server: expected initialized notification, got: ...

exiting with code 2.  The bundled ruff client is the only Python client here
registered `:multi-root t' (zubanls, above, is not), so ruff alone dies on
every startup -- reliably so once a restored desktop attaches dozens of
buffers at once.  Running one ruff process per project root is what ruff
expects anyway.  `ruff-tramp' is a `copy-lsp--client' of `ruff' made by
`lsp-auto-register-remote-clients', so it carries the same flag and needs the
same treatment."
  ;; Before lsp-ruff.el loads this is all it takes: `defcustom' leaves an
  ;; already-bound variable alone, so the client is registered with the flag
  ;; off in the first place.
  (setq lsp-ruff-multi-root nil)
  ;; After it has loaded -- reloading this config, say -- the registered
  ;; clients still hold the old value and have to be patched.  Write the slot
  ;; through its offset rather than with `setf': the setf expander for a
  ;; `cl-defstruct' accessor has to be known when the form is macroexpanded,
  ;; and when it is not, `setf' silently falls back to calling a function
  ;; literally named `(setf lsp--client-multi-root)', which does not exist.
  (with-eval-after-load 'lsp-ruff
    (let ((offset (cl-struct-slot-offset 'lsp--client 'multi-root)))
      (dolist (server-id '(ruff ruff-tramp))
        (when-let* ((client (gethash server-id lsp-clients)))
          (aset client offset nil))))))

(defun garam/lsp-restrict-semantic-tokens-to-capable-servers ()
  "Keep semantic-token requests away from servers that cannot answer them.
`lsp--find-workspaces-for' looks the method up in `lsp-method-requirements'
and, finding no entry, falls through to *every* workspace attached to the
buffer.  That table only carries the probe names `lsp-feature?' asks about --
`textDocument/semanticTokens', `...Full', `...Full/Delta' and
`...RangeProvider' -- not the wire methods lsp-mode actually sends, so
`textDocument/semanticTokens/{full,full/delta,range}' goes to every server in
the buffer.  Here that means zubanls *and* ruff.

Ruff advertises no `semanticTokensProvider' at all, so those requests were
never anything but noise for it -- and during startup they are fatal.
jit-lock issues them from a timer while the ruff workspace is still
`starting', so they overtake lsp-mode's `initialized' notification; `ruff
server' requires `initialized' to be the first message after its `initialize'
reply and otherwise aborts with

  Failed to start server: expected initialized notification, got: ...

exiting with code 2.  Restoring a desktop full of Python buffers turns that
race into a certainty.  The checks below mirror the existing probe entries in
`lsp-method-requirements'."
  (with-eval-after-load 'lsp-mode
    (dolist (entry
             `(("textDocument/semanticTokens/full"
                :check-command
                ,(lambda (workspace)
                   (with-lsp-workspace workspace
                     (lsp-get (lsp--capability :semanticTokensProvider) :full))))
               ("textDocument/semanticTokens/full/delta"
                :check-command
                ,(lambda (workspace)
                   (with-lsp-workspace workspace
                     (let ((full (lsp-get (lsp--capability :semanticTokensProvider)
                                          :full)))
                       (and (not (booleanp full)) (lsp-get full :delta))))))
               ("textDocument/semanticTokens/range"
                :check-command
                ,(lambda (workspace)
                   (with-lsp-workspace workspace
                     (lsp-get (lsp--capability :semanticTokensProvider) :range))))))
      ;; Idempotent, and defers to upstream should it ever add these itself.
      (unless (assoc (car entry) lsp-method-requirements)
        (push entry lsp-method-requirements)))))

(defun garam/setup-python ()
  "Register the Zuban language server (zubanls) as the Python LSP client.
Works for both local and remote (TRAMP) files: lsp-mode auto-registers a
`zubanls-tramp' remote variant of any client (see
`lsp-auto-register-remote-clients', default t), so no separate remote
client is needed -- just install `zuban' on the remote host too."
  (with-eval-after-load 'lsp-mode
    ;; Make remote LSP sessions usable over TRAMP (see the function's doc).
    (add-hook 'lsp-before-initialize-hook
              #'garam/lsp-disable-file-watchers-on-remote)

    ;; Prefer Zuban when it exists on the local or remote host.  If a fresh
    ;; machine does not have it yet, leave the bundled Python clients eligible
    ;; instead of selecting a command that cannot start.
    (let ((python-activation (lsp-activate-on "python")))
      (lsp-register-client
       (make-lsp-client
        :new-connection (lsp-stdio-connection '("zuban" "server"))
        :activation-fn
        (lambda (filename mode)
          (and (garam/executable-find
                "zuban" (file-remote-p default-directory))
               (funcall python-activation filename mode)))
        :priority 10
        :server-id 'zubanls
        ;; typeCheckingMode: auto | off | default | mypy
        :initialization-options
        (lambda () (list :typeCheckingMode "auto")))))

    ;; ruff runs as an `:add-on?' client next to zubanls; keep it startable.
    (garam/lsp-restrict-semantic-tokens-to-capable-servers)
    (garam/lsp-unset-ruff-multi-root)

    ;; Older revisions of this config disabled all fallback clients globally.
    ;; Remove only those legacy entries so reloading adopts the portable setup.
    (dolist (client '(pylsp pylsp2 pyright pyright-ls mspyls))
      (setq lsp-disabled-clients
            (delq client lsp-disabled-clients))
      (setq lsp-disabled-clients
            (delq (intern (format "%s-tramp" client))
                  lsp-disabled-clients)))))

;;; python.el ends here
