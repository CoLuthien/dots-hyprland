;;; portability.el --- Linux portability helpers -*- lexical-binding: t; -*-

(require 'seq)

(defconst garam/recommended-emacs-version "30.1"
  "Minimum Emacs version that enables every feature, including tramp-rpc.")

(defconst garam/runtime-programs
  '(("git"          . "Spacemacs/package and version-control operations")
    ("rg"           . "fast project search (grep remains as a fallback)")
    ("cmake"        . "building the vterm native module")
    ("make"         . "building the vterm native module")
    ("cc"           . "building the vterm native module")
    ("libtool"      . "building bundled libvterm when system headers are absent")
    ("clangd"       . "C/C++ language-server support")
    ("clang-format" . "local C/C++ format-on-save")
    ("zuban"        . "preferred Python language server")
    ("lazygit"      . "SPC g s / SPC g l Git interface")
    ("ssh"          . "TRAMP remote access")
    ("scp"          . "tramp-rpc server deployment")
    ("tar"          . "tramp-rpc release extraction"))
  "External programs used by this configuration and the features they enable.")

(defun garam/login-shell ()
  "Return an executable login shell suitable for importing PATH."
  (let ((candidate (or (getenv "SHELL") shell-file-name "/bin/sh")))
    (if (file-executable-p candidate) candidate "/bin/sh")))

(defun garam/executable-find (program &optional remote)
  "Return PROGRAM's executable, optionally looking on a REMOTE host.
The REMOTE argument to the built-in `executable-find' is unavailable on some
older Emacs versions still supported by Spacemacs, so fall back to its legacy
one-argument form.  With a remote `default-directory', that form still lets the
file-name handler perform the lookup."
  (condition-case nil
      (executable-find program remote)
    (wrong-number-of-arguments (executable-find program))))

(defun garam/import-login-shell-path ()
  "Import PATH from this machine's login shell without a saved env snapshot.
Only PATH is imported deliberately: variables such as HOME, PWD and XDG
session identifiers must continue to belong to the Emacs process that was
started on the current machine."
  (let ((shell (garam/login-shell)))
    (condition-case err
        (with-temp-buffer
          (let ((status
                 (call-process
                  shell nil t nil "-l" "-c"
                  "printf '\n__GARAM_LOGIN_PATH__%s\n' \"$PATH\"")))
            (unless (and (integerp status) (zerop status))
              (error "login shell %s exited with %S" shell status))
            (goto-char (point-max))
            (unless (re-search-backward
                     "^__GARAM_LOGIN_PATH__\\(.*\\)$" nil t)
              (error "login shell %s did not return PATH" shell))
            (let ((path (match-string-no-properties 1)))
              (when (string= path "")
                (error "login shell %s returned an empty PATH" shell))
              (setenv "PATH" path)
              (setq exec-path
                    (delete-dups
                     (append (split-string path path-separator t)
                             (list exec-directory)))))))
      (error
       ;; The inherited PATH is still usable, so startup should continue.
       (display-warning
        'garam
        (format "Could not import login-shell PATH: %s; using inherited PATH"
                (error-message-string err))
        :warning)))))

(defun garam/load-preferred-theme ()
  "Load the vendored theme, falling back to Spacemacs' built-in dark theme."
  (condition-case err
      (load-theme 'bearded-arc t)
    (error
     (display-warning
      'garam
      (format "Could not load bearded-arc: %s; using spacemacs-dark"
              (error-message-string err))
      :warning)
     (load-theme 'spacemacs-dark t))))

(defun garam/missing-runtime-programs ()
  "Return entries from `garam/runtime-programs' not found in `exec-path'."
  (seq-filter (lambda (entry) (not (garam/executable-find (car entry))))
              garam/runtime-programs))

(defun garam/report-portability-status ()
  "Report only startup-critical portability problems.
Feature-specific missing programs are available through `garam/doctor' so a
minimal fresh install is not flooded with warnings."
  (unless (garam/executable-find "git")
    (display-warning
     'garam
     "git is missing; package installation and version-control features may fail. Run M-x garam/doctor"
     :warning)))

(defun garam/doctor ()
  "Display Linux portability and optional dependency status."
  (interactive)
  (let ((theme-file
         (expand-file-name "themes/bearded-arc-theme.el" garam/vendor-directory)))
    (with-help-window "*garam doctor*"
      (princ "Portable Spacemacs configuration\n\n")
      (princ (format "System:       %s\n" system-type))
      (princ (format "Emacs:        %s%s\n"
                     emacs-version
                     (if (version<= garam/recommended-emacs-version emacs-version)
                         " (all features enabled)"
                       " (tramp-rpc disabled; /ssh: still works)")))
      (princ (format "Config root:  %s\n" garam/spacemacs-root-directory))
      (princ (format "Login shell:  %s\n" (garam/login-shell)))
      (princ (format "Theme:        %s\n\n"
                     (if (file-readable-p theme-file) "OK" "MISSING")))
      (princ "External programs:\n")
      (dolist (entry garam/runtime-programs)
        (princ (format "  %-13s %-7s %s\n"
                       (car entry)
                       (if (garam/executable-find (car entry)) "OK" "MISSING")
                       (cdr entry))))
      (princ "\nMissing programs disable only the feature shown above.\n")
      (princ "See README.md for fresh-machine installation notes.\n"))))

;;; portability.el ends here
