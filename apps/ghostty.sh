# shellcheck shell=bash
# Ghostty reads the selected vendored theme directly from active/ghostty.theme.

theme_ghostty_reload() {
  theme_have ghostty || return 0
  local pids
  pids="$(theme_pids_of ghostty)"
  [[ -n "$pids" ]] || return 0
  # shellcheck disable=SC2086
  if kill -USR2 $pids; then
    theme_log "ghostty: sent SIGUSR2 (config reload)"
  else
    theme_err "ghostty: reload signal failed; reload manually with ctrl+shift+,"
  fi
}
