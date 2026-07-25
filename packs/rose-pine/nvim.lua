-- Theme pack: rose-pine
-- appearance: dark
vim.o.background = 'dark'
-- rose-pine-main, not rose-pine: the bare colorscheme leaves options.variant at
-- "auto" and resolves through vim.o.background and options.dark_variant, so it would
-- follow a dark_variant set elsewhere instead of this pack's palette.
vim.cmd.colorscheme("rose-pine-main")
