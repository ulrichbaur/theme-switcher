#!/usr/bin/env bash
# theme-switcher tests. No framework: a few assertion helpers, bash and jq.
#
# `set -euo pipefail` must match bin/theme, or the suite exercises different code:
# the pack index memo guard relies on how -e treats a failing && list, and
# theme_sibling_of reads with `read` instead of `head -1` because of pipefail.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$(cd "$HERE/.." && pwd)"
GRID="$HERE/fixtures/grid"
RENDER="$HERE/fixtures/render"

command -v jq >/dev/null || { printf 'jq is required\n' >&2; exit 1; }

THEME_BIN="$SRC/bin/theme"
[[ -x "$THEME_BIN" ]] || { printf 'no theme launcher under %s/bin\n' "$SRC" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Everything the suite writes lands under TMP: common.sh derives STATE_DIR from
# XDG_CONFIG_HOME at source time, and the smoke case rebuilds a bat cache that
# must not be the real one.
export XDG_CONFIG_HOME="$TMP/config" XDG_CACHE_HOME="$TMP/cache"
mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"

# Sourced at top level, and it has to be: the libs declare their index arrays
# with `declare -a`, which inside a function would create locals that vanish on
# return. ROOT is the seam the suite steers with: every path in common.sh derives
# from it, so pointing it at the fixtures redirects pack discovery without a
# test-only knob in the tool. Individual derived paths are moved where a case needs
# the real tree instead: APPS_DIR below, PACKS_DIR and TEMPLATES_DIR in
# expect_real_pack and case_staging.
ROOT="$GRID"
export ROOT
# common.sh first, as in bin/theme: it sets XDG_CONFIG_HOME for apps/bat.sh.
for lib in common pack apps apply render check; do
  # shellcheck disable=SC1090
  source "$SRC/lib/$lib.sh"
done

# As in bin/theme, so THEME_APPS is populated and the app hooks are the real ones.
# APPS_DIR is overridden because it derives from ROOT, which points at fixtures
# that carry packs and no app modules.
APPS_DIR="$SRC/apps"
theme_apps_init

declare -i cases=0 failed=0

ok()   { printf '  ok   %s\n' "$1"; }
bad()  { printf '  FAIL %s\n' "$1" >&2; [[ -z "${2:-}" ]] || printf '%s\n' "$2" >&2; }
# An assertion that needs an app this machine does not have. Says so rather than
# passing, which would read as proof it never gathered.
skip() { printf '  skip %s\n' "$1"; }

# assert_eq NAME GOT WANT
assert_eq() {
  [[ "$2" == "$3" ]] && { ok "$1"; return 0; }
  bad "$1" "         want: [$3]
         got:  [$2]"
  return 1
}

# assert_dies NAME WANTED_STDERR CMD…: CMD runs in a command substitution, so
# its die is a status and not the end of the suite (see theme_die).
assert_dies() {
  local name="$1" want="$2" out status=0
  shift 2
  out="$("$@" 2>&1)" || status=$?
  if ((status == 0)); then
    bad "$name" "         expected a failure, got success: [$out]"
    return 1
  fi
  if [[ "$out" != *"$want"* ]]; then
    bad "$name" "         want stderr containing: [$want]
         got: [$out]"
    return 1
  fi
  ok "$name"
}

run_case() {
  local name="$1"
  shift
  cases+=1
  printf '%s\n' "$name"
  "$@" || { failed+=1; bad "^ case '$name' failed"; }
}

# index_in ROOT_DIR: load ROOT_DIR's pack index and print the ids it yields.
#
# A subshell function, and it has to be: theme_load_pack_index memoises, so the
# index the cases below share cannot be replaced in this process. Re-sourcing the
# two libs inside the subshell re-runs their `declare -a`, which resets the arrays
# for the subshell alone and leaves the ambient index intact.
index_in() (
  ROOT="$1"
  # shellcheck disable=SC1090
  source "$SRC/lib/common.sh"
  # shellcheck disable=SC1090
  source "$SRC/lib/pack.sh"
  theme_packs
)

# pack_set NAME PACK_JSON…: build a pack tree under TMP from `id=json` pairs and
# echo its root. Generated rather than committed: each of these sets exists for one
# refusal and would be scenery beside the grid fixtures.
pack_set() {
  local root="$TMP/set-$1" entry id
  shift
  rm -rf "$root"
  for entry in "$@"; do
    id="${entry%%=*}"
    mkdir -p "$root/packs/$id"
    printf '%s\n' "${entry#*=}" >"$root/packs/$id/colors.json"
  done
  printf '%s\n' "$root"
}

# assert_cli_dies NAME WANTED_OUTPUT ARGS…: the launcher as a child, required to
# fail. Its own config root, so a case cannot write the state the others read, and
# THEME_NO_RELOAD in case an argument ever reaches an apply.
assert_cli_dies() {
  local name="$1" want="$2" out status=0
  shift 2
  out="$(THEME_NO_RELOAD=1 XDG_CONFIG_HOME="$TMP/cli" "$THEME_BIN" "$@" 2>&1)" || status=$?
  if ((status == 0)); then
    bad "$name" "         expected a failure, got success: [$out]"
    return 1
  fi
  if [[ "$out" != *"$want"* ]]; then
    bad "$name" "         want output containing: [$want]
         got: [$out]"
    return 1
  fi
  ok "$name"
}

# assert_cli NAME WANTED_OUTPUT ARGS…: the same, required to succeed.
assert_cli() {
  local name="$1" want="$2" out
  shift 2
  if ! out="$(THEME_NO_RELOAD=1 XDG_CONFIG_HOME="$TMP/cli" "$THEME_BIN" "$@" 2>&1)"; then
    bad "$name" "         command failed: [$out]"
    return 1
  fi
  if [[ "$out" != *"$want"* ]]; then
    bad "$name" "         want output containing: [$want]
         got: [$out]"
    return 1
  fi
  ok "$name"
}

# --- cases -------------------------------------------------------------------
#
# Every case below reads the same fixture set, so they share one index load,
# which is also the only arrangement theme_load_pack_index's memo allows in a
# single process. case_render is the exception: it calls theme_render with
# explicit paths and never touches the pack index.

# What fixtures/render/probe.tpl must expand to. Taken as an argument pair rather
# than written twice, so the light and dark renders are asserted whole and the
# only difference between the two expectations is the one line that may differ.
#
# Every value here is spelled out: the rest of the suite compares one render
# against another, which agrees with itself no matter what the renderer resolves a
# role to.
want_probe() {
  local appearance="$1" dark="$2"
  cat <<EOF
name=Fixture Probe
appearance=$appearance dark=$dark
upstream=https://example.invalid/fx-render
role=#fdfcfb bare=fdfcfb
literal=#72a7bc literal_bare=72a7bc
none=none
array=#101112 #fdfcfb #0f0e0d
palette=#abcdef
repeat=#101112 #101112
EOF
}

# The renderer on its own: a role resolved against the palette, a '#' literal and
# a "none" passed through untouched, bare.* with the '#' stripped, term as an
# array, a palette key named directly, one placeholder twice, and the identity and
# upstream scalars. Every one of those appears in a real pack or a real template.
#
# theme_render takes both paths, so no ROOT, PACKS_DIR or index load is involved.
case_render() {
  local rc=0
  local light="$TMP/render-light.json" badkey="$TMP/render-badkey.json"
  local nopal="$TMP/render-nopal.json" orphan="$TMP/render-orphan.tpl"

  assert_eq "render: every placeholder kind, dark" \
    "$(theme_render "$RENDER/probe.tpl" "$RENDER/colors.json")" \
    "$(want_probe dark true)" || rc=1

  # {{dark}} is the one place a template is told which way round the appearance
  # runs, so it is the one thing appearance may change. Nothing else in the render
  # is allowed to move with it, which is what asserting the whole output covers.
  jq '.appearance="light"' "$RENDER/colors.json" >"$light"
  assert_eq "render: appearance changes the dark flag and nothing else" \
    "$(theme_render "$RENDER/probe.tpl" "$light")" \
    "$(want_probe light false)" || rc=1

  # A role naming a palette key that is not there. The jq message names the key,
  # and it is the reason theme check exists.
  jq '.ui.fg="nope"' "$RENDER/colors.json" >"$badkey"
  assert_dies "render: a role naming an unknown palette key" \
    "unknown palette key: nope" \
    theme_render "$RENDER/probe.tpl" "$badkey" || rc=1

  jq 'del(.palette)' "$RENDER/colors.json" >"$nopal"
  assert_dies "render: a pack with no palette" "colors.json has no palette" \
    theme_render "$RENDER/probe.tpl" "$nopal" || rc=1

  # A placeholder no pack defines has to fail here: kitty and foot ignore lines
  # they cannot parse, so the alternative is a half-applied theme.
  printf 'x={{ui.no_such_role}}\n' >"$orphan"
  assert_dies "render: an unexpanded placeholder names itself" \
    "unexpanded placeholders: {{ui.no_such_role}}" \
    theme_render "$orphan" "$RENDER/colors.json" || rc=1

  return "$rc"
}

make_foot_mock() {
  local version="$1" status="$2"
  mkdir -p "$TMP/mock-foot"
  printf '#!/usr/bin/env bash\nprintf "%%s\\n" %q\nexit %d\n' \
    "$version" "$status" >"$TMP/mock-foot/foot"
  chmod +x "$TMP/mock-foot/foot"
}

foot_render_with_path() (
  PATH="$1"
  theme_foot_render "$SRC/templates/foot.ini.tpl" \
    "$SRC/packs/rose-pine/colors.json"
)

foot_output_layout() {
  case "$1" in
    *'initial-color-theme=dark'*'[colors-dark]'*) printf 'modern\n' ;;
    *'[cursor]'*'[colors]'*) printf 'legacy\n' ;;
    *) printf 'invalid\n' ;;
  esac
}

case_foot_render() {
  local rc=0 out path saved_templates="$TEMPLATES_DIR"
  TEMPLATES_DIR="$SRC/templates"
  mkdir -p "$TMP/no-foot"
  ln -s "$(command -v jq)" "$TMP/no-foot/jq"

  make_foot_mock 'foot version 1.25.9' 0
  path="$TMP/mock-foot:$PATH"
  out="$(foot_render_with_path "$path")"
  assert_eq "foot: versions before 1.26 use the legacy layout" \
    "$(foot_output_layout "$out")" "legacy" || rc=1

  make_foot_mock 'foot version 1.26.0' 0
  out="$(foot_render_with_path "$path")"
  assert_eq "foot: version 1.26 uses the modern layout" \
    "$(foot_output_layout "$out")" "modern" || rc=1

  make_foot_mock 'foot version 1.28.2' 0
  out="$(foot_render_with_path "$path")"
  assert_eq "foot: version 1.28 uses the modern layout" \
    "$(foot_output_layout "$out")" "modern" || rc=1

  make_foot_mock 'foot version unknown' 0
  out="$(foot_render_with_path "$path")"
  assert_eq "foot: an unparseable version uses the modern layout" \
    "$(foot_output_layout "$out")" "modern" || rc=1

  make_foot_mock 'foot version 1.25.0' 1
  out="$(foot_render_with_path "$path")"
  assert_eq "foot: a failed version check uses the modern layout" \
    "$(foot_output_layout "$out")" "modern" || rc=1

  out="$(foot_render_with_path "$TMP/no-foot")"
  assert_eq "foot: no executable uses the modern layout" \
    "$(foot_output_layout "$out")" "modern" || rc=1

  TEMPLATES_DIR="$saved_templates"
  return "$rc"
}

lazygit_authors_with() (
  export GIT_CONFIG_GLOBAL="$1"
  theme_lazygit_render "$SRC/templates/lazygit.yml.tpl" \
    "$SRC/packs/rose-pine/colors.json" \
    | sed -n '/authorColors:/,/theme:/p' | sed '1d;$d'
)

# The git user comes from the global config alone, so the case points
# GIT_CONFIG_GLOBAL at a file it writes. A quote in the name has to survive YAML's
# single-quoted form.
case_lazygit_render() {
  local rc=0 saved_templates="$TEMPLATES_DIR"
  local named="$TMP/gitconfig-named" empty="$TMP/gitconfig-empty"
  TEMPLATES_DIR="$SRC/templates"
  printf '[user]\n\tname = Jo O'\''Hara\n' >"$named"
  : >"$empty"

  assert_eq "lazygit: the git user takes chrome.accent, everyone else chrome.author" \
    "$(lazygit_authors_with "$named")" \
    "    'Jo O''Hara': '#9ccfd8'
    '*': '#ebbcba'" || rc=1

  assert_eq "lazygit: no user.name leaves the wildcard alone" \
    "$(lazygit_authors_with "$empty")" \
    "    '*': '#ebbcba'" || rc=1

  TEMPLATES_DIR="$saved_templates"
  return "$rc"
}

case_grid() {
  local rc=0
  local -a ring=()

  assert_eq "sibling: same variant at the other appearance" \
    "$(theme_sibling_of fx-ever-dark)" "fx-ever-light" || rc=1
  assert_eq "sibling: light rendering under a different variant" \
    "$(theme_sibling_of fx-rp)" "fx-rp-dawn" || rc=1
  assert_eq "sibling: nothing when the family has no counterpart" \
    "$(theme_sibling_of fx-solo-dark)" "" || rc=1
  assert_eq "family: a pack with no family field stands alone" \
    "$(theme_family_members fx-orphan)" "" || rc=1
  assert_eq "family: an empty variant beside a named one" \
    "$(theme_family_members fx-modus-l light)" "fx-modus-l-tinted" || rc=1

  # Two dark packs, neither sharing the light pack's variant, so the second
  # preference group has to choose. Priority decides and id order would not:
  # fx-pri-a sorts first by id and fx-pri-b wins on priority.
  assert_eq "sibling: priority picks between two same-appearance packs" \
    "$(theme_sibling_of fx-pri-light)" "fx-pri-b" || rc=1
  assert_eq "family: ordered by priority, not id" \
    "$(theme_family_members fx-pri-light dark | tr '\n' ' ')" "fx-pri-b fx-pri-a " || rc=1

  mapfile -t ring < <(theme_packs dark ever)
  assert_eq "packs: filtered by appearance and family, in priority order" \
    "${ring[*]}" "fx-ever-dark fx-ever-dark-med fx-ever-dark-soft" || rc=1
  assert_eq "ring: wraps at the end rather than oscillating" \
    "$(theme_next_in fx-ever-dark-soft "${ring[@]}")" "fx-ever-dark" || rc=1
  assert_eq "ring: reports a current pack outside the list" \
    "$(theme_next_in fx-rp "${ring[@]}" || echo '(not in list)')" "(not in list)" || rc=1

  # family, then priority, and appearance is not a key: fx-pri-light's priority falls
  # between those of the two dark packs, so a listing that groups by appearance cannot
  # produce this order.
  assert_eq "list: ordered by family, priority, appearance ignored" \
    "$(theme_list_packs | awk 'NF {printf "%s ", $1}')" \
    "fx-ever-dark fx-ever-dark-med fx-ever-dark-soft fx-ever-light fx-orphan fx-modus-l fx-modus-l-tinted fx-pri-b fx-pri-light fx-pri-a fx-rp fx-rp-dawn fx-solo-dark " || rc=1

  return "$rc"
}

# What the index refuses. priority has no default, so an absent one, a non-numeric
# one and a collision inside a family are all refused where the index is read, which
# every command does. The grid fixtures cannot cover these: a bad set has to be a
# different set, and the memo allows one index per process.
case_index() {
  local rc=0 dir
  local -a ids=()
  local ok_pack='{"name":"OK","appearance":"dark","family":"fx","priority":10}'

  dir="$(pack_set nopri "fx-nopri={\"name\":\"N\",\"appearance\":\"dark\",\"family\":\"fx\"}")"
  assert_dies "index: a pack with no priority" \
    "fx-nopri: colors.json must set an integer priority" index_in "$dir" || rc=1

  dir="$(pack_set badpri \
    "fx-badpri={\"name\":\"B\",\"appearance\":\"dark\",\"family\":\"fx\",\"priority\":\"high\"}")"
  assert_dies "index: a priority that is not an integer" \
    "priority must be an integer, got 'high'" index_in "$dir" || rc=1

  # Negative and zero are integers and must pass: the field orders a family, and
  # leaving room below the first pack is the reason to allow it.
  dir="$(pack_set edgepri \
    "fx-zero={\"name\":\"Z\",\"appearance\":\"dark\",\"family\":\"fx\",\"priority\":0}" \
    "fx-neg={\"name\":\"N\",\"appearance\":\"dark\",\"family\":\"fx\",\"priority\":-10}")"
  mapfile -t ids < <(index_in "$dir")
  assert_eq "index: zero and negative priorities order a family" \
    "${ids[*]}" "fx-neg fx-zero" || rc=1

  dir="$(pack_set dup \
    "fx-dup-a={\"name\":\"A\",\"appearance\":\"dark\",\"family\":\"fx\",\"priority\":10}" \
    "fx-dup-b={\"name\":\"B\",\"appearance\":\"light\",\"family\":\"fx\",\"priority\":10}")"
  assert_dies "index: two packs of one family at the same priority" \
    "fx-dup-b: colors.json priority 10 is already taken in family 'fx' by fx-dup-a" \
    index_in "$dir" || rc=1

  # Appearance is not part of the key, so the collision above holds across the
  # light/dark line, and a priority shared by two *families* is not a collision.
  dir="$(pack_set twofam \
    "fx-one={\"name\":\"1\",\"appearance\":\"dark\",\"family\":\"one\",\"priority\":10}" \
    "fx-two={\"name\":\"2\",\"appearance\":\"dark\",\"family\":\"two\",\"priority\":10}")"
  mapfile -t ids < <(index_in "$dir")
  assert_eq "index: the same priority in two families is fine" \
    "${ids[*]}" "fx-one fx-two" || rc=1

  # The refusal is the whole set, not the one pack: an unorderable family has no
  # correct answer to fall back to, so a good pack alongside it does not list.
  dir="$(pack_set mixed "fx-ok=$ok_pack" \
    "fx-nopri={\"name\":\"N\",\"appearance\":\"dark\",\"family\":\"other\"}")"
  assert_eq "index: a bad pack takes the whole set down with it" \
    "$(index_in "$dir" 2>/dev/null)" "" || rc=1

  return "$rc"
}

case_resolve() {
  local rc=0

  assert_eq "resolve: an exact id beats a longer id it prefixes" \
    "$(theme_resolve_pack fx-rp)" "fx-rp" || rc=1
  assert_eq "resolve: unique prefix" \
    "$(theme_resolve_pack fx-rp-daw)" "fx-rp-dawn" || rc=1
  assert_dies "resolve: ambiguous prefix" "ambiguous pack 'fx-ever'" \
    theme_resolve_pack fx-ever || rc=1
  assert_dies "resolve: unknown id" "unknown pack 'fx-nope'" \
    theme_resolve_pack fx-nope || rc=1

  return "$rc"
}

case_remembered() {
  local rc=0
  mkdir -p "$STATE_DIR"

  printf 'fx-gone\n' >"$STATE_DIR/last-dark"
  assert_eq "remembered: a pack that no longer exists reads as nothing" \
    "$(theme_remembered_for dark)" "" || rc=1
  printf 'fx-rp\n' >"$STATE_DIR/last-dark"
  assert_eq "remembered: a live pack of that appearance" \
    "$(theme_remembered_for dark)" "fx-rp" || rc=1
  printf 'fx-rp\n' >"$STATE_DIR/last-light"
  assert_eq "remembered: a pack of the wrong appearance reads as nothing" \
    "$(theme_remembered_for light)" "" || rc=1

  printf 'fx-rp\n' >"$STATE_DIR/current"
  assert_eq "current: a live pack passes through" \
    "$(theme_require_current)" "fx-rp" || rc=1
  printf 'fx-gone\n' >"$STATE_DIR/current"
  assert_dies "current: state naming a removed pack" \
    "current theme 'fx-gone' is no longer a pack" theme_require_current || rc=1
  rm -f "$STATE_DIR/current"
  assert_dies "current: no state at all" \
    "no current theme" theme_require_current || rc=1

  return "$rc"
}

# Which pack a toggle lands on, without applying one. theme_toggle_target is the
# rule on its own, so the grid fixtures are enough and no pack has to render.
#
# The grades are ordered, and the order is the point: a sibling beats a remembered
# pack, because toggling rose-pine should give rose-pine-dawn however many light
# themes you visited since. Only a one-sided family reaches the memory.
case_toggle() {
  local rc=0 status=0 out=""
  mkdir -p "$STATE_DIR"
  # Own the state this case reads, whatever the cases before it left behind.
  rm -f "$STATE_DIR/last-light" "$STATE_DIR/last-dark"

  assert_eq "toggle: the family sibling at the same variant" \
    "$(theme_toggle_target fx-ever-dark light)" "fx-ever-light" || rc=1
  assert_eq "toggle: the family's light rendering under another variant" \
    "$(theme_toggle_target fx-rp light)" "fx-rp-dawn" || rc=1
  assert_eq "toggle: priority picks between two candidates in the family" \
    "$(theme_toggle_target fx-pri-light dark)" "fx-pri-b" || rc=1

  # fx-solo-dark's family publishes nothing at light, which is the only way past
  # the sibling grade.
  printf 'fx-modus-l\n' >"$STATE_DIR/last-light"
  assert_eq "toggle: a one-sided family falls back to the side's last choice" \
    "$(theme_toggle_target fx-solo-dark light)" "fx-modus-l" || rc=1

  # The same memory, but a pack whose family does publish a counterpart. This is
  # the grade order itself: swap the two and this is the assertion that fails.
  assert_eq "toggle: a sibling wins over the remembered pack" \
    "$(theme_toggle_target fx-ever-dark light)" "fx-ever-light" || rc=1

  # A remembered id that is no longer a pack reads as nothing, so this is the same
  # dead end as an empty state file rather than an apply of a ghost.
  printf 'fx-gone\n' >"$STATE_DIR/last-light"
  assert_dies "toggle: a remembered pack that no longer exists is not applied" \
    "family 'solo' publishes no light pack" \
    theme_toggle_target fx-solo-dark light || rc=1

  rm -f "$STATE_DIR/last-light"
  assert_dies "toggle: nothing to toggle to names the family that has no pack" \
    "family 'solo' publishes no light pack and no light theme was applied before" \
    theme_toggle_target fx-solo-dark light || rc=1

  # A pack with no family field is its own family, so it is one-sided by
  # construction and the message names the id.
  assert_dies "toggle: a pack with no family reports itself as the family" \
    "family 'fx-orphan' publishes no light pack" \
    theme_toggle_target fx-orphan light || rc=1

  # And the apply must not run on a decision that died (see theme_die). The `||`
  # below is deliberately the caller shape that suppresses errexit for the whole
  # function. grep counts rather than matches, so a message that changes wording
  # still fails on the count rather than passing quietly.
  printf 'fx-solo-dark\n' >"$STATE_DIR/current"
  out="$(theme_toggle_appearance 2>&1)" || status=$?
  assert_eq "toggle: a decision that died never reaches the apply" \
    "status=$status applies=$(grep -c '^theme: applying' <<<"$out" || true)" \
    "status=1 applies=0" || rc=1

  rm -f "$STATE_DIR/current" "$STATE_DIR/last-light" "$STATE_DIR/last-dark"
  return "$rc"
}

# Where a step lands, without applying one. theme_step_target is what `cycle` and
# `variant` both walk; they differ only in the filter they hand it.
case_step() {
  local rc=0 status=0 out=""

  assert_eq "step: the next variant of the family at this appearance" \
    "$(theme_step_target fx-ever-dark variant 'none' dark ever)" \
    "fx-ever-dark-med" || rc=1
  assert_eq "step: the walk wraps rather than stopping at the end" \
    "$(theme_step_target fx-ever-dark-soft variant 'none' dark ever)" \
    "fx-ever-dark" || rc=1

  # cycle's list is every pack of the appearance, so the step crosses families in
  # family order. fx-ever-light is its family's only light pack, and modus is the
  # next family with one.
  assert_eq "step: cycle crosses into the next family" \
    "$(theme_step_target fx-ever-light appearance 'none' light)" \
    "fx-modus-l" || rc=1

  # A ring of one has nowhere to go, and the caller's own wording says so: this is
  # what `theme variant` prints for a family with a single rendering per side.
  assert_dies "step: a list of one reports the caller's message" \
    "fx-solo-dark has no other dark variant in its family" \
    theme_step_target fx-solo-dark "dark variant" \
    "fx-solo-dark has no other dark variant in its family" dark solo || rc=1

  # State naming a pack outside the list it is being stepped through. Reachable by
  # applying a light pack and asking for the next dark one.
  assert_dies "step: a current pack outside the list it walks" \
    "current pack 'fx-rp' is not in the dark variant list" \
    theme_step_target fx-rp "dark variant" 'none' dark ever || rc=1

  # As with toggle, a step that died must not reach the apply; the `||` is again
  # the errexit-suppressing caller shape.
  mkdir -p "$STATE_DIR"
  printf 'fx-solo-dark\n' >"$STATE_DIR/current"
  out="$(theme_step "dark variant" "no other dark variant" dark solo 2>&1)" || status=$?
  assert_eq "step: a step that died never reaches the apply" \
    "status=$status applies=$(grep -c '^theme: applying' <<<"$out" || true)" \
    "status=1 applies=0" || rc=1
  rm -f "$STATE_DIR/current"

  return "$rc"
}

# expect_pack PACK_ID DEST: what active/ should hold for PACK_ID. Templated files
# rendered, the rest copied, which is theme_apps_install's own split. Reads
# PACKS_DIR and TEMPLATES_DIR, so callers wanting the real tree go through
# expect_real_pack.
expect_pack() {
  local pack_id="$1" dest="$2" app file
  ( theme_materialize "$PACKS_DIR/$pack_id" "$dest" ) || return 1

  # Without this, a misdirected TEMPLATES_DIR yields a near-empty DEST and every
  # comparison against it passes on the one file that did get copied.
  for app in "${THEME_APPS[@]}"; do
    file="${THEME_APP_FILES[$app]}"
    [[ -s "$dest/$file" ]] || {
      bad "expect_pack: $pack_id produced no $file"
      return 1
    }
  done
}

# expect_real_pack PACK_ID DEST: expect_pack against the real packs and
# templates, whatever fixture tree the ambient ROOT points at.
expect_real_pack() {
  local saved_packs="$PACKS_DIR" saved_templates="$TEMPLATES_DIR" rc=0
  PACKS_DIR="$SRC/packs"
  TEMPLATES_DIR="$SRC/templates"
  expect_pack "$1" "$2" || rc=1
  PACKS_DIR="$saved_packs"
  TEMPLATES_DIR="$saved_templates"
  return "$rc"
}

# dirs_differ A B: names of the app files that do not match between two
# directories. Walks the app table rather than the directories, so a file missing
# from either side counts as a difference instead of going unnoticed.
dirs_differ() {
  local a="$1" b="$2" app file
  local -a differ=()
  for app in "${THEME_APPS[@]}"; do
    file="${THEME_APP_FILES[$app]}"
    cmp -s "$a/$file" "$b/$file" || differ+=("$file")
  done
  printf '%s' "${differ[*]-}"
}

# active_differs_from DEST: names of active files that do not match DEST.
active_differs_from() { dirs_differ "$1" "$ACTIVE_DIR"; }
# theme_apps_install renders the whole pack beside active/ and only then moves it
# in, so a file that fails partway leaves the previous pack in place. Injected
# with a template that cannot render, since rendering is now where an apply is
# most likely to fail. kitty.conf is the injection point because four apps sort
# ahead of kitty; without staging, those four are already overwritten by then.
#
# Real packs, not fixtures: active/ is rendered from colors.json, so a pack of
# invented files would never reach the renderer. TEMPLATES_DIR is redirected at a
# copy so one template can be broken without touching the tree.
case_staging() {
  local rc=0
  local saved_packs="$PACKS_DIR" saved_templates="$TEMPLATES_DIR"
  PACKS_DIR="$SRC/packs"
  TEMPLATES_DIR="$TMP/templates"
  mkdir -p "$TEMPLATES_DIR"
  cp "$SRC"/templates/*.tpl "$TEMPLATES_DIR/"

  expect_real_pack rose-pine "$TMP/want-a" || rc=1
  expect_real_pack kanagawa-wave "$TMP/want-b" || rc=1

  mkdir -p "$ACTIVE_DIR"
  theme_apps_install "$PACKS_DIR/rose-pine"

  printf 'background {{ui.no_such_role}}\n' >>"$TEMPLATES_DIR/kitty.conf.tpl"
  # Match on the filename: theme_render names the template, and that name is not
  # localised the way a cp or jq error would be.
  assert_dies "install: an unrenderable template fails the apply" "kitty.conf" \
    theme_apps_install "$PACKS_DIR/kanagawa-wave" || rc=1

  assert_eq "install: a failed render leaves active/ on the previous pack" \
    "$(active_differs_from "$TMP/want-a")" "" || rc=1

  cp "$SRC/templates/kitty.conf.tpl" "$TEMPLATES_DIR/kitty.conf.tpl"
  theme_apps_install "$PACKS_DIR/kanagawa-wave"
  assert_eq "install: the next apply recovers every file" \
    "$(active_differs_from "$TMP/want-b")" "" || rc=1
  assert_eq "install: staging does not outlive a good apply" \
    "$([[ -e "$STATE_DIR/.staging" ]] && printf present)" "" || rc=1

  # A pack file with no template is still copied, and still has to be readable.
  # Unreadable rather than absent: absent is caught by the up-front check, this
  # exercises the staging loop's own cp.
  mkdir -p "$TMP/pack-nvim"
  cp "$PACKS_DIR/rose-pine/colors.json" "$TMP/pack-nvim/"
  printf -- '-- unreadable\n' >"$TMP/pack-nvim/nvim.lua"
  chmod 000 "$TMP/pack-nvim/nvim.lua"
  assert_dies "install: an unreadable hand-maintained file fails the apply" \
    "nvim.lua" theme_apps_install "$TMP/pack-nvim" || rc=1
  chmod 644 "$TMP/pack-nvim/nvim.lua"

  PACKS_DIR="$saved_packs"
  TEMPLATES_DIR="$saved_templates"
  return "$rc"
}

# bin/theme's dispatch: the messages it answers a mistake with, and the two commands
# that produce something without applying anything.
#
# The launcher derives ROOT from its own location, so these run against the real
# packs and not the fixtures, and the pack named below has to be a real one.
case_cli() {
  local rc=0 dir
  mkdir -p "$TMP/cli"

  # No bare pack ids: every command name would otherwise be one typo away from
  # being applied. Naming a real pack is the one mistake worth answering precisely.
  assert_cli_dies "cli: a bare pack id is not a command, and says how to apply it" \
    "no such command 'rose-pine'. To apply that pack: theme apply rose-pine" \
    rose-pine || rc=1
  assert_cli_dies "cli: an unknown command points at help" \
    "unknown command 'rose-pinnn'. See: theme help" rose-pinnn || rc=1
  assert_cli_dies "cli: apply with no pack id" "usage: theme apply <id>" apply || rc=1
  assert_cli_dies "cli: preview with no pack id" "usage: theme preview <id>" \
    preview || rc=1
  assert_cli_dies "cli: list with an appearance that is neither" \
    "unknown appearance 'sideways': expected dark or light" list sideways || rc=1

  assert_cli "cli: help prints the usage" "theme toggle" help || rc=1
  # An empty config root, so this is the no-state branch rather than whatever the
  # smoke case left behind.
  rm -rf "$TMP/cli"; mkdir -p "$TMP/cli"
  assert_cli "cli: status with no state says so and offers a way out" \
    "no theme set" || rc=1
  # check takes a pack id, and then reports that pack alone.
  assert_cli "cli: check accepts one pack id" "ok rose-pine" check rose-pine || rc=1

  # preview renders a pack somewhere it can be read, and prints where. The only
  # command whose output is a path, so the path has to hold a rendered pack.
  dir="$TMP/preview-out"
  assert_cli "cli: preview prints the directory it rendered into" "$dir" \
    preview rose-pine "$dir" || rc=1
  expect_real_pack rose-pine "$TMP/want-preview" || rc=1
  assert_eq "cli: preview renders the pack it printed a path to" \
    "$(dirs_differ "$dir" "$TMP/want-preview")" "" || rc=1

  return "$rc"
}

# drift_line CONFIG_ROOT: doctor's one drift verdict. sed rather than grep -A:
# this runs under pipefail, and a grep that matches nothing would fail the case
# instead of the assertion it is feeding.
drift_line() {
  THEME_NO_RELOAD=1 XDG_CONFIG_HOME="$1" "$THEME_BIN" doctor \
    | sed -n '/active vs current/{n;p}'
}

# The only case that runs the real tool over the real packs, and the only one that
# needs THEME_NO_RELOAD: without it an apply would reconfigure the terminal the
# suite is running in. It runs bin/theme as a child with its own config root, so
# the fixture state sourced above stays untouched.
case_smoke() {
  local rc=0 file cfg="$TMP/smoke"
  local -a differ=()
  mkdir -p "$cfg"

  if THEME_NO_RELOAD=1 XDG_CONFIG_HOME="$cfg" "$THEME_BIN" \
      check >"$TMP/check.log" 2>&1; then
    ok "check: every pack renders"
  else
    bad "check reported a pack that does not render" "$(cat "$TMP/check.log")"
    rc=1
  fi

  if THEME_NO_RELOAD=1 XDG_CONFIG_HOME="$cfg" "$THEME_BIN" \
      apply rose-pine >"$TMP/apply.log" 2>&1; then
    ok "apply: rose-pine installs"
  else
    bad "apply failed" "$(cat "$TMP/apply.log")"
    rc=1
  fi

  # The child rendered active/ itself; this renders the same pack independently
  # and compares, so the assertion is that an apply and a plain render agree.
  expect_real_pack rose-pine "$TMP/want-smoke" || rc=1
  for file in "$TMP/want-smoke"/*; do
    cmp -s "$file" "$cfg/theme/active/${file##*/}" || differ+=("${file##*/}")
  done
  assert_eq "apply: every active file matches a fresh render" "${differ[*]-}" "" || rc=1

  # The apply's own record. `current` is what every later command reads, and
  # last-<appearance> is the only thing a toggle out of a one-sided family has to
  # fall back to. The two sides are recorded apart, so applying a dark pack leaves
  # the light side's memory as it was.
  assert_eq "apply: records the pack as current" \
    "$(cat "$cfg/theme/current" 2>/dev/null || true)" "rose-pine" || rc=1
  assert_eq "apply: records the pack as the dark side's last choice" \
    "$(cat "$cfg/theme/last-dark" 2>/dev/null || true)" "rose-pine" || rc=1
  assert_eq "apply: leaves the other side's memory untouched" \
    "$([[ -e "$cfg/theme/last-light" ]] && printf present)" "" || rc=1

  # A reload hook leaves nothing behind but its log line, so that is what we check.
  # kitty's is the one that logs whichever of its outcomes it hit; tmux, ghostty and
  # nvim log only when an instance is already up, so kitty installed is what makes
  # this fail when the guard goes. foot has no reload hook at all, deliberately.
  if ! theme_have kitty; then
    skip "THEME_NO_RELOAD: kitty absent, no hook would log either way"
  elif grep -qE '^theme: (kitty|tmux|ghostty|nvim):' "$TMP/apply.log"; then
    bad "THEME_NO_RELOAD did not stop a reload hook" "$(cat "$TMP/apply.log")"
    rc=1
  else
    ok "THEME_NO_RELOAD: no reload hook ran"
  fi

  # bat is the only app with an install hook, and its outcome is observable, so ask
  # for it rather than for the absence of the hook's warning. The copy is
  # unconditional: bat cannot read a tmTheme by path, so the file has to reach its
  # themes directory whether or not bat is installed to build a cache from it.
  # THEME_BAT_NAME is the stable registered name and so is part of the contract; the
  # directory is spelled out because the one sourced here belongs to the parent's
  # config root, not the child's.
  assert_eq "bat: install copies the tmTheme where bat looks for it" \
    "$(cmp -s "$cfg/theme/active/bat.tmTheme" \
       "$cfg/bat/themes/${THEME_BAT_NAME}.tmTheme" || printf differs)" "" || rc=1

  # Whether bat accepted it. bat exits 0 on a tmTheme it rejects, so its own theme
  # list is the only answer, and this is the assertion the shipped packs' bat
  # templates are checked by.
  if ! theme_have bat; then
    skip "bat: absent, cannot say whether it accepted the theme"
  elif theme_bat_cached; then
    ok "bat: the pack's tmTheme is registered in bat's cache"
  else
    bad "bat did not register a shipped pack's tmTheme" "$(cat "$TMP/apply.log")"
    rc=1
  fi

  # doctor's drift check, both verdicts. sed rather than grep -A: this runs under
  # pipefail, and a grep that matches nothing would fail the case instead of the
  # assertion.
  local drift
  drift="$(drift_line "$cfg")"
  case "$drift" in
    *OK*rose-pine*) ok "doctor: a fresh apply reads as clean" ;;
    *) bad "doctor called a fresh apply stale" "$drift"; rc=1 ;;
  esac

  printf '\n# tampered\n' >>"$cfg/theme/active/tmux.conf"
  drift="$(drift_line "$cfg")"
  case "$drift" in
    *NEED*tmux.conf*) ok "doctor: a tampered active file reads as stale" ;;
    *) bad "doctor missed a tampered active file" "$drift"; rc=1 ;;
  esac

  return "$rc"
}

# --- run ---------------------------------------------------------------------

printf 'theme-switcher\n\n'
run_case "render: placeholders and failures" case_render
run_case "foot: version-specific config layout" case_foot_render
run_case "lazygit: author colours" case_lazygit_render
run_case "index: what a pack set is refused for" case_index
run_case "grid: sibling, family, ring" case_grid
run_case "resolve" case_resolve
run_case "current and remembered state" case_remembered
run_case "toggle: which pack the grades pick" case_toggle
run_case "step: where cycle and variant land" case_step
run_case "cli: dispatch, help, preview" case_cli
run_case "install: staging and rollback" case_staging
run_case "smoke: real packs, no reload" case_smoke
printf '\n%d case(s), %d failed\n' "$cases" "$failed"

((failed == 0))
