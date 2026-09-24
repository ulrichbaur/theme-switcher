# Kanagawa Wave

Appearance: **dark**
Upstream: [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) (Wave, the default variant, MIT)

## Where the data comes from

The palette is upstream `lua/kanagawa/colors.lua` in full, all 103 entries. That
includes the `dragon*` and `lotus*` families, which belong to kanagawa's other two
variants and which no role here references; upstream keeps every variant's
colours in one flat table, so the whole table is what "the palette" means.

The role mapping is upstream `lua/kanagawa/themes.lua`, the `wave` function,
reproduced verbatim. Two groups are omitted: `ui.pmenu` and `ui.float` are
neovim-only, and `nvim.lua` has no template.

## Non-obvious mappings

**`syn.keyword` and `syn.storage` are the same colour.** Upstream gives
`statement` and `keyword` a single value and draws no line between control flow
and declarations, so both roles resolve to `oniViolet`. Packs that do make the
distinction (everforest, for one) set them differently.

**`syn.variable` is `none`.** Upstream's own value. Variables inherit the
default foreground rather than being coloured.

**`ui.bg_search` uses `sumiInk4` instead of upstream's `waveBlue2`.** The quieter
neutral highlight works better for selected rows in lazygit and terminal text
selection; bat's line and search highlights also inherit it.

**`chrome` is not upstream.** Terminals need a cursor colour and lazygit needs
to pick an author colour; kanagawa has no opinion on either. In lazygit, the git
user's own commits use the blue accent and everyone else's use the subdued
`fujiGray` author role.

**`chrome.url` is a literal.** `#72a7bc` matches no palette entry, so it is
stored as a raw hex rather than snapped to a nearby colour.

## Unclaimed colours

Most of the palette is unclaimed, because most of it is Dragon's and Lotus's.
Within Wave's own colours, `lightBlue` and `boatYellow1` are the two no role maps
to; upstream marks `lightBlue` "unused yet" as well. An unclaimed colour is
available if a future role wants it.
