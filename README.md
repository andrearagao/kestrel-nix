# kestrel-nix

Declarative [Home Manager](https://github.com/nix-community/home-manager) flake for Kestrel Cloud Agent VMs and Linux developer workstations.

## Design Boundaries

- **100% reproducible, pinned `nixpkgs` (`nixos-26.11`)** — zero runtime plugin fetches or unpinned binary curls.
- **Zero shadowing of `infinity-core`'s `deploy/ci-tools.lock.json`** — `go`, `rust`, `bun`, `kubectl`, `helm`, `opentofu`, `golangci-lint`, `actionlint`, `shellcheck`, `gitleaks`, `kubeconform`, `argocd`, `kind`, and Cursor's `/exec-daemon/gh` are intentionally excluded from this flake.
- **Zero personal secrets or git identity** — writes only `~/.config/git/config` for `delta` and diff/merge ergonomics, leaving `~/.gitconfig` untouched.

## What's Included

- **IDE-capable Neovim 0.12** (`home/neovim.nix`):
  - Native `vim.lsp.config` / `vim.lsp.enable` for **Terraform/OpenTofu** (`terraform-ls`), **Rust** (`rust-analyzer`), **Go** (`gopls` + `goimports`), **TypeScript/JS** (`typescript-language-server` + `prettier`), **JSON/JSONC** (`vscode-json-language-server` + `SchemaStore-nvim` + `prettier`), plus Nix (`nil`) and Bash (`bash-language-server` + `shfmt`).
  - Prebuilt Nix Treesitter `.so` grammars for all target languages.
  - Nix-bundled plugins: `blink.cmp`, `conform.nvim`, `telescope.nvim` (+ `fzf-native`), `oil.nvim`, `gitsigns.nvim`, `trouble.nvim`, `lualine.nvim`, `fidget.nvim`, `which-key.nvim`, `indent-blankline`, `nvim-autopairs`, `Comment.nvim`, `gruvbox.nvim`.
- **Shell & Terminal Flare** (`home/shell.nix`, `home/fish.nix`):
  - `fish` installed via Nix and configured in Cursor Remote Machine settings (`~/.cursor-server/data/Machine/settings.json`) as `terminal.integrated.defaultProfile.linux` so opening a terminal in Cursor launches Fish without replacing `zsh` or `bash` as the OS/automation shell.
  - `zsh` (autosuggestions, syntax highlighting, `dump-zsh-state.zsh` for Cursor's shell runner, double-ESC `sudo`), `starship` (Gruvbox framed prompt), `direnv` + `nix-direnv`, `carapace`, `atuin` (local-only), `zoxide`, `fzf` (Gruvbox) — wired for both `fish` and `zsh`.
  - Discreet VM-oriented `fastfetch` (`--logo none`) + `fortune -s | lolcat` flare on interactive terminal open (disable with `KESTREL_QUIET=1`, re-run anytime with `quote`).
- **System Monitors** (`home/monitoring.nix`): `btop` and `bottom` (`btm`), both styled in Gruvbox Dark.
- **Git, Kubernetes, Tmux, Rust Linker** (`home/git.nix`, `home/k9s.nix`, `home/tmux.nix`, `home/rust-linker.nix`):
  - `delta` (side-by-side Gruvbox diffs), `lazygit`, `difftastic`.
  - `k9s` (Gruvbox Dark skin + `dp`/`sec`/`jo`/`np` aliases), `kubectx`, `stern`.
  - `tmux` (vi mode, mouse, OSC 52 clipboard, extended-keys, Gruvbox bar with mtime-cached git + k8s context).
  - `mold` + `mold-cc` wrapper wired via `~/.cargo/config.toml` (`target.<triple>.linker`), `sccache`, `cargo-nextest`, `cargo-audit`, `cargo-deny`.

## Bootstrap on a Cursor Cloud Agent VM (Ubuntu, no systemd)

```bash
# 1. Install single-user Nix (no systemd required)
sudo install -d -m 0755 -o ubuntu -g ubuntu /nix
curl -L https://nixos.org/nix/install | sh -s -- --no-daemon --yes
mkdir -p ~/.config/nix
printf 'experimental-features = nix-command flakes\nsandbox = false\n' > ~/.config/nix/nix.conf
. ~/.nix-profile/etc/profile.d/nix.sh

# 2. Activate kestrel-nix
nix run github:nix-community/home-manager/release-26.11 -- \
  switch --flake github:andrearagao/kestrel-nix#kestrel -b bak
```

For `aarch64-linux`, substitute `#kestrel-arm64`.
