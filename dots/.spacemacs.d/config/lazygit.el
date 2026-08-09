;;; lazygit.el --- Lazygit integration through vterm -*- lexical-binding: t; -*-

(defvar garam/lazygit-remote-command "$SHELL -l -c lazygit"
  "Shell word list vterm runs for a remote (TRAMP) lazygit session.
It is spliced verbatim into vterm's `exec %s' line on the remote host.
A login shell (`-l') is used so lazygit is resolved through the remote
profile's PATH, which a non-interactive ssh command would otherwise miss.")

(defun garam/lazygit ()
  "Open lazygit in a vterm rooted at the current project.
Works for both local and remote (TRAMP) directories."
  (interactive)
  (let* ((default-directory
          (or (and (fboundp 'projectile-project-p)
                   (projectile-project-p)
                   (projectile-project-root))
              default-directory))
         (_lazygit
          (or (garam/executable-find
               "lazygit" (file-remote-p default-directory))
              (user-error
               "lazygit is not installed on this host; run M-x garam/doctor")))
         (_vterm
          (or (require 'vterm nil t)
              (user-error
               "vterm is unavailable; install its Linux build dependencies and reload Spacemacs")))
         (buffer-name
          (format "*lazygit: %s*"
                  (abbreviate-file-name default-directory))))
    (if (get-buffer buffer-name)
        (pop-to-buffer buffer-name)
      (let* ((method (and (file-remote-p default-directory)
                          (tramp-file-name-method
                           (tramp-dissect-file-name default-directory))))
             ;; Local sessions run `vterm-shell' directly.
             (vterm-shell "lazygit")
             ;; Remote sessions ignore `vterm-shell': `vterm--get-shell'
             ;; consults `vterm-tramp-shells' by connection method instead.
             ;; Map this method to lazygit for the duration of this call so
             ;; other remote vterm buffers keep their normal shell.
             (vterm-tramp-shells
              (if method
                  (cons (list method garam/lazygit-remote-command)
                        vterm-tramp-shells)
                vterm-tramp-shells))
             (vterm-kill-buffer-on-exit t))
        (vterm buffer-name)
        (with-current-buffer buffer-name
          (evil-emacs-state))))))

(defun garam/setup-lazygit ()
  "Use lazygit for project Git commands."
  ;; A full-screen TUI needs every key to reach the terminal directly.
  (evil-set-initial-state 'vterm-mode 'emacs)
  (spacemacs/set-leader-keys
    "g s" #'garam/lazygit
    "g l" #'garam/lazygit))

;;; lazygit.el ends here
