# Helper used by Cursor's integrated shell runner when invoking zsh -c.
# Prevents "command not found: dump_zsh_state" in non-interactive shells.
dump_zsh_state() {
  local state_file="${1:-}"
  [[ -z "$state_file" ]] && return 0

  {
    printf '#!/usr/bin/env zsh\n'
    printf 'cd %q\n' "$PWD"
    local var val
    for var in ${(k)parameters[(R)*export*]}; do
      [[ "$var" =~ '^[A-Za-z_][A-Za-z0-9_]*$' ]] || continue
      case "$var" in
        _|PWD|OLDPWD|SHLVL|RANDOM|SECONDS|LINENO|EPOCHSECONDS|EPOCHREALTIME|HISTCMD|PIPESTATUS|status)
          continue
          ;;
      esac
      val="${(P)var}"
      printf 'export %s=%q\n' "$var" "$val"
    done
  } >| "$state_file" 2>/dev/null || true
}
