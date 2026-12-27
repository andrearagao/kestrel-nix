{
  pkgs,
  ...
}:
let
  rightStatus = pkgs.writeShellScript "tmux-right-status" ''
    pane_path="''${1:-$PWD}"
    parts=()

    if branch="$(git -C "$pane_path" symbolic-ref --short HEAD 2>/dev/null || git -C "$pane_path" rev-parse --short HEAD 2>/dev/null)"; then
      parts+=("#[fg=#b8bb26]git:$branch")
    fi

    kubeconfig="''${KUBECONFIG:-$HOME/.kube/config}"
    kubeconfig="''${kubeconfig%%:*}"
    if [[ -r "$kubeconfig" ]]; then
      cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/kestrel-tmux"
      mkdir -p "$cache_dir"
      cache_file="$cache_dir/k8s-ctx"
      mtime="$(stat -c %Y "$kubeconfig" 2>/dev/null || echo 0)"
      cached=""
      if [[ -r "$cache_file" ]]; then
        IFS=$'\t' read -r cached_mtime cached_ctx < "$cache_file" || true
        if [[ "$cached_mtime" == "$mtime" ]]; then
          cached="$cached_ctx"
        fi
      fi
      if [[ -z "$cached" ]]; then
        cached="$(awk '/^current-context:/{print $2; exit}' "$kubeconfig" 2>/dev/null || true)"
        printf '%s\t%s\n' "$mtime" "$cached" > "$cache_file"
      fi
      if [[ -n "$cached" ]]; then
        parts+=("#[fg=#8ec07c]k8s:$cached")
      fi
    fi

    parts+=("#[fg=#ebdbb2]%H:%M")
    IFS=" "
    printf '%s' "''${parts[*]}" | sed 's/ #\[/ #[fg=#665c54]| #[/'
  '';
in
{
  programs.tmux = {
    enable = true;
    shell = "${pkgs.zsh}/bin/zsh";
    terminal = "tmux-256color";
    keyMode = "vi";
    mouse = true;
    escapeTime = 0;
    baseIndex = 1;
    historyLimit = 50000;
    extraConfig = ''
      set -ag terminal-overrides ",*:RGB"
      set -s set-clipboard on
      set -s extended-keys on
      set -as terminal-features 'xterm*:extkeys'
      set -g renumber-windows on
      set -g focus-events on

      # Pane splitting preserving current directory
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # Vi-style pane navigation
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # Gruvbox Dark status bar
      set -g status-position top
      set -g status-interval 5
      set -g status-style "bg=#282828,fg=#ebdbb2"
      set -g status-left-length 32
      set -g status-right-length 96
      set -g status-left "#[bg=#fabd2f,fg=#282828,bold] #S #[bg=#282828,fg=#fabd2f] "
      set -g status-right "#(${rightStatus} #{pane_current_path}) "
      setw -g window-status-format "#[fg=#928374] #I:#W "
      setw -g window-status-current-format "#[bg=#3c3836,fg=#fe8019,bold] #I:#W "
      set -g pane-border-style "fg=#504945"
      set -g pane-active-border-style "fg=#fe8019"
      set -g message-style "bg=#3c3836,fg=#fabd2f"
    '';
  };
}
