# shellcheck shell=bash
# Lazygit merges its regular config with the generated theme override via
# LG_CONFIG_FILE. This keeps behavior/keybindings in the user-owned config.

# theme_lazygit_render TEMPLATE COLORS_JSON: the template, plus an author colour
# for the global git user.name, so the user's own commits take chrome.accent.
# Without a user.name, every author takes chrome.author.
theme_lazygit_render() {
  local tpl="$1" json="$2" out user accent line
  local wildcard="      '*':" quote="'"

  out="$(theme_render "$tpl" "$json")" || return 1
  user=""
  theme_have git && user="$(git config --global user.name 2>/dev/null || true)"
  if [[ -z "$user" ]]; then
    printf '%s\n' "$out"
    return 0
  fi

  accent="$(theme_render <(printf '%s' '{{chrome.accent}}') "$json")" || return 1
  # YAML single quotes escape a quote by doubling it.
  user="${user//$quote/$quote$quote}"
  line="      '$user': '$accent'"$'\n'"$wildcard"
  printf '%s\n' "${out/"$wildcard"/"$line"}"
}

theme_lazygit_doctor() {
  # The live environment is the only thing that matters here: lazygit reads
  # LG_CONFIG_FILE from the shell it inherits, so a shell started before the
  # export was added stays broken however the rc files read.
  local active="$ACTIVE_DIR/lazygit.yml"

  if [[ ",${LG_CONFIG_FILE:-}," == *",$active,"* ]]; then
    theme_doctor_line lazygit OK "LG_CONFIG_FILE includes active/lazygit.yml"
  elif [[ -n "${LG_CONFIG_FILE:-}" ]]; then
    theme_doctor_line lazygit NEED "LG_CONFIG_FILE set but without $active"
  else
    theme_doctor_line lazygit NEED "LG_CONFIG_FILE unset in this shell (restart it)"
  fi
}

# The schema for the installed lazygit: a path, or "-" when the check cannot
# run. Resolved once per run, since `theme check` validates every pack.
THEME_LAZYGIT_SCHEMA=""

# theme_lazygit_schema: print the path of the installed lazygit's JSON schema,
# fetched once per version into the cache. It rejects unknown keys, so an
# option that lazygit moved fails instead of being migrated at startup.
theme_lazygit_schema() {
  local version cache file
  theme_have lazygit || { theme_log "lazygit: not installed, schema check skipped"; return 1; }
  version="$(lazygit --version 2>/dev/null | sed -n 's/.*, version=\([0-9.]*\),.*/\1/p')"
  [[ -n "$version" ]] || { theme_log "lazygit: unknown version, schema check skipped"; return 1; }
  cache="${XDG_CACHE_HOME:-$HOME/.cache}/theme-switcher"
  file="$cache/lazygit-$version.schema.json"
  if [[ ! -s "$file" ]]; then
    mkdir -p "$cache"
    if ! curl -fsSL -o "$file.part" \
      "https://raw.githubusercontent.com/jesseduffield/lazygit/v$version/schema/config.json"; then
      rm -f "$file.part"
      theme_log "lazygit: cannot fetch the schema for $version, schema check skipped"
      return 1
    fi
    mv "$file.part" "$file"
  fi
  printf '%s\n' "$file"
}

# theme_lazygit_validate FILE: check a rendered lazygit.yml against the schema.
theme_lazygit_validate() {
  local file="$1" out
  if [[ -z "$THEME_LAZYGIT_SCHEMA" ]]; then
    # A version query, not just a lookup: a shim that cannot run counts as
    # missing, rather than as a failed check.
    if ! check-jsonschema --version >/dev/null 2>&1; then
      theme_log "lazygit: check-jsonschema not available, schema check skipped"
      THEME_LAZYGIT_SCHEMA="-"
    else
      THEME_LAZYGIT_SCHEMA="$(theme_lazygit_schema)" || THEME_LAZYGIT_SCHEMA="-"
    fi
  fi
  [[ "$THEME_LAZYGIT_SCHEMA" != "-" ]] || return 0
  out="$(check-jsonschema --schemafile "$THEME_LAZYGIT_SCHEMA" "$file" 2>&1)" && return 0
  theme_err "lazygit: $file does not match the schema of the installed lazygit:"
  printf '%s\n' "$out" | sed 's/^/  /' >&2
  return 1
}
