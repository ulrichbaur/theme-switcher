-- Theme pack: modus-operandi-deuteranopia
-- appearance: light
vim.o.background = 'light'
-- The plugin selects a variant through setup(), not a colorscheme name: there is
-- no `modus_operandi_deuteranopia` colorscheme to call.
require("modus-themes").setup({ style = "modus_operandi", variants = { modus_operandi = "deuteranopia" } })
vim.cmd.colorscheme("modus_operandi")
