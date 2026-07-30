# Flexoki Dark

Appearance: **dark**
Upstream: [kepano/flexoki](https://github.com/kepano/flexoki) by Steph Ango (dark, MIT)

## Where the data comes from

Flexoki is a palette spec, not a theme: `kepano/flexoki` publishes a neutral ramp
(`black`, `paper`, `50`–`950`) and eight hues at thirteen steps each, and says
nothing about syntax. Two upstream repos together make a pack:

- **[kepano/flexoki](https://github.com/kepano/flexoki)** for the colour values, and
  `kitty/flexoki_dark.conf` for the terminal row.
- **[kepano/flexoki-neovim](https://github.com/kepano/flexoki-neovim)** for the role
  mapping. `lua/flexoki/palette.lua` picks the variant's working subset and gives
  it short semantic names (`bg`, `bg-2`, `ui`, `ui-2`, `ui-3`, `tx-3`, `tx-2`,
  `tx`, and `xx`/`xx-2` pairs per hue); `lua/flexoki/highlights/base.lua` assigns
  those names to highlight groups.

`palette` holds the **whole spec**, 15 neutrals and 8 hues at 13 steps each for
119 colours, not just the subset this variant uses, so most of it goes unclaimed by
any role. Flexoki is a scale rather than a set of chosen colours, and the roles
already reach past the port's named subset: all four `diff` washes name
`flexoki-*-900` steps, which the short-name table below does not cover. Carrying
the whole grid means the next role wanting a different step needs no trip
upstream. Keys follow the port's `flexoki-*` naming, which is
also what the role mappings below reference.

The port's short names map onto it like this, for this variant:

| Port | Palette | Used for |
|---|---|---|
| `bg` | `flexoki-black` | `ui.bg` |
| `bg-2` | `flexoki-950` | `ui.bg_dim`, `ui.bg_gutter` |
| `ui` | `flexoki-900` | `ui.bg_p1` |
| `ui-2` | `flexoki-850` | `ui.bg_visual` |
| `ui-3` | `flexoki-800` | `ui.bg_p2`, `ui.bg_search` |
| `tx-3` | `flexoki-700` | `syn.comment`, `ui.nontext` |
| `tx-2` | `flexoki-500` | `ui.fg_dim`, `syn.operator`, `syn.punct` |
| `tx` | `flexoki-200` | `ui.fg`, `chrome.cursor` |
| `xx` | the hue's `-400` | accents, on a dark background |
| `xx-2` | the hue's `-600` | the normal terminal row |

Where the two sources disagree, the spec wins: the port carries four entries its
own variants never use (`yellow-100`, `yellow-900`, `cyan-50`, `cyan-950`), whose
values differ from the spec's figures for those steps. `palette` has the spec's.

## Non-obvious mappings

**Keywords and types are green.** `Keyword` (with `Conditional`, `Repeat`, `Label`
and `Exception` linked to it) and `Type` are both `gr`, while `Function`,
`StorageClass` and `Structure` are `or`. That is upstream's own arrangement and it
is unlike every other pack here.

**`syn.statement` is `flexoki-green-400`, which upstream leaves uncoloured.**
`base.lua` sets `Statement` to `NONE`, but every group that conventionally links
to it (`Conditional`, `Repeat`, `Exception`) is `Keyword`'s green, so the role
follows those rather than staying empty.

**The base `diff` washes are the hues' `-900` steps, not the port's diff
colours.** `base.lua` renders `DiffAdd` and friends as *full-strength* accent
backgrounds (`bg = gr`, dark text on saturated green), a choice that works for
neovim's diff mode but breaks delta, whose plus style puts `vcs.added` text on
`diff.add`: green on green. The pack keeps upstream's hue choices (green for
added, red for deleted, purple for changed, blue for `DiffText`) at the `-900`
step, deep enough to sit behind syntax-highlighted text. Delta's intra-line green
and red emphasis moves one step lighter to `-850` and uses a single VCS-coloured
foreground without bold.

**`syn.regex` is magenta.** Upstream defines no regex group; `@string.escape` and
`@string.special` link to `SpecialChar`, which is `ma`. The bat template uses this
role for escapes and interpolation as well as whole regex literals, so the escape
colour is the better fit than plain string cyan.

**`bg_m1`–`bg_m3` collapse onto `flexoki-black`.** It is the darkest colour in the
spec; the scale has nowhere further to go.

**`term` is the upstream kitty port, normal at `-600` and bright at `-400`.**
Colour 0 is `black` and 7 is `flexoki-500`, so the black and white ends both come
from the neutral ramp. `term.16` and `term.17` are `orange-600` and `orange-400`;
orange is the hue ANSI has no slot for, as in the kanagawa and everforest packs.
Purple has no slot either, but it earns its keep as `syn.number`.

**`chrome` is not upstream.** `chrome.accent` is `blue-400`, matching what the
hand-maintained tmux, lazygit and delta files used; `chrome.search` is
`yellow-400`, which is also upstream's `Search` background.
