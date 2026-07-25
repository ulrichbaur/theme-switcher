# shellcheck shell=bash
# Neovim is pull-based: we only publish active/nvim.lua.
# The managed Neovim plugin loads it and provides :UserTheme.

theme_nvim_reload() {
  # Only worth saying when an nvim is already open: one started later applies
  # the new pack on VimEnter by itself.
  [[ -n "$(theme_pids_of nvim)" ]] || return 0
  theme_log "nvim: run :UserTheme (or restart) → $ACTIVE_DIR/nvim.lua"
}
