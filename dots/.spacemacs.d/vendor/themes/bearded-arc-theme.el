;;; bearded-arc-theme.el --- Port of VSCode "Bearded Theme Arc" -*- lexical-binding: t; -*-
;;; Commentary:
;; Approximate Emacs port of BeardedBear's "Bearded Theme Arc" (dark),
;; matching its background and syntax highlighting palette.
;;; Code:

(deftheme bearded-arc "Bearded Theme Arc (dark) port.")

(let ((bg        "#1c2433")
      (bg-alt    "#19212f")   ; darker (mode-line / alt background)
      (bg-mid    "#1a2230")
      (bg-hl     "#253043")   ; current line
      (region    "#303b4d")   ; selection
      (border    "#141a26")
      (fg        "#d0d7e4")
      (fg-alt    "#afbbd2")   ; muted text
      (fg-dim    "#8196b5")   ; primary/ui accent
      (comment   "#4a5e84")
      (line-num  "#526a96")
      (blue      "#69C3FF")
      (green     "#3CEC85")
      (green-alt "#A4EF58")
      (orange    "#FF955C")
      (pink      "#F38CEC")
      (purple    "#B78AFF")
      (red       "#E35535")
      (salmon    "#FF738A")
      (turquoise "#22ECDB")
      (yellow    "#EACD61"))

  (custom-theme-set-faces
   'bearded-arc

   ;; --- Base UI ---
   `(default            ((t (:background ,bg :foreground ,fg))))
   `(cursor             ((t (:background ,fg-dim))))
   `(region             ((t (:background ,region :extend t))))
   `(highlight          ((t (:background ,bg-hl))))
   `(hl-line            ((t (:background ,bg-hl :extend t))))
   `(secondary-selection ((t (:background ,region))))
   `(fringe             ((t (:background ,bg :foreground ,comment))))
   `(vertical-border    ((t (:foreground ,border))))
   `(window-divider     ((t (:foreground ,border))))
   `(window-divider-first-pixel ((t (:foreground ,border))))
   `(window-divider-last-pixel  ((t (:foreground ,border))))
   `(minibuffer-prompt  ((t (:foreground ,blue :weight bold))))
   `(link               ((t (:foreground ,blue :underline t))))
   `(error              ((t (:foreground ,red :weight bold))))
   `(warning            ((t (:foreground ,orange :weight bold))))
   `(success            ((t (:foreground ,green :weight bold))))
   `(shadow             ((t (:foreground ,comment))))
   `(trailing-whitespace ((t (:background ,red))))

   ;; --- Line numbers ---
   `(line-number              ((t (:background ,bg :foreground ,line-num))))
   `(line-number-current-line ((t (:background ,bg-hl :foreground ,fg-alt))))

   ;; --- Mode line ---
   `(mode-line          ((t (:background ,bg-alt :foreground ,fg-alt :box (:line-width 1 :color ,border)))))
   `(mode-line-inactive ((t (:background ,bg-alt :foreground ,comment :box (:line-width 1 :color ,border)))))
   `(mode-line-emphasis ((t (:foreground ,blue :weight bold))))
   `(header-line        ((t (:background ,bg-alt :foreground ,fg-alt))))

   ;; --- Font lock (syntax) ---
   `(font-lock-comment-face           ((t (:foreground ,comment :slant italic))))
   `(font-lock-comment-delimiter-face ((t (:foreground ,comment :slant italic))))
   `(font-lock-doc-face               ((t (:foreground ,comment :slant italic))))
   `(font-lock-doc-markup-face        ((t (:foreground ,fg-dim))))
   `(font-lock-keyword-face           ((t (:foreground ,yellow))))
   `(font-lock-string-face            ((t (:foreground ,green))))
   `(font-lock-function-name-face     ((t (:foreground ,blue))))
   `(font-lock-variable-name-face     ((t (:foreground ,salmon))))
   `(font-lock-type-face              ((t (:foreground ,purple))))
   `(font-lock-constant-face          ((t (:foreground ,orange))))
   `(font-lock-builtin-face           ((t (:foreground ,turquoise))))
   `(font-lock-preprocessor-face      ((t (:foreground ,purple))))
   `(font-lock-negation-char-face     ((t (:foreground ,red))))
   `(font-lock-warning-face           ((t (:foreground ,red :weight bold))))
   ;; Emacs 29+ / tree-sitter extra faces
   `(font-lock-number-face            ((t (:foreground ,orange))))
   `(font-lock-operator-face          ((t (:foreground ,yellow))))
   `(font-lock-property-name-face     ((t (:foreground ,fg))))
   `(font-lock-property-use-face      ((t (:foreground ,fg))))
   `(font-lock-punctuation-face       ((t (:foreground ,fg-alt))))
   `(font-lock-bracket-face           ((t (:foreground ,fg-alt))))
   `(font-lock-delimiter-face         ((t (:foreground ,fg-alt))))
   `(font-lock-function-call-face     ((t (:foreground ,blue))))
   `(font-lock-variable-use-face      ((t (:foreground ,salmon))))

   ;; --- LSP semantic tokens (clangd) ---
   `(lsp-face-semhl-function       ((t (:foreground ,blue))))
   `(lsp-face-semhl-method         ((t (:foreground ,blue))))
   `(lsp-face-semhl-definition     ((t (:foreground ,blue :weight bold))))
   `(lsp-face-semhl-implementation ((t (:foreground ,blue :weight bold))))
   `(lsp-face-semhl-type           ((t (:foreground ,purple))))
   `(lsp-face-semhl-class          ((t (:foreground ,purple))))
   `(lsp-face-semhl-struct         ((t (:foreground ,purple))))
   `(lsp-face-semhl-interface      ((t (:foreground ,purple))))
   `(lsp-face-semhl-enum           ((t (:foreground ,purple))))
   `(lsp-face-semhl-type-parameter ((t (:foreground ,purple :slant italic))))
   `(lsp-face-semhl-namespace      ((t (:foreground ,turquoise))))
   `(lsp-face-semhl-variable       ((t (:foreground ,salmon))))
   `(lsp-face-semhl-parameter      ((t (:foreground ,pink :slant italic))))
   `(lsp-face-semhl-property       ((t (:foreground ,fg))))
   `(lsp-face-semhl-member         ((t (:foreground ,salmon))))
   `(lsp-face-semhl-constant       ((t (:foreground ,orange))))
   `(lsp-face-semhl-enum-member    ((t (:foreground ,orange))))
   `(lsp-face-semhl-number         ((t (:foreground ,orange))))
   `(lsp-face-semhl-keyword        ((t (:foreground ,yellow))))
   `(lsp-face-semhl-operator       ((t (:foreground ,yellow))))
   `(lsp-face-semhl-macro          ((t (:foreground ,orange))))
   `(lsp-face-semhl-preprocessor   ((t (:foreground ,purple))))
   `(lsp-face-semhl-string         ((t (:foreground ,green))))
   `(lsp-face-semhl-comment        ((t (:foreground ,comment :slant italic))))
   `(lsp-face-semhl-static         ((t (:foreground ,yellow :slant italic))))
   `(lsp-face-semhl-default-library ((t (:foreground ,turquoise))))

   ;; --- Search / parens ---
   `(isearch          ((t (:background ,yellow :foreground ,bg :weight bold))))
   `(lazy-highlight   ((t (:background ,region :foreground ,fg))))
   `(isearch-fail     ((t (:background ,red :foreground ,bg))))
   `(match            ((t (:background ,region :foreground ,fg))))
   `(show-paren-match ((t (:foreground ,turquoise :background ,region :weight bold))))
   `(show-paren-mismatch ((t (:foreground ,bg :background ,red :weight bold))))

   ;; --- Common package faces ---
   `(company-tooltip            ((t (:background ,bg-alt :foreground ,fg))))
   `(company-tooltip-selection  ((t (:background ,region))))
   `(company-tooltip-common     ((t (:foreground ,blue :weight bold))))
   `(company-scrollbar-bg       ((t (:background ,bg-alt))))
   `(company-scrollbar-fg       ((t (:background ,fg-dim))))
   `(company-tooltip-annotation ((t (:foreground ,comment))))

   `(highlight-numbers-number   ((t (:foreground ,orange))))

   `(git-gutter:added    ((t (:foreground ,green))))
   `(git-gutter:modified ((t (:foreground ,yellow))))
   `(git-gutter:deleted  ((t (:foreground ,red))))
   `(diff-hl-insert      ((t (:foreground ,green :background ,green))))
   `(diff-hl-change      ((t (:foreground ,yellow :background ,yellow))))
   `(diff-hl-delete      ((t (:foreground ,red :background ,red))))

   `(helm-selection     ((t (:background ,region :extend t))))
   `(helm-source-header ((t (:background ,bg-alt :foreground ,blue :weight bold))))
   `(helm-match         ((t (:foreground ,yellow :weight bold))))
   `(helm-ff-directory  ((t (:foreground ,blue))))
   `(helm-ff-file       ((t (:foreground ,fg))))

   `(treemacs-root-face         ((t (:foreground ,blue :weight bold))))
   `(treemacs-directory-face    ((t (:foreground ,fg-alt))))
   `(treemacs-git-modified-face ((t (:foreground ,yellow))))
   `(treemacs-git-added-face    ((t (:foreground ,green))))

   `(whitespace-tab   ((t (:background ,bg :foreground ,bg-hl))))
   `(whitespace-space ((t (:background ,bg :foreground ,bg-hl))))

   `(tab-bar              ((t (:background ,bg-alt :foreground ,fg-alt))))
   `(tab-bar-tab          ((t (:background ,bg :foreground ,fg :weight bold))))
   `(tab-bar-tab-inactive ((t (:background ,bg-alt :foreground ,comment))))

   `(fill-column-indicator ((t (:foreground ,bg-hl))))))

;;;###autoload
(when (and (boundp 'custom-theme-load-path) load-file-name)
  (add-to-list 'custom-theme-load-path
               (file-name-as-directory (file-name-directory load-file-name))))

(provide-theme 'bearded-arc)
;;; bearded-arc-theme.el ends here
