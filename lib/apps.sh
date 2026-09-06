# shellcheck shell=bash
# App registry and hook dispatch.
#
# One table drives the app list, the file each app expects in active/, and the
# default install step. Adding yazi means one entry here plus
# templates/yazi.conf.tpl.
#
# active/ is rendered from the pack's colors.json at apply time. A file with no
# template (nvim.lua) is copied from the pack instead.
#
# apps/<name>.sh is optional. Define:
#   theme_<name>_install  pack_dir active_file
#                                    extra work after the default copy, for an
#                                    app that cannot read active/ directly
#   theme_<name>_reload              live-reload running instances
#   theme_<name>_doctor              state the pack cannot describe: a stale
#                                    cache, an unreachable socket, a config the
#                                    app moved upstream
# Undefined hooks are skipped, so a module carries no stubs. Active-file presence
# is checked centrally by `theme doctor`.
#
# Every app in the table participates in every apply, so the active files always
# describe one complete pack.

declare -A THEME_APP_FILES=(
  [bat]=bat.tmTheme
  [delta]=delta.gitconfig
  [foot]=foot.ini
  [ghostty]=ghostty.theme
  [kitty]=kitty.conf
  [lazygit]=lazygit.yml
  [nvim]=nvim.lua
  [pi]=pi.json
  [tmux]=tmux.conf
  [waybar]=waybar.css
)

THEME_APPS=()

theme_apps_init() {
  local app file
  # Sorted so list, install, and doctor output are deterministic.
  mapfile -t THEME_APPS < <(printf '%s\n' "${!THEME_APP_FILES[@]}" | sort)

  for app in "${THEME_APPS[@]}"; do
    file="$APPS_DIR/$app.sh"
    [[ -f "$file" ]] || continue
    # shellcheck disable=SC1090
    source "$file"
  done
}

# theme_app_hook APP HOOK: true when apps/APP.sh defines that hook. The one
# place the hook naming convention is spelled out.
theme_app_hook() { declare -F "theme_${1}_${2}" >/dev/null; }

# theme_materialize PACK_DIR DEST: write every app's file for PACK_DIR into DEST,
# rendering the ones with a template and copying the rest. The one place that
# split is decided, so an apply, a doctor drift check and the tests cannot
# disagree about what a pack is supposed to produce.
#
# Dies on the first failure. Callers that must survive one (doctor) run it in a
# subshell, where theme_die takes only the subshell with it.
theme_materialize() {
  local pack_dir="$1" dest="$2" app file tpl json out
  json="$pack_dir/colors.json"
  theme_require_file "$json" "pack missing colors.json: $pack_dir"
  mkdir -p "$dest"

  for app in "${THEME_APPS[@]}"; do
    file="${THEME_APP_FILES[$app]}"
    # Every failure here is checked rather than left to errexit: in an apply this
    # is what keeps active/ whole, and errexit is suppressed in a caller that
    # wraps the apply in a condition.
    if tpl="$(theme_template_for "$file")"; then
      # theme_render's own theme_die kills only the command substitution, so its
      # status has to be read here or a broken template reaches DEST as an empty
      # file.
      out="$(theme_render "$tpl" "$json")" || theme_die "$app: cannot render $file"
      printf '%s\n' "$out" >"$dest/$file" || theme_die "$app: cannot write $file"
    else
      cp -f "$pack_dir/$file" "$dest/$file" \
        || theme_die "$app: cannot copy $file from $pack_dir"
    fi
  done
}

theme_apps_install() {
  local pack_dir="$1" app file staging

  # Check the whole pack before writing anything, so an incomplete pack cannot
  # leave active/ holding a mix of two themes. A generated file needs only its
  # template; one with no template is hand-maintained and has to be there.
  for app in "${THEME_APPS[@]}"; do
    file="${THEME_APP_FILES[$app]}"
    theme_template_for "$file" >/dev/null \
      || theme_require_file "$pack_dir/$file" "$app: pack missing $file"
  done

  # Stage the whole pack, then move it into place. A file that fails partway (a
  # broken template, a full disk, a source that went away) leaves active/ on the
  # old pack instead of a mix, and the failed run's staging dir is cleared by the
  # next one. The moves are renames beside active/ on the same filesystem, so the
  # window where active/ is mixed is eight renames wide with no content being
  # written.
  staging="$STATE_DIR/.staging"
  rm -rf "$staging"
  mkdir -p "$staging"
  theme_materialize "$pack_dir" "$staging"

  # Hooks run after every move, not interleaved with them: bat's install rebuilds
  # a cache for half a second, and that must not sit inside the window above.
  #
  # active/ is always written by the same line, so the registry stays the single
  # source of every filename; a hook only adds to it.
  for app in "${THEME_APPS[@]}"; do
    file="${THEME_APP_FILES[$app]}"
    mv -f "$staging/$file" "$ACTIVE_DIR/$file"
  done
  rmdir "$staging"

  for app in "${THEME_APPS[@]}"; do
    theme_app_hook "$app" install || continue
    "theme_${app}_install" "$pack_dir" "$ACTIVE_DIR/${THEME_APP_FILES[$app]}"
  done
}

theme_apps_call() {
  # theme_apps_call HOOK [args…]  → calls theme_<app>_<hook> for each app that has it
  local hook="$1"
  shift
  local app
  for app in "${THEME_APPS[@]}"; do
    theme_app_hook "$app" "$hook" || continue
    "theme_${app}_${hook}" "$@"
  done
}
