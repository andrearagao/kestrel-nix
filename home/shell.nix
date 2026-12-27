{
  pkgs,
  ...
}:
{
  xdg.configFile."zsh/dump-zsh-state.zsh".source = ./dump-zsh-state.zsh;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    completionInit = "autoload -Uz compinit && compinit -i";

    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
    };

    shellAliases = {
      ll = "eza -lah --git --icons=auto";
      la = "eza -a --icons=auto";
      lt = "eza --tree --level=2 --icons=auto";
      v = "nvim";
      lg = "lazygit";
      k = "kubectl";
      bcat = "bat --paging=never";
      quote = "fortune -s | lolcat";
    };

    # Sourced for both interactive and non-interactive zsh sessions (~/.zshenv).
    envExtra = ''
      # Ensure Nix profile is loaded on non-NixOS Linux hosts.
      if [[ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]]; then
        source "$HOME/.nix-profile/etc/profile.d/nix.sh"
      fi

      # Preserve Cursor /exec-daemon wrappers and CI-locked toolchains ahead of Nix.
      typeset -U path PATH
      path=(
        /exec-daemon
        /exec-daemon/tools
        "$HOME/.local/bin"
        /usr/local/go/bin
        /usr/local/cargo/bin
        "$HOME/.bun/bin"
        "$HOME/google-cloud-sdk/bin"
        "$HOME/.nix-profile/bin"
        $path
      )
      export PATH

      # Fallback TERM for terminals whose terminfo may not exist on remote VMs.
      if [[ -n "''${SSH_CONNECTION:-}" ]]; then
        case "''${TERM:-}" in
          xterm-kitty|xterm-ghostty|ghostty)
            export TERM="xterm-256color"
            ;;
        esac
      fi

      # Cursor shell runner compatibility.
      if [[ -r "$HOME/.config/zsh/dump-zsh-state.zsh" ]]; then
        source "$HOME/.config/zsh/dump-zsh-state.zsh"
      fi
    '';

    initContent = ''
      unsetopt xtrace verbose

      # Double-ESC toggles sudo prefix on the current command line.
      sudo-command-line() {
        [[ -z "$BUFFER" ]] && LBUFFER="$(fc -ln -1)"
        if [[ "$BUFFER" == sudo\ * ]]; then
          LBUFFER="''${LBUFFER#sudo }"
        else
          LBUFFER="sudo $LBUFFER"
        fi
      }
      zle -N sudo-command-line
      bindkey '\e\e' sudo-command-line

      # Discreet login greeting for human interactive terminals only.
      if [[ -o interactive && -t 1 && -z "''${KESTREL_QUIET:-}" && -z "''${KESTREL_GREETED:-}" ]]; then
        export KESTREL_GREETED=1
        if command -v fastfetch >/dev/null 2>&1; then
          fastfetch
        fi
        if command -v fortune >/dev/null 2>&1 && command -v lolcat >/dev/null 2>&1; then
          echo
          fortune -s | lolcat -F 0.15
          echo
        fi
      fi
    '';
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
      format = ''
        [╭─ ](fg:#fe8019)$username at $hostname on $os
        [│  ](fg:#fe8019)$directory$git_branch$git_status$rust$golang$nodejs$terraform$kubernetes$nix_shell$cmd_duration
        [╰─](fg:#fe8019)$character'';

      line_break.disabled = true;
      gcloud.disabled = true;

      username = {
        show_always = true;
        style_user = "bold #b8bb26";
        style_root = "bold #fb4934";
        format = "[$user]($style)";
      };

      hostname = {
        ssh_only = false;
        style = "bold #fb4934";
        format = "[$hostname]($style)";
      };

      os = {
        disabled = false;
        style = "#ebdbb2";
        format = "[$name]($style)";
      };

      character = {
        success_symbol = "[>](bold #b8bb26)";
        error_symbol = "[>](bold #fb4934)";
        vimcmd_symbol = "[<](bold #fabd2f)";
      };

      directory = {
        style = "bold #fabd2f";
        truncation_length = 4;
        truncate_to_repo = true;
        format = "[$path]($style)[$read_only]($read_only_style) ";
      };

      git_branch = {
        symbol = "";
        style = "bold #d3869b";
        format = "on [$branch(:$remote_branch)]($style) ";
      };

      git_status = {
        style = "bold #fb4934";
        format = "([\\[$all_status$ahead_behind\\]]($style) )";
      };

      rust = {
        symbol = "rs ";
        style = "#fe8019";
        format = "[$symbol($version)]($style) ";
      };

      golang = {
        symbol = "go ";
        style = "#83a598";
        format = "[$symbol($version)]($style) ";
      };

      nodejs = {
        symbol = "node ";
        style = "#b8bb26";
        format = "[$symbol($version)]($style) ";
      };

      terraform = {
        symbol = "tf ";
        style = "#d3869b";
        format = "[$symbol$workspace]($style) ";
      };

      kubernetes = {
        disabled = false;
        symbol = "k8s:";
        style = "#8ec07c";
        format = "[$symbol$context(\\($namespace\\))]($style) ";
        contexts = [
          {
            context_pattern = "^gke_(?P<project>[^_]+)_(?P<region>[^_]+)_(?P<cluster>.+)$";
            context_alias = "$cluster";
          }
          {
            context_pattern = "^arn:aws:eks:[^:]+:[^:]+:cluster/(?P<cluster>.+)$";
            context_alias = "$cluster";
          }
        ];
      };

      nix_shell = {
        symbol = "nix:";
        style = "#83a598";
        format = "[$symbol$state]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        style = "#fabd2f";
        format = "[$duration]($style) ";
      };
    };
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = false;
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    fileWidget.command = "fd --type f --hidden --follow --exclude .git";
    changeDirWidget.command = "fd --type d --hidden --follow --exclude .git";
    historyWidget.command = "";
    defaultOptions = [
      "--height=45%"
      "--layout=reverse"
      "--border=rounded"
      "--color=bg+:#3c3836,bg:#282828,spinner:#8ec07c,hl:#fabd2f"
      "--color=fg:#ebdbb2,header:#928374,info:#83a598,pointer:#fe8019"
      "--color=marker:#b8bb26,fg+:#fbf1c7,prompt:#fabd2f,hl+:#fe8019"
    ];
  };

  programs.carapace = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
    settings = {
      auto_sync = false;
      update_check = false;
      style = "compact";
      inline_height = 20;
      filter_mode = "global";
      search_mode = "fuzzy";
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
  };

  # Discreet VM-oriented fastfetch layout (no ASCII logo, no desktop-only fields).
  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        type = "none";
      };
      display = {
        separator = " ";
        color = {
          keys = "yellow";
          title = "green";
        };
      };
      modules = [
        {
          type = "title";
          format = "{user-name}@{host-name}";
        }
        {
          type = "custom";
          format = "── Hardware ──────────────────────────";
        }
        {
          type = "cpu";
          key = "  CPU   ";
        }
        {
          type = "memory";
          key = "  RAM   ";
        }
        {
          type = "disk";
          key = "  Disk  ";
          folders = "/";
        }
        {
          type = "custom";
          format = "── Software ──────────────────────────";
        }
        {
          type = "os";
          key = "  OS    ";
        }
        {
          type = "kernel";
          key = "  Kernel";
        }
        {
          type = "shell";
          key = "  Shell ";
        }
        {
          type = "custom";
          format = "── Status ────────────────────────────";
        }
        {
          type = "uptime";
          key = "  Uptime";
        }
        {
          type = "localip";
          key = "  IP    ";
        }
      ];
    };
  };
}
