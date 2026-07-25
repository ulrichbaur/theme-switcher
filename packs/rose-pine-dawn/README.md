# Rosé Pine Dawn

Appearance: **light**
Upstream: [rose-pine/neovim](https://github.com/rose-pine/neovim) (dawn variant, MIT)

## Where the data comes from

`variants.dawn` in `lua/rose-pine/palette.lua`, and the same mapping sources as
`rose-pine`: the highlight table in `lua/rose-pine.lua` and the `groups` defaults
in `lua/rose-pine/config.lua`. Upstream applies one highlight table to all three
variants, so `syn`, `vcs`, `diag`, `term` and `chrome` are identical to
`rose-pine`'s, key for key. See that pack's README for why `vcs.added` is `foam`,
why the `diff` values are literals, and why both extended terminal slots are
`leaf`.

## Non-obvious mappings

**`ui.fg` is `text` (`#464261`), as published in `variants.dawn`.** Other rose-pine
ports circulate a lighter dawn foreground; upstream's palette is what this pack
follows.

**The background scale uses different shades than `rose-pine`, not just different
values.** `bg_m3 → bg_p2` is ordered by contrast with the foreground, and dawn's
shades do not simply invert the main variant's:

| Role | `rose-pine` | `rose-pine-dawn` |
|---|---|---|
| `bg_m1`–`bg_m3` | `_nc` | `surface` |
| `bg` | `base` | `base` |
| `bg_gutter` | `surface` | `highlight_low` |
| `bg_p1` | `overlay` | `overlay` |
| `bg_p2` | `highlight_med` | `highlight_med` |

`surface` is *lighter* than `base` in both variants, which in a dark pack means
more contrast and in a light pack less, so it moves from the gutter to the far end
of the recessive side. That leaves the gutter to `highlight_low`, the subtlest
step in the direction of the foreground. `overlay` and `highlight_med` need no
adjustment: they are darker than `base` in dawn and lighter in main, which is
toward the foreground either way.

**`bg_dim` stays on `_nc` even though `_nc` is darker than `base` here.** `_nc` is
upstream's inactive-window background, and dawn dims by darkening. `bg_dim` is a
named role rather than a rung on the contrast scale, so it can follow the meaning
instead of the ordering; that is also why `_nc` is not on the `bg_m*` side in this
pack.

**foot loses its `flash` colour.** As in `rose-pine`: no role means "bell", so the
template does not emit foot's visual-bell colour.
