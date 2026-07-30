# Flexoki Light

Appearance: **light**
Upstream: [kepano/flexoki](https://github.com/kepano/flexoki) by Steph Ango (light, MIT)

## Where the data comes from

The same two repos as `flexoki-dark`: `kepano/flexoki` for the values and
`kitty/flexoki_light.conf` for the terminal row, `kepano/flexoki-neovim`'s
`lua/flexoki/highlights/base.lua` for the role mapping. `palette` is the identical
119-colour grid; flexoki publishes one scale and both variants pick from it, so
the two packs differ only in which step each role takes.

The port's light variant reads the scale like this, against the dark variant for
comparison:

| Port | `flexoki-light` | `flexoki-dark` |
|---|---|---|
| `bg` | `flexoki-paper` | `flexoki-black` |
| `bg-2` | `flexoki-50` | `flexoki-950` |
| `ui` | `flexoki-100` | `flexoki-900` |
| `ui-2` | `flexoki-150` | `flexoki-850` |
| `ui-3` | `flexoki-200` | `flexoki-800` |
| `tx-3` | `flexoki-300` | `flexoki-700` |
| `tx-2` | `flexoki-600` | `flexoki-500` |
| `tx` | `flexoki-black` | `flexoki-200` |
| `xx` | the hue's `-600` | the hue's `-400` |
| `xx-2` | the hue's `-400` | the hue's `-600` |

The neutral ramp is walked from the opposite end, and the accent pairs swap: the
darker `-600` tone is the working accent on paper, the lighter `-400` its
counterpart. Every `ui`, `syn`, `vcs`, `diag` and `chrome` role therefore keeps the
*same* port name as in the dark pack. The inversion lives entirely in this table.
See that pack's README for why keywords are green, why `syn.statement` is filled in
where upstream leaves it empty, and why `syn.regex` is magenta.

## Non-obvious mappings

**The base `diff` washes are the hues' `-100` steps.** `flexoki-dark` uses
`-900`, the second step from the dark end; this pack uses `-100`, the second from
the light end, which is the same distance from its own background. Delta's
intra-line emphasis uses the slightly darker green and red `-150` washes with a
single VCS-coloured foreground; the rest of each changed line retains syntax
highlighting on the base wash. Upstream's own diff colours are full-strength
accents behind dark text, which delta cannot use: it would put `vcs.added` text
on `diff.add`. Hues follow upstream regardless: green for added, red for
deleted, purple for changed, blue for `DiffText`.

**`bg_m1`–`bg_m3` collapse onto `flexoki-paper`.** Nothing in the spec is lighter,
just as nothing is darker than `flexoki-black` in the dark pack.

**`term` inverts too: normal at `-400`, bright at `-600`.** Upstream's light kitty
port makes the *bright* row the darker one, which is what reads as emphasis on
paper. Colour 7 is `paper` itself and 15 is `flexoki-50`, so the white end sits at
the background rather than above it. That is upstream's choice, kept as-is. `term.16` and
`term.17` are `orange-400` and `orange-600`, orange being the hue ANSI has no slot
for, in the same normal/bright order as the rest of the row.

**`chrome.accent` is `blue-600`.** What the hand-maintained tmux, lazygit and delta
files used. `chrome.search` is `yellow-600`, also upstream's `Search` background.
