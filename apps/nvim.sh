# shellcheck shell=bash
# Neovim is pull-based: we only publish active/nvim.lua.
# The user's Neovim config loads it at startup (see README.md, Wiring).

theme_nvim_reload() {
  # Only worth saying when an nvim is already open: one started later applies
  # the new pack on VimEnter by itself.
  [[ -n "$(theme_pids_of nvim)" ]] || return 0
  theme_log "nvim: run :luafile $ACTIVE_DIR/nvim.lua (or restart)"
}
