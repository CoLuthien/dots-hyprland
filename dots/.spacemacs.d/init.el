;;; init.el --- Personal Spacemacs configuration -*- lexical-binding: t; -*-

;; Spacemacs loads this file because ~/.spacemacs.d takes precedence over
;; ~/.spacemacs.  Keep this entry point small; feature settings belong in
;; config/*.el.

(defconst garam/spacemacs-root-directory
  (file-name-as-directory
   (file-name-directory (or load-file-name buffer-file-name)))
  "Root directory of this portable Spacemacs configuration.")

(defconst garam/spacemacs-config-directory
  (expand-file-name "config/" garam/spacemacs-root-directory)
  "Directory containing the split Spacemacs configuration files.")

(defconst garam/vendor-directory
  (expand-file-name "vendor/" garam/spacemacs-root-directory)
  "Directory containing dependencies shipped with this configuration.")

(defun garam/load-spacemacs-config (name)
  "Load configuration file NAME from \`garam/spacemacs-config-directory'."
  (load (expand-file-name name garam/spacemacs-config-directory)
        nil 'nomessage))

(dolist (file '("layers"
                "spacemacs"
                "portability"
                "keybindings"
                "editing"
                "remote"
                "rpc"
                "python"
                "project-sessions"
                "lazygit"))
  (garam/load-spacemacs-config file))

(defun dotspacemacs/user-init ()
  "Configure values needed before Spacemacs loads its layers."
  ;; Keep the preferred theme with this configuration, independent of the
  ;; Spacemacs checkout installed under `user-emacs-directory'.
  (add-to-list 'custom-theme-load-path
               (expand-file-name "themes/" garam/vendor-directory))
  ;; Arrange for the ELPA Tramp to shadow the built-in 2.7.3 before any layer
  ;; can pull the latter in (tramp-rpc would reject it).  Registers a hook; see
  ;; `garam/rpc-shadow-builtin-tramp' for why it cannot act right here.
  (garam/setup-rpc-bootstrap))

(defun dotspacemacs/user-config ()
  "Apply personal configuration after Spacemacs finishes loading layers."
  (garam/load-preferred-theme)
  (garam/setup-keybindings)
  (garam/setup-editing)
  (garam/setup-remote)
  (garam/setup-rpc)
  (garam/setup-python)
  (garam/setup-project-sessions)
  (garam/setup-lazygit)
  (garam/report-portability-status))

;; Do not write anything past this comment. This is where Emacs will
;; auto-generate custom variable definitions.
(defun dotspacemacs/emacs-custom-settings ()
  "Emacs custom settings.
This is an auto-generated function, do not modify its content directly, use
Emacs customize menu instead.
This function is called at the very end of Spacemacs initialization."
  (custom-set-variables
   ;; custom-set-variables was added by Custom.
   ;; If you edit it by hand, you could mess it up, so be careful.
   ;; Your init file should contain only one such instance.
   ;; If there is more than one, they won't work right.
   '(package-selected-packages
     '(ace-link add-node-modules-path aggressive-indent all-the-icons anaconda-mode
                auto-compile auto-highlight-symbol avy-jump-helm-line blacken bui
                centered-cursor-mode clean-aindent-mode code-cells
                column-enforce-mode company company-anaconda company-emoji
                concurrent cpp-auto-include ctable cython-mode dap-mode
                define-word devdocs diminish dired-quick-sort disable-mouse
                disaster dotenv-mode drag-stuff dumb-jump edit-indirect elisp-def
                elisp-demos elisp-slime-nav emoji-cheat-sheet-plus emr epc
                eval-sexp-fu evil-anzu evil-args evil-cleverparens evil-collection
                evil-easymotion evil-escape evil-evilified-state evil-exchange
                evil-goggles evil-iedit-state evil-indent-plus evil-lion
                evil-lisp-state evil-matchit evil-mc evil-nerd-commenter
                evil-numbers evil-surround evil-textobj-line evil-tutor
                evil-unimpaired evil-visual-mark-mode evil-visualstar
                expand-region eyebrowse fancy-battery gendoxy ggtags gh-md
                golden-ratio google-c-style google-translate grizzl helm-ag
                helm-comint helm-cscope helm-descbinds helm-make helm-mode-manager
                helm-org helm-projectile helm-purpose helm-pydoc helm-swoop
                helm-xref hide-comnt highlight-indentation highlight-numbers
                highlight-parentheses hl-todo holy-mode htmlize hungry-delete
                hybrid-mode impatient-mode import-js importmagic indent-guide
                info+ inspector js-doc js2-mode js2-refactor link-hint
                live-py-mode livid-mode load-env-vars lorem-ipsum lsp-docker
                lsp-pyright macrostep markdown-mode markdown-toc multi-line
                multiple-cursors nameless nodejs-repl nose npm-mode open-junk-file
                org-superstar overseer page-break-lines paradox password-generator
                pcre2el pet pip-requirements pipenv pippel poetry popwin
                prettier-js py-isort pydoc pyenv-mode pylookup python-pytest
                pythonic pyvenv quickrun rainbow-delimiters reformatter
                restart-emacs ruff-format simple-httpd skewer-mode space-doc
                spaceline spacemacs-purpose-popwin spacemacs-whitespace-cleanup
                sphinx-doc string-edit-at-point string-inflection symbol-overlay
                symon term-cursor tern toc-org toml-mode transient treemacs-evil
                treemacs-icons-dired treemacs-persp treemacs-projectile
                undo-fu-session uuidgen uv valign vi-tilde-fringe vmd-mode
                volatile-highlights vundo web-beautify wgrep winum writeroom-mode
                ws-butler xcscope yapfify)))
  (custom-set-faces
   ;; custom-set-faces was added by Custom.
   ;; If you edit it by hand, you could mess it up, so be careful.
   ;; Your init file should contain only one such instance.
   ;; If there is more than one, they won't work right.
   )
  )

;;; init.el ends here
