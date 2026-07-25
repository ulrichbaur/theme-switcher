# Rosé Pine

Appearance: **dark**
Upstream: [rose-pine/neovim](https://github.com/rose-pine/neovim) (main variant, MIT)

## Where the data comes from

`variants.main` in `lua/rose-pine/palette.lua` for the colours, and the highlight
table in `lua/rose-pine.lua` plus the `groups` defaults in
`lua/rose-pine/config.lua` for the mapping. Unlike everforest, this palette is
already role-named (`love`, `gold`, `rose`, `pine`, `foam`, `iris`, `leaf`), so
`syn` is a transcription of upstream's own group definitions rather than a
reading of shades.

The `groups` table in `config.lua` is where upstream states the things other
themes leave to convention: `error`/`warn`/`info`/`hint`/`ok` map straight onto
`diag`, and `git_add`/`git_change`/`git_delete` onto `vcs`.

## Non-obvious mappings

**`vcs.added` is `foam`, not `pine`.** Upstream's `git_add` is `foam`: Rosé Pine
does not treat additions as green. The hand-maintained delta file used `pine`,
presumably reasoning from the ANSI green slot. Upstream wins; `chrome.accent` is
also `foam`, so delta's file header and its added lines now share a hue, which is
mild enough next to a coloured background wash.

**The `diff` washes are literals, computed from upstream's blends.** Rosé Pine has
no diff background colours at all: it renders `DiffAdd` and friends as the
corresponding `git_*` foreground blended into `base`, at 20% (40% for `DiffText`).
The four `diff` values are those blends evaluated against `base` (`#191724`), so
delta and bat show what neovim shows. They are the only colours in this pack that
are not palette references.

**Four background slots collapse onto `_nc`.** The palette has exactly one shade
darker than `base`: `_nc`, upstream's inactive-window background. `ui.bg_m1`
through `ui.bg_m3` and `ui.bg_dim` all take it.

**`bg_p1` is `overlay`, not `surface`.** `bg_p1` is what bat draws as the current
line, and upstream's `CursorLine` is `overlay`. `surface` (upstream's `panel`
colour) sits below it on the scale and takes `bg_gutter`; `bg_p2` continues onto
`highlight_med`, since the three surfaces alone cannot fill six slots.

**`highlight_low` is unused.** Upstream itself only uses it for one plugin
integration's documentation background. It stays in the palette as the shade
between `surface` and `overlay`, available if a role needs it.

**Brights repeat the normals.** That is upstream's terminal spec, not an accident
of the kind everforest has: only bright black differs, `overlay` → `muted`. Note
that `pine` fills the green slot and `rose` the cyan one.

**`term.16` and `term.17` are both `leaf`.** `leaf` is the one accent ANSI has no
slot for. Both extended slots take it, following the pack's own
brights-repeat-normals convention.

**`chrome` is not upstream.** `chrome.url` is `iris` (upstream's `link` group) and
`chrome.search` is `gold` (its `Search` background). `chrome.accent` and
`chrome.accent_alt` are both `foam`, one accent throughout, as the
hand-maintained tmux and lazygit files had it; upstream's own kitty theme uses
`pine` for the active border instead.

**foot loses its `flash` colour.** The hand-maintained file set foot's visual-bell
colour to `gold`. No other pack sets it and no role means "bell", so the template
does not emit it.
