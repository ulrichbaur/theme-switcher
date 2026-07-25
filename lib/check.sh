# shellcheck shell=bash
# Rendering a pack outside of an apply: validation and previews.
#
# Nothing is generated into packs/. `theme apply` renders active/ from the pack's
# colors.json, so there is no committed output that can go stale and no build
# step to forget. What remains are the two questions that answers:
#
#   theme check     does every pack still render?   (all of them, ~1s)
#   theme preview   what does a pack render to?     (a dir you can diff)
#
# `check` matters because a pack is only rendered when someone applies it. An
# unknown palette key in a pack you have not used in a month is otherwise found
# at the moment you try to switch to it.

# theme_pack_into PACK_ID DEST: theme_materialize by pack id, surviving a
# failure. The subshell is what makes that possible: theme_materialize dies, and
# in a subshell that death is a return code.
theme_pack_into() {
  ( theme_materialize "$PACKS_DIR/$1" "$2" )
}

# theme_check [PACK_ID]: render one pack, or every pack, to a throwaway dir and
# report whichever fails.
theme_check() {
  local target="${1:-}" tmp rc=0 id
  [[ -z "$target" ]] || target="$(theme_resolve_pack "$target")"

  tmp="$(mktemp -d)"
  while IFS= read -r id; do
    if theme_pack_into "$id" "$tmp/$id"; then
      theme_log "ok $id"
    else
      # theme_render has already said which template and which placeholder.
      theme_err "failed: $id"
      rc=1
    fi
  done < <(if [[ -n "$target" ]]; then printf '%s\n' "$target"; else theme_packs; fi)
  rm -rf "$tmp"

  return "$rc"
}

# theme_preview PACK_ID [DEST]: render a pack somewhere it can be read or
# diffed, and print the directory. Two previews and `diff -r` is how a pack is
# compared against its sibling.
theme_preview() {
  local pack_id dest
  [[ -n "${1:-}" ]] || theme_die "usage: theme preview <id> [dir]"
  pack_id="$(theme_resolve_pack "$1")"
  dest="${2:-$(mktemp -d)/$pack_id}"
  theme_pack_into "$pack_id" "$dest" || theme_die "$pack_id: render failed"
  printf '%s\n' "$dest"
}
