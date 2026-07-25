-- Theme pack: modus-operandi-tritanopia
-- appearance: light
vim.o.background = 'light'
-- The plugin selects a variant through setup(), not a colorscheme name: there is
-- no `modus_operandi_tritanopia` colorscheme to call.
require("modus-themes").setup({ style = "modus_operandi", variants = { modus_operandi = "tritanopia" } })
vim.cmd.colorscheme("modus_operandi")
