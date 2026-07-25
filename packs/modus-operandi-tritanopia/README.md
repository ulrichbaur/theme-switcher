# Modus Operandi Tritanopia

Appearance: **light**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Operandi Tritanopia, GPL-3.0-or-later)

## Where the data comes from

Modus Operandi with its tritanopia override set applied: the variant for blue-yellow
colour vision deficiency. Colours and mapping both come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0); see `modus-operandi-tinted/README.md` for the full account of which
upstream file supplies which group. Modus targets WCAG AAA contrast, at least 7:1
against the background.

`palette` is all 193 entries of `M.modus_operandi`, identical to the other three light
modus packs': the variant is an override *set* inside the same table, so the packs
carry the same colours and differ only in which keys the roles point at.

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_operandi_tritanopia.toml`, and both extended slots equal
`extras/kitty/modus_operandi_tritanopia.conf`, which also confirms cursor, selection
and url.

## Non-obvious mappings

**This variant reaches further into the pack than deuteranopia does.** It moves
half again as many roles, most of the difference in `syn`, and
unlike deuteranopia it touches a surface: `bg_hl_line` is
overridden, so `ui.bg_p1` is `tritanopia_bg_hl_line` (`#dfeaec`) where the plain pack's
is `bg_hl_line` (`#dae5ec`), a hair less blue.

**Red keeps its job and yellow does not.** The override set carries no
`tritanopia_bg_removed` or `tritanopia_fg_removed`, so `vcs.removed` (`#8f1313`) and
`diff.delete` (`#ffd8d5`) stay on the plain pack's reds, while additions go cyan
(`#005079` on `#b5e7ff`) and changes violet (`#6f1343` on `#eecfdf`). Red against cyan
is a pair this deficiency can hold; blue against yellow is the one it cannot, which is
why the three yellows move and the reds move only in shade.

**`diag.warning` leaves the yellow family entirely.** It is `magenta` (`#721045`),
upstream's choice, against `tritanopia_red_warmer` (`#b21100`) for `error`. A yellow
warning is exactly what this variant cannot afford next to anything blue.

**`diag.ok` is `cyan`, the key `diag.info` also names, and the port's green loses.**
As with deuteranopia, the override set reassigns `error`, `warning`, `info` and
`success` and skips `ok`, so the port states nothing for this variant and the theme's
own intent answers: the Emacs palette maps `prose-done` to `cyan` and `prose-todo` to
`red` here, and its `success` face is `:foreground ,info`, which is this `cyan`. See
`modus-operandi-deuteranopia/README.md` for the same call argued at length, and
`modus-operandi-tinted/README.md` for why the other four packs keep the port's green.

**`diag.hint` and `syn.special2` both take `tritanopia_cyan_faint`.** The plugin's own
`hint` keeps the unprefixed value through an assignment-order quirk in `colors.lua`,
which is a bug there rather than a choice to follow.

**`syn.variable` and `syn.identifier` move to `cyan_cooler` while `syn.parameter`
stays `cyan`.** The same split the plain-to-tinted pairs have, and it follows upstream
in both cases; see *Comparing related packs* in `adding-a-pack.md`.

**`syn.special3` keeps an unprefixed `yellow_faint`.** Only `yellow`, `yellow_warmer`
and `yellow_cooler` are overridden, so the escape-character colour stays `#624416`, as
in the deuteranopia packs.

**`chrome.cursor` is `fg_main`, as in every other modus pack.** This variant sets
`colors.cursor` to `red_intense`, but `extras/kitty.lua` uses `fg_main` and that is
what the terminals follow, which upstream's own kitty config for the variant confirms.

**Five terminal slots differ from `modus-operandi`.** Slots 3, 11 and 16 carry the
tritanopia yellows, slot 9 its bright red (`#b21100`) and slot 17 its
`tritanopia_red_faint` (`#702000`). Normal red at slot 1 is untouched: the override set
moves `red_warmer`, `red_cooler` and `red_faint`, but not `red` itself.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_operandi_tritanopia` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.

## Sibling packs

`modus-vivendi-tritanopia` is the same variant at the other appearance, and shares this
pack's role mapping key for key. With this pair the modus family carries every variant
upstream publishes.
