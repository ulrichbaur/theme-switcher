# Everforest Light Hard

Appearance: **light**
Upstream: [sainnhe/everforest](https://github.com/sainnhe/everforest) (light, hard contrast, MIT)

## Where the data comes from

The same upstream sources as `everforest-dark-hard`, read for the other value of
`&background`: `everforest#get_palette()` in `autoload/everforest.vim` and
`palette.md` for the colours, `colors/everforest.vim` lines 332–384 for `syn`,
`palette.md`'s Highlights table for the `ui` ladder, and sainnhe's own
[Alacritty config](https://gist.github.com/sainnhe/6432f83181c4520ea87b5211fed27950)
for `ui.bg` and the terminal row. That pack's README explains why the third of
those outranks the plugin's `g:terminal_color_*`.

`palette` mirrors the dark pack: **both appearances at hard contrast**, 27 entries
each, with the light slice under upstream's own names and the complete dark slice
under a `dark_` prefix. Medium and soft contrast are not carried here but are packs
of their own, for the reasons that pack's README gives.

The upstream mapping is not parameterized by appearance. Upstream assigns
`Keyword` to `red` and `Type` to `yellow` whichever variant is loaded, and
`palette.md` gives one usage table for both, so `ui`, `syn`, `vcs` and `diag` keep
the same keys as `everforest-dark-hard`, apart from the recessive rungs noted
below. Delta's evaluated emphasis washes are appearance-specific, as described
below; everything else that differs between the two packs is a palette value.

## Non-obvious mappings

**`ui.bg` is `bg0`, and that is what makes the background steps usable.** sainnhe's
Alacritty config uses `#fffbef`. Measured against it, `bg1`–`bg4` sit 5.6, 10.6,
14.6 and 18.5 percentage points of relative luminance away, so every step is
visible. Measured against `bg_dim` they sit 4.9, 0.0, 4.0 and 7.9 apart, with `bg2`
*identical* to `bg_dim`; a pack working on `bg_dim` has to reach past them to `bg5`
to find a step that reads as a mark. Working on `bg0` there is nothing to reach for,
so `ui.nontext` is `bg3` and `ui.whitespace` is `bg4`, exactly as in the dark pack
and exactly as `palette.md` assigns them.

**The recessive side of the scale collapses, the other way round from the dark
pack.** `bg_m3 → bg_p2` is ordered by contrast with the foreground, so a light
pack's recessive shades are *lighter* than `ui.bg` and its progressive ones darker.
`bg0` is already upstream's lightest light shade, so nothing is available above it
and `ui.bg_m1` through `ui.bg_m3` all resolve onto `bg0` itself. The dark pack has
one shade below `bg0` and collapses onto that; this one has none and collapses onto
the background. Only bat consumes a recessive rung, as `selectionBorder`.

**`ui.bg_dim` stays on `bg_dim` even though `bg_dim` is darker than `ui.bg` here.**
It is `palette.md`'s "Dimmed Background", a named role rather than a rung on the
contrast scale, and a light theme dims by darkening.

**The normal and bright terminal rows share the light accents.** Upstream sets
colours 8–15 as exact duplicates of 0–7. Its dark-palette accents proved too weak as
normal foregrounds on this pack's light background, while the light accents remain
readable both as text and as coloured cells, so slots 1–6 and 9–14 deliberately
repeat `red` through `aqua`.

The end slots retain the useful inversion from sainnhe's Alacritty config. Normal
black is `dark_bg3`, bright black is `fg`, normal white is `dark_fg`, and bright
white is `bg4`. Darkening either white enough to work as a strong foreground makes
it unreadable as a background behind the terminal's dark text, so the pack
prioritizes their background use.

Every terminal slot is a palette reference; no hand-adjusted literals are used.

**Delta's intra-line emphasis backgrounds are 20% accent blends over `ui.bg`.**
Upstream publishes one green and one red diff wash, already used for complete
changed lines, so stronger word-level washes are evaluated literals rather than
additional palette entries. The foreground uses the corresponding VCS accent
without bold while the rest of the line retains syntax highlighting.

**`term.16` and `term.17` are `dark_orange` and `orange`.** Orange is the accent
ANSI has no slot for. Same reasoning as the dark pack, same inversion as the rest of
the row: the muted variant is normal, this pack's own is bright.

**`chrome` is not upstream.** `chrome.accent` is `blue`, while
`chrome.accent_alt` is `aqua` so command and message states can differ from primary
status chrome. `chrome.search` is `yellow`.

## Neovim

`nvim.lua` is hand-maintained and not generated, but it needs nothing beyond the
colorscheme name and `g:everforest_background`. `ui.bg` is `bg0`, which is what
everforest already renders editor windows on, so neovim and every other app in the
pack agree on the background without a highlight override.
