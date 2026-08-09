;;; keybindings.el --- Personal Spacemacs key bindings -*- lexical-binding: t; -*-

(defun garam/jump-back ()
  "Pop the xref stack like Vim C-t, falling back to the Evil jump list."
  (interactive)
  (condition-case nil
      (xref-go-back)
    (error (evil-jump-backward))))

(defun garam/format-code ()
  "Format the active region, or the whole buffer.
On a remote (TRAMP) buffer route through clangd/LSP, which runs on the
remote host and honours its .clang-format -- the clang-format *binary*
cannot run over TRAMP (it shells out locally).  Locally, keep using
clang-format via the Spacemacs command."
  (interactive)
  (cond
   ((not (file-remote-p default-directory))
    (unless (executable-find "clang-format")
      (user-error
       "clang-format is not installed; run M-x garam/doctor"))
    (call-interactively #'spacemacs/clang-format-region-or-buffer))
   ((bound-and-true-p lsp-mode)
    (if (region-active-p)
        (lsp-format-region (region-beginning) (region-end))
      (lsp-format-buffer)))
   (t (user-error "Remote formatting needs LSP (clangd); run M-x lsp first"))))

(defun garam/setup-keybindings ()
  "Install personal leader and Evil key bindings."
  ;; VSCode-style leader keys.  SPC 0/1/3 intentionally replace winum,
  ;; while SPC w remains Spacemacs' standard window prefix.
  (spacemacs/set-leader-keys
    "0"     #'delete-window
    "1"     #'delete-other-windows
    "3"     #'split-window-right-and-focus
    "o"     #'helm-projectile-find-file
    "TAB"   #'helm-mini
    "j TAB" #'spacemacs/helm-jump-in-buffer)

  ;; Vim-style C-t: prefer xref history, then fall back to Evil's jump list.
  (define-key evil-normal-state-map (kbd "C-t") #'garam/jump-back)
  (define-key evil-motion-state-map (kbd "C-t") #'garam/jump-back)
  ;; evil-mc's minor-mode map has higher precedence than the state maps.
  (with-eval-after-load 'evil-mc
    (evil-define-key* '(normal motion visual) evil-mc-key-map
      (kbd "C-t") #'garam/jump-back))

  ;; Make visual `s' behave like Neovim's change command, including when
  ;; evil-surround's higher-precedence map is active.
  (define-key evil-visual-state-map (kbd "s") #'evil-change)
  (with-eval-after-load 'evil-surround
    (evil-define-key 'visual evil-surround-mode-map "s" #'evil-change))

  ;; Move LSP commands from the major-mode prefix to SPC l.  This deliberately
  ;; replaces Spacemacs' default layout binding on SPC l.
  (spacemacs/set-leader-keys "l" nil)
  (spacemacs/declare-prefix "l" "lsp")
  (spacemacs/set-leader-keys
    "l r"   #'lsp-find-references
    "l n"   #'lsp-rename
    "l g"   #'lsp-find-definition
    "l D"   #'lsp-find-declaration
    "l i"   #'lsp-find-implementation
    "l t"   #'lsp-find-type-definition
    "l a"   #'lsp-execute-code-action
    "l h"   #'projectile-find-other-file
    "l k"   #'lsp-describe-thing-at-point
    "l f"   #'garam/format-code
    "l ="   #'lsp-format-buffer
    "l TAB" #'lsp-ui-imenu
    "l R"   #'lsp-workspace-restart))

;;; keybindings.el ends here
