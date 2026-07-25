# shellcheck shell=bash
# Apply / reload / state.

# theme_write_state PACK_ID APPEARANCE: both already resolved by the caller.
theme_write_state() {
  local pack_id="$1" appearance="$2"

  printf '%s\n' "$pack_id" >"$STATE_DIR/current"
  # Remember each side independently so appearance toggling restores the
  # user's last light and dark choices.
  printf '%s\n' "$pack_id" >"$STATE_DIR/last-${appearance}"
}

theme_current_id() {
  local f id
  f="$STATE_DIR/current"
  [[ -f "$f" ]] || return 1
  # read builtin, not cat: one line is all the state file holds.
  IFS= read -r id <"$f" || true
  [[ -n "$id" ]] || return 1
  printf '%s\n' "$id"
}

theme_require_current() {
  local id
  id="$(theme_current_id)" || theme_die "no current theme; apply one first"
  theme_load_pack_index
  # A pack can be renamed or removed while its id sits in current.
  [[ -n "${THEME_PACK_APPEARANCE[$id]+set}" ]] \
    || theme_die "current theme '$id' is no longer a pack (try: theme list)"
  printf '%s\n' "$id"
}

theme_apply() {
  local query="$1"
  local pack_id pack_dir appearance

  pack_id="$(theme_resolve_pack "$query")"
  pack_dir="$PACKS_DIR/$pack_id"
  [[ -d "$pack_dir" ]] || theme_die "pack dir missing: $pack_dir"
  # Check the appearance before writing anything, like theme_apps_install checks
  # the pack files, so a bad pack cannot leave active/ half-applied.
  appearance="$(theme_pack_appearance "$pack_id")"

  mkdir -p "$STATE_DIR" "$ACTIVE_DIR"
  theme_log "applying $pack_id  [apps: ${THEME_APPS[*]}]"

  theme_apps_install "$pack_dir"
  theme_write_state "$pack_id" "$appearance"
  # Every command that touches live apps reaches them through this line, so
  # THEME_NO_RELOAD is honoured once, here.
  [[ -n "${THEME_NO_RELOAD:-}" ]] || theme_apps_call reload

  theme_log "current → $pack_id ($appearance)"
}

# Read STATE_DIR/last-APPEARANCE, echoing it only if it still names a pack of
# that appearance. Empty when there is nothing usable to restore.
theme_remembered_for() {
  local target="$1" id=""
  local f="$STATE_DIR/last-${target}"
  [[ -f "$f" ]] || return 0
  IFS= read -r id <"$f" || true
  [[ -n "$id" ]] || return 0
  theme_load_pack_index
  # An unknown id reads as empty here, which covers a pack that was renamed or
  # removed since it was last applied.
  [[ "${THEME_PACK_APPEARANCE[$id]:-}" == "$target" ]] || return 0
  printf '%s\n' "$id"
}

# theme_toggle_target CURRENT TARGET: the pack a toggle out of CURRENT should
# apply, or die explaining why there is none. TARGET is passed in rather than
# derived, because the caller has already read CURRENT's appearance and that read
# is what refuses a pack filed on neither side.
#
# Separate from theme_toggle_appearance so the rule can be asked without applying
# anything: which pack toggle picks is the part with grades in it, and every grade
# below is one a shipped pack reaches or a message you would have to debug.
theme_toggle_target() {
  local current="$1" target="$2" candidate
  # The family wins over the remembered theme: toggling rose-pine should give
  # rose-pine-dawn, not whichever light pack was last applied. The sibling is
  # the family's counterpart at the other appearance, preferring the same
  # variant where the family publishes one.
  candidate="$(theme_sibling_of "$current")"
  # A one-sided family is the only case with no sibling, and the side's last
  # choice is the answer then: it is a theme you picked, which no other rule here
  # can claim.
  [[ -n "$candidate" ]] || candidate="$(theme_remembered_for "$target")"
  # And if you have never applied one, say so. Reaching for any pack of the target
  # appearance would answer with a theme from an unrelated family, which is harder
  # to understand than the sentence naming what is missing.
  #
  # theme_load_pack_index here and not above: both reads above are command
  # substitutions, which populate a subshell's arrays and leave this one's empty.
  # Loading in the branch that needs a lookup also keeps a jq pass off the path a
  # toggle normally takes.
  if [[ -z "$candidate" ]]; then
    theme_load_pack_index
    theme_die "family '${THEME_PACK_FAMILY[$current]}' publishes no $target pack" \
      "and no $target theme was applied before"
  fi
  printf '%s\n' "$candidate"
}

theme_toggle_appearance() {
  local current appearance target next
  current="$(theme_require_current)"
  appearance="$(theme_pack_appearance "$current")"
  case "$appearance" in
    light) target=dark ;;
    dark)  target=light ;;
  esac

  # theme_toggle_target's die takes only the command substitution, so its status is
  # read rather than left to errexit: a caller that wraps a toggle in a condition
  # suppresses -e for this whole body, and without the check the toggle would go on
  # to apply the empty string. The message is already on stderr.
  next="$(theme_toggle_target "$current" "$target")" || exit 1
  theme_log "toggle $appearance → $target"
  theme_apply "$next"
}

# theme_step_target CURRENT LABEL EMPTY_MSG [PACKS_FILTER…]: the pack after
# CURRENT within the list theme_packs prints for the given filter, or die. The one
# place the stepping rules live; the cycle commands differ only in which list they
# walk. Split from theme_step for the same reason as theme_toggle_target: a ring
# walk with two ways to have no answer is worth asking without applying anything.
theme_step_target() {
  local current="$1" label="$2" empty_msg="$3" next
  local -a ids=()
  shift 3

  mapfile -t ids < <(theme_packs "$@")
  # One pack is no ring: stepping would re-apply what is already current.
  ((${#ids[@]} > 1)) || theme_die "$empty_msg"

  next="$(theme_next_in "$current" "${ids[@]}")" \
    || theme_die "current pack '$current' is not in the $label list"
  printf '%s\n' "$next"
}

theme_step() {
  local label="$1" empty_msg="$2" current next
  shift 2
  current="$(theme_require_current)"
  # The status is read, not left to errexit, for the reason spelled out in
  # theme_toggle_appearance.
  next="$(theme_step_target "$current" "$label" "$empty_msg" "$@")" || exit 1
  theme_log "next $label → $next"
  theme_apply "$next"
}

# Move the variant lever: hold family and appearance, step to the family's next
# rendering (everforest hard → medium → soft, modus plain → tinted). Unlike
# cycle, which walks every pack of the current appearance, this stays inside the
# theme you already chose.
theme_cycle_variant() {
  local current appearance family
  current="$(theme_require_current)"
  appearance="$(theme_pack_appearance "$current")"
  theme_load_pack_index
  family="${THEME_PACK_FAMILY[$current]:-$current}"

  theme_step "$appearance variant" \
    "$current has no other $appearance variant in its family" \
    "$appearance" "$family"
}

theme_cycle_appearance() {
  local current appearance
  current="$(theme_require_current)"
  appearance="$(theme_pack_appearance "$current")"

  theme_step "$appearance theme" "no other $appearance theme packs found" \
    "$appearance"
}

theme_show_current() {
  local id
  if ! id="$(theme_current_id)"; then
    theme_log "no theme set"
    theme_log "try: theme list"
    return 0
  fi
  theme_load_pack_index
  # Status reports an unreadable pack as "?" rather than dying: its job is to
  # say what is set, and that is exactly when you need to look.
  printf 'current: %s (%s)\n' "$id" "${THEME_PACK_APPEARANCE[$id]:-?}"
  printf 'name:    %s\n' "${THEME_PACK_NAME[$id]:-?}"
  printf 'active:  %s\n' "$ACTIVE_DIR"
  printf 'apps:    %s\n' "${THEME_APPS[*]}"
}

theme_doctor() {
  local app file
  echo "== paths =="
  echo "root     $ROOT"
  echo "packs    $PACKS_DIR"
  echo "state    $STATE_DIR"
  echo "active   $ACTIVE_DIR"
  echo "current  $(theme_current_id 2>/dev/null || echo '(unset)')"
  echo "apps     ${THEME_APPS[*]}"
  echo
  echo "== active files =="
  for app in "${THEME_APPS[@]}"; do
    file="${THEME_APP_FILES[$app]}"
    if [[ -s "$ACTIVE_DIR/$file" ]]; then
      theme_doctor_line "$app" OK "active/$file"
    else
      theme_doctor_line "$app" NEED "apply a theme (no active/$file)"
    fi
  done
  echo
  theme_doctor_drift
  echo "== live state =="
  theme_apps_call doctor
}

# Does active/ still match the pack it claims to come from? Presence is not
# enough: a pack edited after it was applied leaves active/ holding the older
# render, and nothing else notices. `theme reload` is the fix.
theme_doctor_drift() {
  local id tmp app file err
  local -a drifted=()

  echo "== active vs current pack =="
  if ! id="$(theme_current_id)"; then
    theme_doctor_line pack SKIP "no current theme to compare against"
    echo
    return 0
  fi

  tmp="$(mktemp -d)"
  # Rendering the pack is how drift is measured, so a pack that will not render
  # is reported as that rather than as drift.
  if ! err="$(theme_pack_into "$id" "$tmp" 2>&1)"; then
    # Last line only, minus the tool's own prefix: theme_render explains the
    # cause on the line before, and doctor has one column to say it in.
    err="${err##*$'\n'}"
    theme_doctor_line pack NEED "$id does not render: ${err#theme: }"
    rm -rf "$tmp"
    echo
    return 0
  fi

  for app in "${THEME_APPS[@]}"; do
    file="${THEME_APP_FILES[$app]}"
    cmp -s "$tmp/$file" "$ACTIVE_DIR/$file" || drifted+=("$file")
  done
  rm -rf "$tmp"

  if ((${#drifted[@]} == 0)); then
    theme_doctor_line pack OK "active/ matches $id"
  else
    theme_doctor_line pack NEED "stale vs $id, run \`theme reload\`: ${drifted[*]}"
  fi
  echo
}
