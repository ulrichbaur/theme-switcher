# Modus Operandi

Appearance: **light**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Operandi, default variant, GPL-3.0-or-later)

## Where the data comes from

The unmodified Modus Operandi: pure white background, no tint. Colours and mapping
both come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0), which transcribes Protesilaos Stavrou's Emacs palette; see
`modus-operandi-tinted/README.md` for the full account of which upstream file
supplies which group. Modus targets WCAG AAA contrast, at least 7:1 against the
background.

`palette` is all 193 entries of `M.modus_operandi`, identical to the tinted pack's:
the tinted variant is an override *set* inside the same table, so both packs carry
the same colours and differ only in which keys the roles point at. This pack uses
the plain ones: `ui.bg` is `bg_main` (`#ffffff`), not `tinted_bg_main`.

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_operandi.toml`.

## Non-obvious mappings

**This is the variant whose syntax colours the port's bat theme was written for.**
`extras/bat.lua` hardcodes the default variant's palette names, so for this pack
alone there is no disagreement between upstream's bat generator and its semantic
layer. `syn.keyword` is `magenta_cooler`, `syn.string` is `blue_warmer`,
`syn.identifier` is `cyan`, `syn.fun` is `magenta`, `syn.type` is `cyan_cooler`,
`syn.preproc` is `red_cooler`, all as `colors.lua`'s defaults have them.

**Comments are grey here, not red.** `comment` is `fg_dim` (`#595959`). The dark
red of the tinted variants is a tinted-only override.

**`syn.keyword` and `syn.storage` are the same colour in this variant.** Both are
`magenta_cooler`, because the default variant does not reassign `keyword` the way
tinted does, so the line the tinted packs draw between the bare keyword and
declarations is absent here. That is upstream's arrangement, not a gap.

**`term.17` is `red_faint`, unprefixed.** The tinted packs use `tinted_red_faint`;
the extended-colour slot follows whichever the variant defines.

**`ui.bg_p1` is `bg_hl_line` (`#dae5ec`), a pale blue.** Modus's current-line
colour is tinted even in the untinted variant, so bat's current line and lazygit's
inactive selection pick up a blue cast against the white background.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_operandi_default` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.
