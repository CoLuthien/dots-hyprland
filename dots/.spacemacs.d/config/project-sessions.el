;;; project-sessions.el --- Per-project desktop sessions -*- lexical-binding: t; -*-

(defvar garam/active-project-root nil
  "Root of the project whose desktop is currently loaded, or nil.")

(defvar garam/project-desktop-loading nil
  "Non-nil while a per-project desktop is being restored.")

(defun garam/project-desktop-dir (root)
  "Return the cache directory holding ROOT's desktop file, creating it."
  (let ((dir (expand-file-name
              (concat "project-desktops/"
                      (replace-regexp-in-string
                       "[/:]" "!" (directory-file-name root))
                      "/")
              (or (bound-and-true-p spacemacs-cache-directory)
                  (locate-user-emacs-file ".cache/")))))
    (make-directory dir t)
    dir))

(defun garam/save-active-project-desktop ()
  "Save file buffers for the active project to its desktop file."
  (when garam/active-project-root
    (let* ((root (expand-file-name garam/active-project-root))
           (desktop-dirname (garam/project-desktop-dir root))
           (desktop-buffers-not-to-save-function
            (lambda (filename &rest _)
              (and filename
                   (string-prefix-p root (expand-file-name filename))))))
      (desktop-save desktop-dirname t))))

(defun garam/load-project-desktop ()
  "Save the previous project's desktop and restore the current project's."
  (let ((root (and (fboundp 'projectile-project-p)
                   (projectile-project-p)
                   (expand-file-name (projectile-project-root)))))
    (when (and root
               (not garam/project-desktop-loading)
               (not (equal root garam/active-project-root)))
      (let ((previous-root garam/active-project-root)
            (garam/project-desktop-loading t))
        (garam/save-active-project-desktop)
        (setq garam/active-project-root root)
        (condition-case err
            (let ((desktop-dirname (garam/project-desktop-dir root)))
              (when (file-exists-p
                     (expand-file-name desktop-base-file-name desktop-dirname))
                ;; `desktop-read' calls `switch-to-buffer' even when the saved
                ;; desktop contains zero buffers.  When this function runs
                ;; from `dired-mode-hook', allowing that buffer change to leak
                ;; out makes `dired-internal-noselect' continue in a non-Dired
                ;; buffer where `dired-directory' is nil.  Preserve the buffer
                ;; in which the hook was invoked while still letting Desktop
                ;; restore the project's saved buffers and window state.
                (save-current-buffer
                  (desktop-read desktop-dirname))))
          (error
           ;; Do not leave a failed project marked active; a later retry must
           ;; be allowed to restore it again.
           (setq garam/active-project-root previous-root)
           (signal (car err) (cdr err))))))))

(defun garam/setup-project-sessions ()
  "Restore project buffers only when entering a project, not at startup."
  (require 'desktop)
  (setq desktop-load-locked-desktop t
        desktop-restore-frames nil
        desktop-base-file-name ".emacs-desktop"
        desktop-base-lock-name ".emacs-desktop.lock")
  (desktop-save-mode 0)

  ;; Project switching uses the Projectile hook.  Startup-buffer project links
  ;; may enter through find-file or dired, so cover those paths as well.
  (add-hook 'projectile-after-switch-project-hook
            #'garam/load-project-desktop)
  (add-hook 'find-file-hook #'garam/load-project-desktop)
  (add-hook 'dired-mode-hook #'garam/load-project-desktop)
  (add-hook 'kill-emacs-hook #'garam/save-active-project-desktop))

;;; project-sessions.el ends here
