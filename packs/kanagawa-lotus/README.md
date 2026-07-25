# Kanagawa Lotus

Appearance: **light**
Upstream: [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) (Lotus, MIT)

## Where the data comes from

The palette is upstream `lua/kanagawa/colors.lua` in full, all 103 entries, the
same table every kanagawa pack carries: upstream keeps all three variants' colours
in one flat namespace, so the whole table is what "the palette" means.

The role mapping is upstream `lua/kanagawa/themes.lua`, the `lotus` function,
reproduced verbatim. `ui.pmenu` and `ui.float` are omitted as neovim-only, since
nvim is still hand-maintained.

Lotus is the only light pack in the kanagawa family, so it is the toggle
counterpart for both Wave and Dragon.

## Non-obvious mappings

**Lotus is nearly self-contained.** Unlike Dragon, which borrows heavily from Wave,
Lotus maps almost all of its own `lotus*` colours and borrows exactly one from
elsewhere: `term[0]`, ANSI black, is `sumiInk3` — Wave's *background*. In a light
theme the darkest available ink is what ANSI black has to be, and Lotus publishes
no near-black of its own.

**Terminal selection differs from upstream's own terminal configs, deliberately.**
`themes.lua` declares `bg_search = lotusBlue2` (`#b5cbd2`) and
`bg_visual = lotusViolet3` (`#c9cbd1`). Upstream's `extras/` generators are not
consistent about which of the two a terminal selection should use: the Wave and
Dragon files use `bg_search`, the Lotus files use `bg_visual`. This pack follows
`themes.lua`, which is the mapping source of record and what the neovim colorscheme
itself reads, so selection renders as `#b5cbd2` where
`extras/ghostty/kanagawa-lotus` shows `#c9cbd1`. Both are Lotus colours; the
templates pick `ui.bg_search` for every pack, and singling Lotus out would make it
disagree with its own siblings.

**`syn.deprecated` and `syn.comment` are the same colour.** Both `lotusGray3`.
Upstream draws no distinction in Lotus, where Wave separates them (`katanaGray` and
`fujiGray`).

**`syn.keyword` and `syn.storage` are the same colour.** As in the other kanagawa
packs, both resolve to `lotusViolet4`.

**`syn.variable` is `none`.** Upstream's own value. Variables inherit the default
foreground.

**`chrome` is not upstream.** The four terminal-facing entries follow the same rule
as the other kanagawa packs: `accent` and `accent_alt` are the pack's ANSI blue and
bright blue (`lotusBlue4`, `lotusTeal2`), `author` and `search` its ANSI yellow and
bright yellow (`lotusYellow`, `lotusYellow2`). `cursor` is `lotusInk2` and
`cursor_fg` the background, both matching upstream's own
`extras/kitty/kanagawa_light.conf`.

**`chrome.url` is a literal, and not the same literal as its siblings.** `#73a7bc`
matches no palette entry. Wave and Dragon use `#72a7bc`; Lotus differs by one digit.
That is upstream's value in `extras/kitty/kanagawa_light.conf`, kept as found rather
than unified.

## Unclaimed colours

Three of Lotus's own colours carry no role: `lotusBlue1`, `lotusBlue3` and
`lotusGray2`. All three appear in `themes.lua` only inside `ui.pmenu` and
`ui.float`, the two groups omitted as neovim-only, so they are unclaimed for exactly
that reason and would return if nvim were ever generated.

## Checked against upstream

All sixteen ANSI colours plus background, foreground and cursor match
`extras/ghostty/kanagawa-lotus` exactly. Selection differs by design, as above.
Upstream's file stops at colour 15, so the two extended slots have no counterpart to
compare.
