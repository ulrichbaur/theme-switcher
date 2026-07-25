# Rosé Pine Moon

Appearance: **dark**
Upstream: [rose-pine/neovim](https://github.com/rose-pine/neovim) (moon variant, MIT)

## Where the data comes from

`variants.moon` in `lua/rose-pine/palette.lua`, and the same mapping sources as
`rose-pine`: the highlight table in `lua/rose-pine.lua` and the `groups` defaults
in `lua/rose-pine/config.lua`. Upstream applies one highlight table to all three
variants, so `ui`, `syn`, `vcs`, `diag`, `term` and `chrome` are identical to
`rose-pine`'s, key for key. See that pack's README for why `vcs.added` is `foam`,
why three background slots collapse onto `_nc`, why `bg_p1` is `overlay` rather
than `surface`, why `highlight_low` is unused, and why both extended terminal
slots are `leaf`.

Moon is a second dark rendering rather than the other appearance, so it carries no
prefixed cross-appearance slice: nothing in it draws on dawn, and its bright
terminal row repeats its normals as upstream specifies.

## Non-obvious mappings

**Nine of seventeen palette entries differ from `rose-pine`.** The four surfaces
(`_nc`, `base`, `surface`, `overlay`), the three `highlight_*` steps, `rose`
(`#ebbcba` → `#ea9a97`) and `pine` (`#31748f` → `#3e8fb0`). `muted`, `subtle`,
`text`, `love`, `gold`, `foam`, `iris` and `leaf` are byte-identical to `main`, so
the two dark packs differ mostly in ground rather than in accent.

**The background ladder is `main`'s, and needed no re-deriving.** Ordered by
contrast with the foreground, moon's shades fall in the same sequence as the main
variant's (`_nc` below `base`; then `surface`, `highlight_low`, `overlay`,
`highlight_med`, `highlight_high` above it), and `_nc` is again the only shade
darker than `base`. The steps are wider: `overlay` sits 2.3 points of relative
luminance above `base` where main's sits 0.97, so the `bg_p1` current-line
highlight reads more clearly here than in `rose-pine`.

**The `diff` washes are literals, recomputed against moon's `base`.** As in
`rose-pine`, upstream has no diff background colours and blends the `git_*`
foregrounds into the working background, 20% for `DiffAdd`/`DiffChange`/
`DiffDelete` and 40% for `DiffText`. Evaluated against `#232136` with upstream's
own rounding (`utilities.blend`, `math.floor(x + 0.5)`) those give `#3b4456`,
`#4b3949`, `#4b3148` and `#73515d`. `change` and `text` both derive from `rose`,
which moon shifts, so all four differ from the main pack's. They are the only
colours here that are not palette references.

**`priority` is 30, behind `rose-pine-dawn`'s 20.** The family now publishes two
dark renderings against one light one, as kanagawa does, so `theme toggle` from
`rose-pine-dawn` has two candidates and neither shares dawn's variant. The lower
value wins, so toggling from dawn still lands on `rose-pine`. Reaching moon is
`theme variant`, and `theme list` shows the family interleaved (`main`, `dawn`,
`moon`) rather than in two appearance blocks.

**foot loses its `flash` colour.** As in the sibling packs: no role means "bell",
so the template does not emit foot's visual-bell colour.
