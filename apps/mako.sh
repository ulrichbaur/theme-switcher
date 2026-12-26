# shellcheck shell=bash
# mako includes active/mako.conf from its own config, and re-reads both on
# `makoctl reload`.

theme_mako_reload() {
  theme_have makoctl || return 0
  pgrep -x mako >/dev/null 2>&1 || return 0
  if makoctl reload; then
    theme_log "mako: reloaded"
  else
    theme_err "mako: could not reload the running instance"
  fi
}

theme_mako_doctor() {
  local config="${XDG_CONFIG_HOME:-$HOME/.config}/mako/config"
  theme_have mako || { theme_doctor_line mako SKIP "mako not installed"; return; }
  if grep -qs '^include=.*theme/active/mako\.conf' "$config"; then
    theme_doctor_line mako OK "config includes active/mako.conf"
  else
    theme_doctor_line mako NEED "include=$ACTIVE_DIR/mako.conf in $config, after the global options"
  fi
}
