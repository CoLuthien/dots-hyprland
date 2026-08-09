;;; editing.el --- Editing and indentation behavior -*- lexical-binding: t; -*-

(defun garam/enable-cc-electric-indent ()
  "Let Emacs handle electric indentation in cc-mode buffers."
  (setq-local electric-indent-inhibit nil))

(defun garam/delete-indent-on-empty-line ()
  "Remove indentation from an empty line when leaving Evil insert state."
  (when (save-excursion
          (beginning-of-line)
          (looking-at-p "[ \t]+$"))
    (delete-region (line-beginning-position) (line-end-position))))

(defun garam/setup-editing ()
  "Configure indentation, Evil insert behavior, and LSP formatting."
  ;; Four spaces everywhere; never insert tab characters.
  (setq-default indent-tabs-mode nil
                tab-width 4
                standard-indent 4
                evil-shift-width 4
                c-basic-offset 4
                js-indent-level 4
                js2-basic-offset 4
                sh-basic-offset 4
                cmake-tab-width 4
                evil-auto-indent t)

  ;; Evil's default RET can place a new line at column zero.  Use Emacs'
  ;; indentation-aware newline command instead.
  (define-key evil-insert-state-map (kbd "RET") #'newline-and-indent)
  (define-key evil-insert-state-map (kbd "<return>") #'newline-and-indent)
  (electric-indent-mode 1)
  (add-hook 'c-mode-common-hook #'garam/enable-cc-electric-indent)

  ;; clangd's on-type formatting can fight cc-mode indentation.  Keep semantic
  ;; token types for richer highlighting, but omit token modifiers so const or
  ;; static methods do not receive inconsistent colors.
  (setq lsp-enable-on-type-formatting nil
        lsp-enable-indentation nil
        lsp-semantic-tokens-enable t
        lsp-semantic-tokens-apply-modifiers nil)

  (add-hook 'evil-insert-state-exit-hook
            #'garam/delete-indent-on-empty-line))

;;; editing.el ends here
