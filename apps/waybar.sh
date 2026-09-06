# shellcheck shell=bash

# waybar re-reads its CSS on SIGUSR2 (config `on-sigusr2`, default "reload"),
# and style.css imports active/waybar.css, so the signal is the whole reload.
theme_waybar_reload() {
  theme_have waybar || return 0
  pgrep -x waybar >/dev/null 2>&1 || return 0
  if pkill -USR2 -x waybar; then
    theme_log "waybar: sent SIGUSR2 (style reload)"
  else
    theme_err "waybar: could not signal running instance"
  fi
}
