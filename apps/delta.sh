# shellcheck shell=bash
# delta is configured via gitconfig include of active/delta.gitconfig

theme_delta_doctor() {
  # Ask git for the effective value: whether the include wins depends on file
  # order across every level of git config, not on one file's text.
  local origin
  origin="$(git config --show-origin --get delta.features 2>/dev/null \
    | cut -f1 || true)"

  if [[ "$origin" == *"theme/active/delta.gitconfig"* ]]; then
    theme_doctor_line delta OK "delta.* resolves to active/delta.gitconfig"
  elif [[ -n "$origin" ]]; then
    theme_doctor_line delta NEED \
      "delta.* comes from ${origin#file:}; move [include] after [delta]"
  else
    theme_doctor_line delta NEED \
      "[include] path = $ACTIVE_DIR/delta.gitconfig in git config"
  fi
}
