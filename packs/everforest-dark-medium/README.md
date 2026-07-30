# Everforest Dark Medium

Appearance: **dark**
Upstream: [sainnhe/everforest](https://github.com/sainnhe/everforest) (dark, medium contrast, MIT)

## Where the data comes from

The same upstream sources as `everforest-dark-hard`, read for the other value of
`a:background`: `everforest#get_palette()` in `autoload/everforest.vim` and
`palette.md` for the colours, `colors/everforest.vim` lines 332–384 for `syn`,
`palette.md`'s Highlights table for the `ui` ladder, and sainnhe's own
[Alacritty config](https://gist.github.com/sainnhe/6432f83181c4520ea87b5211fed27950)
for `ui.bg` and the terminal row.

`palette.md` documents its Highlights table at medium contrast, so this pack is the
one whose values appear there directly.

Contrast is a background-only axis. `palette1` (13 keys) comes in
hard/medium/soft × dark/light, `palette2` (14 keys) only in dark/light, so this pack
shares `everforest-dark-hard`'s foregrounds exactly and replaces its backgrounds
entirely. `palette` holds **both appearances at medium contrast**, 27 entries each,
with the dark slice under upstream's own names and the complete light slice under a
`light_` prefix. See that pack's README for why the light slice is carried at all
(the bright terminal row needs it), why `syn.keyword` is `red` while `syn.storage` is
`orange`, why `syn.punct` is `fg`, and why `chrome` is not upstream.

The upstream mapping is not parameterized by contrast. `ui`, `syn`, `vcs`,
`diag`, `term` and `chrome` use the same keys as `everforest-dark-hard`; only
background values differ. Delta's 30% intra-line emphasis blends are therefore
evaluated against this variant's own `ui.bg` rather than copied as literals.

## Non-obvious mappings

**`ui.bg` is `bg0` (`#2d353b`), matching sainnhe's Alacritty config for this
contrast.** The `ui` ladder then follows `palette.md`'s usage table as in the hard
pack: `bg0` also takes `ui.bg_gutter`, `bg1` takes `ui.bg_p1`, `bg2` takes
`ui.bg_p2`, `bg3` takes `ui.nontext`, `bg4` takes `ui.whitespace`, and `bg5` is
unclaimed.

**The recessive side of the scale collapses.** `bg_dim` (`#232a2e`) is the only shade
below `bg0`, so `ui.bg_m1` through `ui.bg_m3` all resolve onto it. This holds at
every dark contrast level, not just hard.

**The normal terminal row tracks the contrast, the accents do not.** Slot 0 is `bg3`
(`#475258`), which is medium's own, and slot 7 is `fg`; both match his config for
this variant. The six accents and the bright row's accents come from `palette2`,
which does not move with contrast, so they are identical to the hard pack's. Only
slots 0, 7, 8 and 15 differ between the three dark packs.

## Neovim

`nvim.lua` needs nothing beyond the colorscheme name and `g:everforest_background`.
`ui.bg` is `bg0`, which is what everforest already renders editor windows on, so
neovim and every other app in the pack agree on the background without a highlight
override.
