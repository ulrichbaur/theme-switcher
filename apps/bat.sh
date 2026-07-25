# shellcheck shell=bash
# bat loads custom themes by name from its cache; it cannot use a tmTheme path
# directly. Keep one stable registered name and replace its source on each apply.

THEME_BAT_NAME="theme-switcher"
THEME_BAT_THEME_DIR="$XDG_CONFIG_HOME/bat/themes"

# theme_bat_install PACK_DIR ACTIVE_FILE: active/bat.tmTheme is already
# written; bat additionally needs the same data under its themes directory so
# `bat cache --build` can register it.
theme_bat_install() {
  local pack_dir="$1" active_file="$2" dest have_bat=0
  dest="$THEME_BAT_THEME_DIR/${THEME_BAT_NAME}.tmTheme"
  theme_have bat && have_bat=1

  # Rebuilding the cache is half a second, the slowest step of an apply, so skip
  # it when bat already serves this exact theme. The check covers the cache as
  # well as the file, so `theme reload` still repairs a cache that a bat upgrade
  # invalidated.
  if ((have_bat)) && cmp -s "$active_file" "$dest" && theme_bat_cached; then
    return 0
  fi

  mkdir -p "$THEME_BAT_THEME_DIR"
  cp -f "$active_file" "$dest"
  if ((have_bat)); then
    bat cache --build >/dev/null
    # bat exits 0 when it rejects a theme file, and prints nothing, so ask it what
    # it ended up with. Warn rather than die: this runs mid-install, and one
    # unusable app is no reason to abandon the other seven.
    theme_bat_cached \
      || theme_err "bat: rejected $(basename "$pack_dir")/bat.tmTheme; theme not registered"
  fi
}

# Assumes bat is installed; callers guard.
theme_bat_cached() {
  bat --list-themes 2>/dev/null | grep -qF "$THEME_BAT_NAME"
}

theme_bat_doctor() {
  # Ask bat itself: the cache is rebuilt outside this repo and a bat version
  # bump silently invalidates it, dropping the registered theme.
  theme_have bat || { theme_doctor_line bat SKIP "bat not installed"; return; }
  if theme_bat_cached; then
    theme_doctor_line bat OK "$THEME_BAT_NAME registered in bat cache"
  else
    theme_doctor_line bat NEED "run \`bat cache --build\` ($THEME_BAT_NAME not in cache)"
  fi
}
