# Modus Operandi Deuteranopia

Appearance: **light**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Operandi Deuteranopia, GPL-3.0-or-later)

## Where the data comes from

Modus Operandi with its deuteranopia override set applied: the variant for red-green
colour vision deficiency, which replaces the red/green signalling pairs with
blue/yellow ones. Colours and mapping both come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0); see `modus-operandi-tinted/README.md` for the full account of which
upstream file supplies which group. Modus targets WCAG AAA contrast, at least 7:1
against the background.

**Deuteranopia is a variant of the untinted rendering.** The override set in
`colors.lua` touches no background, so `ui.bg` is `bg_main` (`#ffffff`) and the whole
`ui` group is byte-identical to `modus-operandi`'s. Unlike tinted, this variant is a
signalling change rather than a surface change.

`palette` is all 193 entries of `M.modus_operandi`, identical to the other two light
modus packs': the variant is an override *set* inside the same table, so the packs
carry the same colours and differ only in which keys the roles point at.

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_operandi_deuteranopia.toml`, and both extended slots equal
`extras/kitty/modus_operandi_deuteranopia.conf`, which also confirms cursor,
selection and url.

## Non-obvious mappings

**Three of five yellows move, and the other two do not.** The override set replaces
`yellow`, `yellow_warmer` and `yellow_cooler` and leaves `yellow_faint` and
`yellow_intense` alone, so `syn.special3` stays on unprefixed `yellow_faint`
(`#624416`) while everything else yellow-shaped is `deuteranopia_*`. That is
upstream's own selection, not a gap.

**`syn.keyword` and `syn.storage` differ here, the opposite way round from tinted.**
`Keyword` follows the semantic `keyword`, which this variant sets to `blue_cooler`
(`#0000b0`), while `theme.lua` hardcodes `Statement`, `StorageClass`, `Structure`,
`Conditional`, `Repeat` and `Exception` to `magenta_cooler`. So the bare keyword
stands apart from declarations, as in the tinted packs, but on blue rather than on
magenta.

**`syn.preproc` inherits the colour `syn.keyword` vacated.** The variant reassigns
`preproc` from `red_cooler` to `magenta_cooler` (`#531ab6`), which is exactly the
value `keyword` carries in the plain pack.

**Comments are brown.** `comment` is `deuteranopia_yellow_cooler` (`#77492f`), not
the `fg_dim` grey of `modus-operandi`. `syn.deprecated` follows it, since upstream's
bat theme colours `invalid.deprecated` with the comment colour.

**`syn.special1` is `deuteranopia_yellow` (`#695500`).** The role is upstream's
`builtin`, which this variant moves off `magenta_warmer` onto its own yellow.

**`vcs` and `diff` are the point of the variant.** Additions are blue
(`#303099` on `#d5d7ff`), removals yellow (`#553d00` on `#f4f099`) and changes
magenta (`#6f1343` on `#eecfdf`), so no pair a diff has to distinguish is red
against green. `diff.text` shares `diff.change` as in every modus pack, upstream
setting `DiffChange` and `DiffText` to the same background.

**`diag.ok` is `blue`, and this is the one pack in the family that does not take the
port's green.** The other four map it to `green_cooler`, which is the port's own value
for its own role, as `modus-operandi-tinted/README.md` explains. Here the port states
nothing: the override set reassigns `error`, `warning`, `info` and `success` and skips
`ok` entirely, so there is no deuteranopia answer to follow and the theme's own intent
supplies one. The Emacs palette moves `prose-done` from `green` to `blue` for this
variant while `prose-todo` becomes `yellow-warmer`, which is `err` itself, so
upstream's good/bad state pair here is blue against yellow, and the `success` face is
`:foreground ,info` in every variant, which is the `blue` this pack's `diag.info`
already names. Keeping `green_cooler` would leave `diag.ok` at `#00663f` against
`diag.error`'s `#973300`: relative luminances of 0.099 and 0.090, near-identical in
lightness and both collapsing toward the same olive-brown for the readers this variant
exists for. `diag.ok` and `diag.info` therefore share a colour here and not in the
plain packs, which is upstream's arrangement rather than a shortage of hues.

**Green is not banished, it is just not a signal.** The override set touches no green
key, so green keeps both ANSI slots (`#006800`, `#00663f`) and every syntax role it
holds, including `syn.regex`. Syntax hues are not signalling and an ANSI slot is a
fixed contract; what the variant retargets is everything a reader has to identify by
colour alone, which is why the `vcs` foregrounds, the `diff` washes, the yellows and
`diag` all move and `syn` mostly does not.

**`chrome.cursor` is `fg_main`, as in the other modus packs.** This variant sets
`colors.cursor` to `blue_intense` (`#0000ff`), but `extras/kitty.lua` uses `fg_main`
and that is what the terminals follow, which upstream's own committed kitty config
for the variant confirms.

**Only three terminal slots differ from `modus-operandi`.** Slots 3, 11 and 16 carry
`deuteranopia_yellow` and `deuteranopia_yellow_warmer`; the rest of the row,
including `term.17`'s `red_faint`, is the plain pack's. Red keeps its ANSI slot,
since a terminal palette has to fill it.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_operandi_deuteranopia` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.

## Sibling packs

`modus-vivendi-deuteranopia` is the same variant at the other appearance, and shares
this pack's role mapping key for key. `modus-operandi-tritanopia` is the other colour
vision variant, and its README covers the calls the two share.
