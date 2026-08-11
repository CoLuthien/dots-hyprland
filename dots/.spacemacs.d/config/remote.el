;;; remote.el --- TRAMP tuning for remote development -*- lexical-binding: t; -*-

(defun garam/setup-remote ()
  "Make remote (TRAMP) tooling see the remote user's own PATH.

By default `tramp-remote-path' is a fixed list plus the system PATH from
`getconf', which omits per-user locations such as ~/.local/bin.  That is
why lsp-mode reports \"zuban server is not present on the path\" even
though `zuban' is installed under ~/.local/bin on the remote host.  The
special symbol `tramp-own-remote-path' makes TRAMP adopt the remote
user's login $PATH, so user-installed executables are found.

Changing this affects only connections opened afterwards, so run
`tramp-cleanup-all-connections' (or restart Emacs) once after enabling it."
  (with-eval-after-load 'tramp
    (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

  ;; Never route a remote delete through the trash.
  ;;
  ;; treemacs binds `delete-by-moving-to-trash' to t and passes TRASH=t (only
  ;; a prefix arg turns it off), so `tramp-skeleton-delete-file' /
  ;; `tramp-skeleton-delete-directory' take their `move-file-to-trash' branch
  ;; instead of the backend delete.  On GNU/Linux `move-file-to-trash' has no
  ;; handler dispatch and no `system-move-file-to-trash', so with
  ;; `trash-directory' nil it falls into the freedesktop branch and tries to
  ;; move /rpc:builder2:/... into the LOCAL ~/.local/share/Trash -- a
  ;; cross-host copy whose .trashinfo would record an unusable remote path.
  ;; When that blows up, `tramp-skeleton-delete-file' swallows the error in
  ;; `ignore-errors', so treemacs still logs "Deleted ..." while the remote
  ;; file is untouched; `tramp-skeleton-delete-directory' has no such guard,
  ;; so directory deletion fails loudly instead.  This variable (Emacs 30.1+)
  ;; is the supported off-switch both skeletons check, and it sends deletes
  ;; straight to the backend -- tramp-rpc's `file.delete' / `dir.remove'.
  ;; Local files keep their normal trash behaviour.
  (setq remote-file-name-inhibit-delete-by-moving-to-trash t))

;;; remote.el ends here
