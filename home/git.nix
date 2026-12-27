{
  ...
}:
{
  # Writes only XDG ~/.config/git/config. Intentionally omits user.name,
  # user.email, signing keys, and url.insteadOf so Cursor Cloud Agent's
  # ~/.gitconfig credentials and user identity remain untouched.
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      rebase.autoStash = true;
      fetch.prune = true;
      diff = {
        algorithm = "histogram";
        colorMoved = "default";
      };
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      dark = true;
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      syntax-theme = "gruvbox-dark";
      plus-style = "syntax #32361a";
      minus-style = "syntax #3c1f1e";
      hunk-header-style = "file line-number syntax";
    };
  };

  programs.lazygit = {
    enable = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
        theme = {
          activeBorderColor = [
            "#fe8019"
            "bold"
          ];
          inactiveBorderColor = [ "#665c54" ];
          selectedLineBgColor = [ "#3c3836" ];
          cherryPickedCommitBgColor = [ "#504945" ];
          cherryPickedCommitFgColor = [ "#fabd2f" ];
          unstagedChangesColor = [ "#fb4934" ];
          defaultFgColor = [ "#ebdbb2" ];
        };
      };
      git.pagers = [
        {
          colorArg = "always";
          pager = "delta --dark --paging=never --line-numbers";
        }
      ];
    };
  };
}
