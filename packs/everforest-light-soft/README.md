# Everforest Light Soft

Appearance: **light**
Upstream: [sainnhe/everforest](https://github.com/sainnhe/everforest) (light, soft contrast, MIT)

## Where the data comes from

The same upstream sources as `everforest-light-hard`, read for the third value of
`a:background`: `everforest#get_palette()` in `autoload/everforest.vim` and
`palette.md` for the colours, `colors/everforest.vim` lines 332–384 for `syn`,
`palette.md`'s Highlights table for the `ui` ladder, and sainnhe's own
[Alacritty config](https://gist.github.com/sainnhe/6432f83181c4520ea87b5211fed27950)
for `ui.bg` and the terminal row.

Contrast is a background-only axis. `palette1` (13 keys) comes in
hard/medium/soft × dark/light, `palette2` (14 keys) only in dark/light, so this pack
shares `everforest-light-hard`'s foregrounds exactly and replaces its backgrounds
entirely. `palette` holds **both appearances at soft contrast**, 27 entries each,
with the light slice under upstream's own names and the complete dark slice under a
`dark_` prefix.

The upstream mapping is not parameterized by contrast or appearance. `ui`,
`syn`, `vcs`, `diag`, `term` and `chrome` use the same keys as
`everforest-light-hard`; only background values differ. Delta's 20% intra-line
emphasis blends are therefore evaluated against this variant's own `ui.bg`. See
that pack's README for why the terminal row is inverted, why `ui.bg_dim` keeps
`bg_dim`, and why `chrome` is not upstream.

## Non-obvious mappings

**Soft is the darkest of the three light renderings.** `ui.bg` is `bg0` (`#f3ead3`),
where medium's is `#fdf6e3` and hard's `#fffbef`. `ui.bg` follows `bg0` whatever it
is, so this pack is the low-contrast end of the light side by construction.

**The background steps are the narrowest of the three light packs and still
sufficient.** Measured against `bg0`, `bg1`–`bg4` sit 5.4, 9.1, 14.4 and 17.9
percentage points of relative luminance away, so `ui.nontext` takes `bg3` and
`ui.whitespace` takes `bg4` as `palette.md` assigns them, with no reaching past them
to `bg5`.

**The recessive side of the scale collapses onto the background.** `bg0` is upstream's
lightest shade at this contrast, so nothing sits above it on the recessive side and
`ui.bg_m1` through `ui.bg_m3` all resolve onto `bg0` itself. See
`everforest-light-hard` for why that is the mirror of the dark packs' collapse rather
than the same thing.

**The terminal end slots track the contrast, while the accents do not.** Slot 0 is
`dark_bg3` (`#4d5960`) and slot 7 is `dark_fg`; slots 8 and 15 are `fg` and `bg4`
(`#d8d3ba`). Slots 1–6 and 9–14 both use the stronger light accents, following the
hard pack's tested foreground strategy. Those accents come from `palette2`, which
does not move with contrast, so they are identical across the light packs.

## Neovim

`nvim.lua` needs nothing beyond the colorscheme name and `g:everforest_background`.
`ui.bg` is `bg0`, which is what everforest already renders editor windows on, so
neovim and every other app in the pack agree on the background without a highlight
override.
