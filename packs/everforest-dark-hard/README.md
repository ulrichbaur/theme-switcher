# Everforest Dark Hard

Appearance: **dark**
Upstream: [sainnhe/everforest](https://github.com/sainnhe/everforest) (dark, hard contrast, MIT)

## Where the data comes from

Upstream's palette is parameterized: backgrounds (`palette1`) come in
hard/medium/soft × dark/light, foregrounds (`palette2`) only in dark/light, all
from `everforest#get_palette()` in `autoload/everforest.vim`. `palette.md`
documents the same values independently and is what the packs are checked against.

`colors.json` holds **both appearances at hard contrast**: the dark slice under
upstream's own names and the complete light slice under a `light_` prefix, 27
entries each. The dark slice is what the roles map onto; the light slice is there
because the terminal row genuinely needs it (see below) and, having invented the
prefix for that, it costs nothing to carry all of it rather than the colours that
happen to be referenced.

Medium and soft contrast are **not** carried here. They are alternative renderings
of the same background roles rather than additional colours, so a hard pack drawing
on them would be mixing contrast levels, and they would need compound prefixes
(`soft_bg0`, `light_medium_bg0`) naming no pack. They are packs of their own instead:
`everforest-dark-medium` and `everforest-dark-soft` share this `palette2` and
replace `palette1` entirely, which is the whole of the difference between them and
this pack.

Three upstream sources settle the mapping, and they are not equally authoritative
everywhere:

- `colors/everforest.vim` lines 332–384 assign the legacy vim syntax groups
  (`Keyword`, `StorageClass`, `Type`, `Function`, `String`, `Constant`,
  `Identifier`, `Delimiter`). Those sit close to TextMate scopes, so the bat theme
  is close to a direct transcription. This is what `syn` follows.
- `palette.md`'s Highlights table names a usage for each background shade. That is
  what the `ui` ladder follows.
- sainnhe's own [Alacritty config](https://gist.github.com/sainnhe/6432f83181c4520ea87b5211fed27950),
  linked from the project wiki, is a terminal config by the theme's author, so it
  outranks the plugin's `g:terminal_color_*` for anything terminal-shaped. That is
  what `ui.bg` and the normal terminal row follow.

## Non-obvious mappings

**`ui.bg` is `bg0`.** sainnhe's Alacritty config uses `#272e33` as the background,
`colors/everforest.vim` sets `Normal` to `bg0`, and `palette.md` calls it "Default
Background". `bg_dim` is `palette.md`'s "Dimmed Background", a role rather than the
working surface, so it stays on `ui.bg_dim` alone.

**The `ui` ladder is `palette.md`'s usage table, read straight down.** `bg0` is
"Default Background, Line Numbers Background, Signs Background", so it takes both
`ui.bg` and `ui.bg_gutter` — upstream draws the gutter on the background colour
rather than distinguishing it. `bg1` is "Cursor Line Background" and takes
`ui.bg_p1`; `bg2` is "Popup Menu Background, Floating Window Background" and takes
`ui.bg_p2`; `bg3` is "List Chars, Special Keys" and takes `ui.nontext`; `bg4` is
"Window Splits Separators, Whitespaces, Breaks" and takes `ui.whitespace`. This
makes the ladder identical to `everforest-light-hard`'s, apart from the recessive
rungs below.

**The recessive side of the scale collapses.** `bg_dim` (`#1e2326`) is the only
shade below `bg0`, so `ui.bg_m1` through `ui.bg_m3` all resolve onto it. The scale
asks for three steps away from the foreground and upstream publishes one.

**`bg5` is unclaimed.** `palette.md` marks it "_Not currently used_" and this pack
does not invent a use for it.

**`syn.keyword` is `red`, `syn.storage` is `orange`.** Upstream draws a real line
here: `Keyword`, `Conditional`, `Repeat`, `Exception` and `Statement` are all
`red`, while `StorageClass`, `Structure` and `Label` are `orange`.

**The normal terminal row is sainnhe's exactly; the bright row is rebuilt.** Slots
0–7 are `bg3`, the six accents, and `fg`, matching his Alacritty config value for
value. Slots 8–15 cannot follow it: upstream sets them as exact duplicates of 0–7,
in the gist and in `g:terminal_color_8`–`15` alike, which leaves the bright row
carrying no information. This pack fills them from the light slice instead, pairing
each accent with its light-variant counterpart and applying his *light* rule to the
ends, so bright black is `light_fg` and bright white is `light_bg4`. That is why a
dark pack carries `light_*` entries at all; they are upstream colours, just from the
other appearance.

The accent pairs are more saturated rather than higher in luminance — `light_red`
(`#f85552`) sits below `red` (`#e67e80`) on a luminance scale. Only black and white
are a genuine ramp.

**`term.16` and `term.17` are `orange` and `light_orange`.** Upstream defines no
extended colours. Orange is the one accent the sixteen-colour ANSI set has no slot
for, so it fills both.

**`syn.punct` is `fg`, not a grey.** Upstream sets `Delimiter` to `fg`. Its
treesitter mapping uses `grey1` instead, but `grey1` is already `syn.comment`,
and punctuation matching comments reads badly.

**`ui.fg_dim` is `grey2`.** Upstream has no dedicated dim foreground; `grey2` is
its lightest grey, used for cursor line numbers and inactive tab labels.

**Delta's intra-line emphasis backgrounds are 30% accent blends over `ui.bg`.**
Upstream publishes one green and one red diff wash, already used for complete
changed lines, so stronger word-level washes are evaluated literals rather than
additional palette entries. The foreground uses the corresponding VCS accent
without bold while the rest of the line retains syntax highlighting.

**`chrome` is not upstream.** Terminals need a cursor colour and lazygit needs to
pick an author colour; everforest has no opinion on either. `chrome.accent` and
`chrome.accent_alt` are both `blue`, since this pack uses a single accent throughout.

## Neovim

`nvim.lua` is hand-maintained and not generated, but it needs nothing beyond the
colorscheme name and `g:everforest_background`. `ui.bg` is `bg0`, which is what
everforest already renders editor windows on, so neovim and every other app in the
pack agree on the background without a highlight override.
