# Portable Linux Spacemacs configuration

This directory is intended to be placed at `~/.spacemacs.d` on a Linux host.
All configuration and the Bearded Arc theme are resolved relative to this
directory. No user name or absolute home-directory path is required.

## Fresh-machine setup

1. Install GNU Emacs and Git. Spacemacs itself supports Emacs 28.2 or newer;
   Emacs 30.1 or newer is recommended because `tramp-rpc` requires it. On an
   older supported Emacs, this configuration automatically keeps normal
   `/ssh:` TRAMP access and disables only `/rpc:`.
2. Install Spacemacs. This configuration was verified against commit
   `a34310ecbbb85fa9a125caee8fba227af1f94fcf` on the `develop` branch:

   ```sh
   git clone https://github.com/syl20bnr/spacemacs ~/.emacs.d
   git -C ~/.emacs.d checkout a34310ecbbb85fa9a125caee8fba227af1f94fcf
   ```

3. Put this directory at `~/.spacemacs.d` and start Emacs. Spacemacs installs
   the declared Elisp packages on first launch. That includes `tramp-rpc`,
   which is fetched from GitHub with a quelpa recipe and brings in Tramp
   (GNU ELPA) and `msgpack` (MELPA) as dependencies, so the first launch needs
   network access and takes noticeably longer than later ones.
4. Run `M-x garam/doctor` after the first launch. It reports optional programs
   that are not present on the new host and names the feature each one enables.

The following native tools provide the complete setup. Package names differ by
distribution, so install them with the host's package manager:

- Base: `git`, `ripgrep`, `ssh`, `scp`, and `tar`.
- `vterm`/lazygit: a C compiler, `cmake`, `make`, `libtool`, and `lazygit`.
  A system `libvterm` development package avoids downloading and building the
  bundled library but is not mandatory.
- C/C++: `clangd` and `clang-format`.
- Python: `zuban` (from a distribution package or `pipx install zuban`).

Missing feature-specific tools do not prevent startup. Zuban is selected only
when its executable exists; otherwise lsp-mode may use another installed Python
server. Lazygit reports an actionable error instead of opening a broken vterm.

## Environment portability

Do not copy or commit `.spacemacs.env`. It contains a snapshot of `HOME`,
`PATH`, SDK paths, and desktop-session values from one machine. This
configuration deliberately imports only `PATH` from the current host's login
shell and retains the process's current `HOME` and session variables.

The preferred font order is D2Coding, DejaVu Sans Mono, Liberation Mono, then
the generic monospace font. D2Coding is therefore optional. For graphical file
icons, install the all-the-icons fonts with `M-x all-the-icons-install-fonts`.

## Layout

- `init.el`: entry point and repository-relative paths
- `config/portability.el`: login-shell PATH import, theme fallback, and doctor
- `config/layers.el`: layers and additional packages
- `config/spacemacs.el`: standard `dotspacemacs/init` startup settings
- `config/keybindings.el`: leader keys and Evil mappings
- `config/editing.el`: indentation and LSP editing behavior
- `config/project-sessions.el`: per-project desktop persistence
- `config/lazygit.el`: lazygit/vterm integration
- `config/remote.el`: TRAMP tuning shared by `/ssh:` and `/rpc:`
- `config/rpc.el`: `tramp-rpc` bootstrap and remote LSP hardening
- `vendor/themes/`: theme shipped with this configuration

Keep `dotspacemacs/emacs-custom-settings` in `init.el`: Spacemacs rewrites that
function whenever Customize saves settings. Reload with `SPC f e R` after
editing the configuration.
