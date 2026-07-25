# Modus Vivendi Deuteranopia

Appearance: **dark**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Vivendi Deuteranopia, GPL-3.0-or-later)

## Where the data comes from

Modus Vivendi with its deuteranopia override set applied: the variant for red-green
colour vision deficiency. Colours and mapping both come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0); see `modus-operandi-tinted/README.md` for the full account of which
upstream file supplies which group, and
`modus-operandi-deuteranopia/README.md` for why `syn.keyword` is blue while
`syn.storage` stays magenta, why `syn.preproc` takes the colour `keyword` vacated,
why `syn.special3` keeps an unprefixed `yellow_faint`, and why `diag.ok` is `blue`.

`palette` is all 193 entries of `M.modus_vivendi`, identical to `modus-vivendi`'s and
`modus-vivendi-tinted`'s. The override set touches no background, so `ui.bg` is
`bg_main` (`#000000`) and the `ui` group is byte-identical to `modus-vivendi`'s: this
variant changes signalling, not surfaces.

**The role mapping is byte-identical to `modus-operandi-deuteranopia`'s.** Every
group names the same keys and only the table behind them changes, exactly as the plain
pair does; an appearance is a palette swap in modus and nothing else.

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_vivendi_deuteranopia.toml`, and both extended slots equal
`extras/kitty/modus_vivendi_deuteranopia.conf`, which also confirms cursor, selection
and url.

## Non-obvious mappings

**Comments are tan** (`deuteranopia_yellow_cooler`, `#d8af7a`), against `#77492f` in
the light pack. Same key, same intent, opposite end of the range, as with the tinted
pair's reds.

**`syn.keyword` is a bright blue** (`blue_cooler`, `#00bcff`) where the light pack's
is near-navy. `deuteranopia_yellow` (`#cabf00`) and `deuteranopia_yellow_warmer`
(`#ffa00f`) likewise read as signal colours on black rather than as the darkened
browns of Operandi.

**`vcs` and `diff` avoid the red-green pair.** Additions are blue (`#c4d5ff` on
`#003066`), removals yellow (`#d4d48f` on `#3d3d00`) and changes lavender (`#e3cfff`
on `#2f123f`).

**`chrome.cursor` is `fg_main`.** Upstream's deuteranopia vivendi sets
`colors.cursor` to `yellow_intense`, but `extras/kitty.lua` uses `fg_main` for the
terminal cursor and that is the mapping this pack's terminals follow, as in every other
modus pack.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_vivendi_deuteranopia` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.
