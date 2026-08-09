;;; python.el --- Python language server (Zuban) -*- lexical-binding: t; -*-

;; Zuban (https://github.com/zubanls/zuban) is a Rust-based Python language
;; server and type checker by the author of Jedi.  Install it into the active
;; Python environment with `pip install zuban', which provides the `zuban'
;; executable.  The LSP server is started with `zuban server'.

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

    ;; Older revisions of this config disabled all fallback clients globally.
    ;; Remove only those legacy entries so reloading adopts the portable setup.
    (dolist (client '(pylsp pylsp2 pyright pyright-ls mspyls))
      (setq lsp-disabled-clients
            (delq client lsp-disabled-clients))
      (setq lsp-disabled-clients
            (delq (intern (format "%s-tramp" client))
                  lsp-disabled-clients)))))

;;; python.el ends here
