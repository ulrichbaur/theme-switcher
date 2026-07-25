# shellcheck shell=bash
# Template rendering: colors.json + templates/<file>.tpl → a pack file.
#
# colors.json has two layers. `palette` holds the theme's own named colors,
# verbatim from upstream. Every other group (ui, syn, vcs, diff, diag, term,
# chrome) maps a role onto a palette key. Templates only ever name roles, so a
# palette tweak propagates and a role typo fails the apply rather than silently
# changing a colour.
#
# A role value is a palette key, unless it starts with '#' (a literal, for the
# rare colour with no palette equivalent) or is "none" (an explicit no-colour,
# passed through untouched).
#
# Placeholders:
#   {{ui.bg}} {{syn.keyword}} {{term.4}}   a resolved colour
#   {{bare.ui.bg}}                         the same, without the leading '#'
#   {{name}} {{appearance}}                pack identity
#   {{upstream.repo}} …                    provenance metadata
#
# Every placeholder is a substitution: the renderer resolves values and swaps
# them in, and never computes text of its own. Templates cannot loop, and are not
# meant to.

TEMPLATES_DIR="$ROOT/templates"

# theme_template_for FILE: echo the template that generates FILE. Fails when
# there is none, which is how a hand-maintained pack file (nvim.lua) is told
# apart from a generated one.
theme_template_for() {
  local tpl="$TEMPLATES_DIR/$1.tpl"
  [[ -f "$tpl" ]] || return 1
  printf '%s\n' "$tpl"
}

# theme_render TEMPLATE COLORS_JSON: expand TEMPLATE to stdout.
theme_render() {
  local tpl="$1" json="$2" out

  # One jq pass: resolve roles, then substitute.
  out="$(jq -nrj --rawfile tpl "$tpl" --slurpfile doc "$json" '
    # Resolve a role value, or a whole group of them, against the palette.
    def resolve($pal):
      if type == "string" then
        if startswith("#") or . == "none" then .
        else ($pal[.] // error("unknown palette key: \(.)"))
        end
      elif type == "object" then with_entries(.value |= resolve($pal))
      elif type == "array" then map(resolve($pal))
      else . end;

    $doc[0] as $doc
    | ($doc.palette // error("colors.json has no palette")) as $pal
    | ( $doc | {ui, syn, vcs, diff, diag, term, chrome}
             | with_entries(select(.value != null)) ) as $groups

    # Scalar placeholders: identity, upstream metadata, resolved roles.
    # {{dark}} is the one place a template needs the appearance as a flag
    # rather than a colour: delta has to be told which way round its own
    # defaults go. It is a string, not a boolean: `paths(scalars)` below drops
    # a `false` leaf, because its select() sees the value itself.
    | ( { name: $doc.name, appearance: $doc.appearance,
          dark: (if $doc.appearance == "dark" then "true" else "false" end),
          upstream: ($doc.upstream // {}), palette: $pal }
        + ($groups | resolve($pal)) ) as $resolved
    | [ $resolved | paths(scalars) as $p
        | {key: ($p | map(tostring) | join(".")), value: (getpath($p) | tostring)} ] as $scalars

    | ( $scalars
        # bare.* is the same colour minus the leading "#".
        + [ $scalars[] | select(.value | startswith("#"))
            | {key: "bare.\(.key)", value: .value[1:]} ]
      ) as $map

    # split/join rather than gsub: a "#" or "." in a value must never be read
    # as a regex. Placeholders end in "}}", so no key can match inside another.
    | reduce $map[] as $e ($tpl; split("{{\($e.key)}}") | join($e.value))
  ')" || theme_die "$(basename "$tpl"): rendering failed"

  # An unexpanded placeholder means a typo in the template or a role the pack
  # never defined. Fail here: kitty and foot silently ignore lines they cannot
  # parse, so the alternative is a theme that is quietly half-applied.
  if [[ "$out" == *'{{'* ]]; then
    local leftover
    leftover="$(grep -oE '\{\{[^}]*\}\}' <<<"$out" | sort -u | tr '\n' ' ')"
    theme_die "$(basename "$tpl"): unexpanded placeholders: $leftover"
  fi

  printf '%s\n' "$out"
}
