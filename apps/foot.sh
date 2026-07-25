# shellcheck shell=bash
# foot is pull-based and has no reload hook, deliberately: SIGUSR1/SIGUSR2
# switch between the [colors-dark]/[colors-light] sections foot parsed at
# startup, they do not make it re-read foot.ini. A window therefore keeps the
# pack it opened with, and signalling it would only flip between two stale
# palettes. New windows pick up the current pack via the include.
#
# So doctor's job here is the one thing that is knowable: whether the windows
# you have are behind the pack you applied.

theme_foot_doctor() {
  local conf="$ACTIVE_DIR/foot.ini"
  local pid mtime now age behind=0 total=0

  theme_have foot || { theme_doctor_line foot SKIP "foot not installed"; return; }
  # Missing active file is reported by doctor's central active-files check.
  [[ -f "$conf" ]] || return 0

  mtime="$(stat -c %Y "$conf" 2>/dev/null || true)"
  [[ -n "$mtime" ]] || { theme_doctor_line foot SKIP "cannot stat active/foot.ini"; return; }
  now="$(date +%s)"

  # pgrep -x foot, not footclient: in server mode the server is the process that
  # parses the config, and clients render with whatever it holds.
  while IFS= read -r pid; do
    ((total += 1))
    # etimes is the process age in seconds, so now-age is when it started.
    age="$(ps -o etimes= -p "$pid" 2>/dev/null | tr -d ' ' || true)"
    [[ -n "$age" ]] || continue
    ((now - age < mtime)) && ((behind += 1))
  done < <(theme_pids_of foot)

  if ((total == 0)); then
    theme_doctor_line foot SKIP "no foot running"
  elif ((behind > 0)); then
    theme_doctor_line foot NEED \
      "$behind/$total window(s) predate the pack; open a new one"
  else
    theme_doctor_line foot OK "$total window(s) started on the current pack"
  fi
}
