-- Theme pack: modus-vivendi-tritanopia
-- appearance: dark
vim.o.background = 'dark'
-- The plugin selects a variant through setup(), not a colorscheme name: there is
-- no `modus_vivendi_tritanopia` colorscheme to call.
require("modus-themes").setup({ style = "modus_vivendi", variants = { modus_vivendi = "tritanopia" } })
vim.cmd.colorscheme("modus_vivendi")
