# shellcheck shell=bash
# Pack discovery and resolution.
#
# A pack's identity lives in its colors.json, beside the colours it names: name,
# appearance, family, variant, priority. One file per pack, so the two can never
# disagree.
#
# A pack is addressed by three independent levers: family (everforest, modus),
# variant (hard, tinted, wave: upstream's alternative renderings) and
# appearance (light/dark). Together they identify a pack uniquely; each one
# alone is what toggle and the variant walk hold fixed or move.
#
# priority is not a lever but a sort key: it fixes the order of packs *within one
# family*, which is what settles a choice between two packs of the same family and
# appearance. Family is always the primary key, so two priorities from different
# families are never compared.
#
# Every pack states an integer priority and no two packs of a family may share one.
# There is no default: a pack ordered by a value nobody chose is the arbitrary pick
# this field exists to remove, so a missing priority is refused like a malformed
# one.
#
# Every question about the pack set is theme_packs with a different filter.

declare -a THEME_PACK_IDS=()
declare -A THEME_PACK_APPEARANCE=()
declare -A THEME_PACK_NAME=()
declare -A THEME_PACK_FAMILY=()
declare -A THEME_PACK_VARIANT=()
declare -A THEME_PACK_PRIORITY=()

# Read every pack's colors.json in a single jq pass. Listing, toggle, cycle and
# every appearance lookup want the whole table, and one jq beats one per pack.
# Memoised per process. A call inside a substitution fills a subshell's arrays
# only (see theme_die), so a function that reads the arrays calls this itself.
theme_load_pack_index() {
  local mf id appearance family variant priority name
  local -a sources=()
  # family/priority pairs already seen, so a collision names both packs.
  local -A claimed=()
  ((${#THEME_PACK_IDS[@]})) && return 0

  for mf in "$PACKS_DIR"/*/colors.json; do
    [[ -f "$mf" ]] && sources+=("$mf")
  done
  ((${#sources[@]})) || return 0

  # An absent field is emitted as "-", never as "": bash treats tab as IFS
  # whitespace, so two adjacent tabs collapse into one and every later field
  # reads one position early.
  # name is read last: it is the only field that may contain spaces.
  while IFS=$'\t' read -r mf appearance family variant priority name; do
    id="${mf%/colors.json}"
    id="${id##*/}"
    # Refuse rather than default, as with appearance. An absent priority and a
    # non-numeric one fail the same way: either would leave the pack's place in its
    # family to sort order rather than to the pack.
    [[ "$priority" != "-" ]] ||
      theme_die "$id: colors.json must set an integer priority"
    [[ "$priority" =~ ^-?[0-9]+$ ]] ||
      theme_die "$id: colors.json priority must be an integer, got '$priority'"
    # Appended in glob order, so THEME_PACK_IDS is id-sorted and every listing
    # built from it is deterministic without a sort.
    THEME_PACK_IDS+=("$id")
    THEME_PACK_APPEARANCE["$id"]="$appearance"
    THEME_PACK_NAME["$id"]="$name"
    # A pack with no family becomes its own family, and so has no sibling.
    [[ "$family" == "-" ]] && family="$id"
    THEME_PACK_FAMILY["$id"]="$family"
    # An empty variant is the normal case: most families publish exactly one
    # rendering per appearance and have nothing to name.
    [[ "$variant" == "-" ]] && variant=""
    THEME_PACK_VARIANT["$id"]="$variant"
    # Two packs of one family at the same priority have no defined order, which is
    # the whole point of the field. Refuse the set rather than fall back to id
    # order, which is the arbitrary pick priority exists to replace.
    [[ -z "${claimed["$family/$priority"]:-}" ]] ||
      theme_die "$id: colors.json priority $priority is already taken in family '$family' by ${claimed["$family/$priority"]}"
    claimed["$family/$priority"]="$id"
    THEME_PACK_PRIORITY["$id"]="$priority"
  done < <(jq -r '
    def dash: if . == null or . == "" then "-" else . end;
    [input_filename, (.appearance // "?"), (.family | dash),
     (.variant | dash), (.priority | dash), (.name // "?")] | @tsv' "${sources[@]}")
}

# theme_packs [APPEARANCE] [FAMILY]: pack ids matching every filter given,
# ordered by family, then priority. An empty or missing argument matches anything,
# so `theme_packs` is the whole set.
#
# Family leads so that priority only ever orders within a family. Cross-family
# order is family name, which is also what id order gave while every pack id was
# its family name plus a suffix. The two keys are a total order because priority is
# unique within a family, so no tie-break follows.
theme_packs() {
  local appearance="${1:-}" family="${2:-}" id
  theme_load_pack_index
  for id in "${THEME_PACK_IDS[@]}"; do
    [[ -z "$appearance" || "${THEME_PACK_APPEARANCE[$id]}" == "$appearance" ]] || continue
    [[ -z "$family" || "${THEME_PACK_FAMILY[$id]}" == "$family" ]] || continue
    printf '%s\t%s\t%s\n' "${THEME_PACK_FAMILY[$id]}" \
      "${THEME_PACK_PRIORITY[$id]}" "$id"
  done | sort -t$'\t' -k1,1 -k2,2n | cut -f3
}

# theme_next_in CURRENT ID…: the id after CURRENT, wrapping at the end. Always
# the next one, so three variants advance hard → medium → soft → hard instead of
# flipping between two. Returns 1 when CURRENT is not in the list, leaving the
# message to the caller that knows the list.
theme_next_in() {
  local current="$1" i
  shift
  local -a ids=("$@")
  for i in "${!ids[@]}"; do
    if [[ "${ids[$i]}" == "$current" ]]; then
      printf '%s\n' "${ids[$(((i + 1) % ${#ids[@]}))]}"
      return 0
    fi
  done
  return 1
}

# theme_list_packs [APPEARANCE]: the pack table, optionally one appearance only.
#
# The order is theme_packs' order, family then priority, rather than a second sort
# defined here: what the listing shows and what toggle and the variant walk step
# through should not be able to disagree. A blank line separates families, and
# filtering drops a family entirely rather than leaving it empty.
#
# Loads the index itself: theme_packs runs in a process substitution below.
theme_list_packs() {
  local appearance="${1:-}" id family previous=""
  case "$appearance" in
    ""|dark|light) ;;
    *) theme_die "unknown appearance '$appearance': expected dark or light" ;;
  esac
  theme_load_pack_index
  while IFS= read -r id; do
    family="${THEME_PACK_FAMILY[$id]}"
    [[ -n "$previous" && "$family" != "$previous" ]] && printf '\n'
    previous="$family"
    printf '%-28s %-6s %-13s %s\n' "$id" "${THEME_PACK_APPEARANCE[$id]:-?}" \
      "${THEME_PACK_VARIANT[$id]:--}" "${THEME_PACK_NAME[$id]:-?}"
  done < <(theme_packs "$appearance")
}

# theme_family_members ID [APPEARANCE]: ids in ID's family, excluding ID
# itself, optionally restricted to one appearance. Ordered by preference: packs
# sharing ID's variant come first, the rest of the family after, each in priority
# order. Not every family fills the grid: rose-pine's light rendering is the dawn
# variant, not main at light, so the second group is what makes toggle work. When
# that group holds more than one pack, which happens as soon as a family publishes
# two renderings at one appearance, priority is what picks the counterpart instead of
# the alphabet.
theme_family_members() {
  local id="$1" appearance="${2:-}" family variant candidate
  local -a same=() other=()
  theme_load_pack_index
  family="${THEME_PACK_FAMILY[$id]:-}"
  [[ -n "$family" ]] || return 0
  variant="${THEME_PACK_VARIANT[$id]:-}"

  while IFS= read -r candidate; do
    [[ "$candidate" != "$id" ]] || continue
    if [[ "${THEME_PACK_VARIANT[$candidate]}" == "$variant" ]]; then
      same+=("$candidate")
    else
      other+=("$candidate")
    fi
  done < <(theme_packs "$appearance" "$family")

  ((${#same[@]})) && printf '%s\n' "${same[@]}"
  ((${#other[@]})) && printf '%s\n' "${other[@]}"
  return 0
}

# theme_sibling_of ID: the same theme at the other appearance. Prints nothing
# when the family does not publish one.
theme_sibling_of() {
  local id="$1" wanted first=""
  theme_load_pack_index
  case "${THEME_PACK_APPEARANCE[$id]:-}" in
    light) wanted=dark ;;
    dark)  wanted=light ;;
    *) return 0 ;;
  esac
  # read, not `| head -1`: under pipefail a closed pipe would fail the caller.
  { read -r first || true; } < <(theme_family_members "$id" "$wanted")
  [[ -n "$first" ]] && printf '%s\n' "$first"
  return 0
}

# Resolve query to a single pack id (exact match, else unique prefix).
theme_resolve_pack() {
  local query="$1"
  local id matches=()

  [[ -n "$query" ]] || theme_die "pack id required"

  while IFS= read -r id; do
    if [[ "$id" == "$query" ]]; then
      printf '%s\n' "$id"
      return 0
    fi
    if [[ "$id" == "$query"* ]]; then
      matches+=("$id")
    fi
  done < <(theme_packs)

  if ((${#matches[@]} == 1)); then
    printf '%s\n' "${matches[0]}"
    return 0
  fi
  if ((${#matches[@]} > 1)); then
    theme_die "ambiguous pack '$query': ${matches[*]}"
  fi
  theme_die "unknown pack '$query' (try: theme list)"
}
