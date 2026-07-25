-- Theme pack: modus-vivendi-deuteranopia
-- appearance: dark
vim.o.background = 'dark'
-- The plugin selects a variant through setup(), not a colorscheme name: there is
-- no `modus_vivendi_deuteranopia` colorscheme to call.
require("modus-themes").setup({ style = "modus_vivendi", variants = { modus_vivendi = "deuteranopia" } })
vim.cmd.colorscheme("modus_vivendi")
