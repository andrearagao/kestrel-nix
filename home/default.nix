{
  lib,
  ...
}:
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./fish.nix
    ./neovim.nix
    ./monitoring.nix
    ./git.nix
    ./k9s.nix
    ./tmux.nix
    ./rust-linker.nix
  ];

  programs.home-manager.enable = true;
  xdg.enable = true;

  home.stateVersion = lib.mkDefault "26.11";

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "less -FRX";
    BAT_THEME = "gruvbox-dark";
  };
}
