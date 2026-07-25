# Kanagawa Dragon

Appearance: **dark**
Upstream: [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) (Dragon, MIT)

## Where the data comes from

The palette is upstream `lua/kanagawa/colors.lua` in full, all 103 entries, the
same table every kanagawa pack carries: upstream keeps all three variants' colours
in one flat namespace, so the whole table is what "the palette" means.

The role mapping is upstream `lua/kanagawa/themes.lua`, the `dragon` function,
reproduced verbatim. `ui.pmenu` and `ui.float` are omitted as neovim-only, since
nvim is still hand-maintained.

## Non-obvious mappings

**Dragon is not a self-contained variant.** It claims every one of its own
`dragon*` colours and then borrows about as many again, nearly all of Wave's: `vcs`
takes the `autumn*` trio, `diff` the `winter*` quartet, `diag` reaches for
`samuraiRed`, `roninYellow` and `waveAqua1`, and half the bright terminal slots are
Wave's (`waveRed`, `carpYellow`, `springBlue`, `springViolet1`, `waveAqua2`). This
is upstream's own mapping, not a shortcut here. Dragon is a muted re-shading of
Wave's chrome rather than a separate theme.

**`ui.bg_m1` steps the wrong way.** `dragonBlack2` (`#1d1c19`) is *lighter* than
`ui.bg`'s `dragonBlack3` (`#181616`), so on the recessive side of the scale it sits
a step toward the foreground rather than away from it. Upstream's own numbering,
reproduced rather than corrected: the ladder is the intended reading of
`bg_m3 → bg_p2` and not something a template depends on, and re-deriving it here
would put this pack's surfaces out of step with the plugin's. It is the only shipped
pack that reads this way.

**`ui.bg_search` and `ui.bg_visual` are Wave's blues.** `waveBlue2` and
`waveBlue1`, exactly as upstream sets them; Dragon publishes no selection colour of
its own.

**`syn.operator`, `syn.regex`, `syn.preproc`, `syn.special2` and `syn.special3` are
all `dragonRed`.** Upstream collapses five roles onto one colour here, where Wave
spreads them across `boatYellow2`, `waveRed` and `peachRed`. Dragon is
deliberately flatter.

**`syn.keyword` and `syn.storage` are the same colour.** As in Wave: upstream gives
`statement` and `keyword` a single value and draws no line between control flow and
declarations, so both resolve to `dragonViolet`.

**`syn.variable` is `none`.** Upstream's own value. Variables inherit the default
foreground.

**`chrome` is not upstream.** The four terminal-facing entries follow the same rule
as the other kanagawa packs: `accent` and `accent_alt` are the pack's ANSI blue and
bright blue (`dragonBlue2`, `springBlue`), `author` and `search` its ANSI yellow and
bright yellow (`dragonYellow`, `carpYellow`). `cursor` is `oldWhite` and
`cursor_fg` the background, both matching upstream's own `extras/kitty` and
`extras/ghostty` output for Dragon.

**`chrome.url` is a literal.** `#72a7bc` matches no palette entry. It is upstream's
value in `extras/kitty/kanagawa_dragon.conf`, stored raw rather than snapped to a
nearby colour, as in Wave.

## Unclaimed colours

None of Dragon's own colours are unclaimed: every `dragon*` entry carries a role.
The rest of the palette is Wave's and Lotus's, and most of that is unused here.

## Checked against upstream

All eighteen terminal colours plus background, foreground, cursor and selection
match `extras/ghostty/kanagawa-dragon` exactly. Upstream's file stops at colour 15,
so the two extended slots have no counterpart to compare.
