# shellcheck shell=bash
# Lazygit merges its regular config with the generated theme override via
# LG_CONFIG_FILE. This keeps behavior/keybindings in the user-owned config.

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
