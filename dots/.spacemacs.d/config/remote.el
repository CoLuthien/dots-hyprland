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
    (add-to-list 'tramp-remote-path 'tramp-own-remote-path)))

;;; remote.el ends here
