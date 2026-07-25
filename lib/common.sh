# shellcheck shell=bash
# Shared paths, logging, small helpers. Sourced by bin/theme.

: "${XDG_CONFIG_HOME:=$HOME/.config}"

# Every consumer config (foot.ini, kitty.conf, tmux.conf, git config, ghostty,
# the nvim plugin) hardcodes this path.
STATE_DIR="$XDG_CONFIG_HOME/theme"
ACTIVE_DIR="$STATE_DIR/active"
PACKS_DIR="$ROOT/packs"
APPS_DIR="$ROOT/apps"

# --- logging ---------------------------------------------------------------

theme_log()  { printf 'theme: %s\n' "$*"; }
theme_err()  { printf 'theme: %s\n' "$*" >&2; }
theme_die()  { theme_err "$*"; exit 1; }

# --- app helpers -----------------------------------------------------------

theme_have() { command -v "$1" >/dev/null 2>&1; }

# Print the pids of NAME owned by this user, one per line. User-scoped so a
# reload signal never reaches another user's processes on a shared machine.
theme_pids_of() { pgrep -u "$UID" -x "$1" 2>/dev/null || true; }

# theme_doctor_line APP STATUS MESSAGE: the one place the doctor table's
# column widths and OK/NEED/SKIP vocabulary are defined.
theme_doctor_line() { printf '  %-10s %-8s %s\n' "$1" "$2" "$3"; }

# --- pack paths ------------------------------------------------------------

# theme_pack_appearance PACK_ID: echo dark|light, or die. Refuse rather than
# default: a typo'd appearance would file the pack on the wrong side and
# silently break toggle.
theme_pack_appearance() {
  local id="$1" appearance
  theme_load_pack_index
  appearance="${THEME_PACK_APPEARANCE[$id]:-}"
  case "$appearance" in
    dark|light) printf '%s\n' "$appearance" ;;
    *) theme_die "$id: colors.json appearance must be 'dark' or 'light'" ;;
  esac
}

theme_require_file() {
  local f="$1" msg="${2:-missing file: $1}"
  [[ -f "$f" && -s "$f" ]] || theme_die "$msg"
}
