# shellcheck shell=bash

theme_tmux_reload() {
  local conf
  conf="$ACTIVE_DIR/tmux.conf"
  theme_have tmux || return 0
  tmux list-sessions >/dev/null 2>&1 || return 0

  # tmux's own parse error goes to stderr: it names the line, and a malformed
  # generated tmux.conf is the thing this is most likely to catch.
  if tmux source-file "$conf"; then
    theme_log "tmux: sourced active/tmux.conf"
  else
    theme_err "tmux: source-file failed"
  fi
}
