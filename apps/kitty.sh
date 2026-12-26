# shellcheck shell=bash

# Print every reachable kitty remote-control address, one per line.
#
# A command run inside tmux cannot use kitty's controlling-terminal transport.
# KITTY_LISTEN_ON can also be stale when a long-lived tmux server is attached
# from another kitty instance, so contact every configured per-process socket
# instead.
theme_kitty_addresses() {
  local socket socket_glob
  local -a addresses=()

  [[ -n "${KITTY_LISTEN_ON:-}" ]] && addresses+=("$KITTY_LISTEN_ON")
  # Must match `listen_on` in kitty.conf.
  socket_glob="${THEME_KITTY_SOCKET_GLOB:-/tmp/kitty-*}"
  while IFS= read -r socket; do
    [[ -S "$socket" && -O "$socket" ]] || continue
    addresses+=("unix:$socket")
  done < <(compgen -G "$socket_glob" || true)

  # KITTY_LISTEN_ON normally names a socket the glob finds too, so drop repeats
  # or we set colors on the same window twice and miscount instances. Keep the
  # first occurrence: that is the window we are running in.
  ((${#addresses[@]})) || return 0
  printf '%s\n' "${addresses[@]}" | awk '!seen[$0]++'
}

theme_kitty_reload() {
  local conf address
  local succeeded=0 total=0

  conf="$ACTIVE_DIR/kitty.conf"
  theme_have kitty || return 0

  # Per-address output stays quiet: a stale socket is the expected case, and the
  # summary below says which of the three outcomes it was.
  while IFS= read -r address; do
    ((total += 1))
    if kitty @ --to "$address" set-colors --all --configured "$conf" \
        >/dev/null 2>&1; then
      ((succeeded += 1))
    fi
  done < <(theme_kitty_addresses)

  if ((succeeded > 0)); then
    theme_log "kitty: reloaded colors ($succeeded/$total instance(s))"
  elif ((total > 0)); then
    theme_err \
      "kitty: $total socket(s) found, none answered; check allow_remote_control"
  else
    theme_log "kitty: no remote-control socket; new windows use the include"
  fi
}

theme_kitty_doctor() {
  # Probe the running instances rather than kitty.conf: a window started before
  # listen_on / allow_remote_control were set has no socket, which is the
  # failure that actually breaks live reload. With no kitty running there is
  # nothing to probe, so the config is all there is to check.
  local address reachable=0 total=0 conf
  theme_have kitty || { theme_doctor_line kitty SKIP "kitty not installed"; return; }

  while IFS= read -r address; do
    ((total += 1))
    kitty @ --to "$address" ls >/dev/null 2>&1 && ((reachable += 1))
  done < <(theme_kitty_addresses)

  if ((total == 0)) && ! pgrep -x kitty >/dev/null 2>&1; then
    conf="${XDG_CONFIG_HOME:-$HOME/.config}/kitty/kitty.conf"
    if grep -qsE '^[[:space:]]*allow_remote_control[[:space:]]+(yes|socket|socket-only|password)' "$conf" \
      && grep -qsE '^[[:space:]]*listen_on[[:space:]]+unix:' "$conf"; then
      theme_doctor_line kitty OK "no kitty running; kitty.conf enables remote control"
    else
      theme_doctor_line kitty NEED \
        "no kitty running, and $conf lacks allow_remote_control socket-only or listen_on unix:/tmp/kitty-{kitty_pid}"
    fi
    return
  fi

  if ((reachable > 0)); then
    theme_doctor_line kitty OK "remote control reachable ($reachable/$total)"
  elif ((total > 0)); then
    theme_doctor_line kitty NEED \
      "$total socket(s) found, none answered; check allow_remote_control"
  else
    theme_doctor_line kitty NEED \
      "no socket; set listen_on unix:/tmp/kitty-{kitty_pid} and restart kitty"
  fi
}
