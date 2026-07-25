# Modus Vivendi Tinted

Appearance: **dark**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Vivendi Tinted, GPL-3.0-or-later)

## Where the data comes from

Modus Vivendi with its tinted override set applied: a blue-black background rather
than pure black. Colours and mapping both come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0); see `modus-operandi-tinted/README.md` for the full account of which
upstream file supplies which group. Modus targets WCAG AAA contrast, at least 7:1
against the background.

`palette` is all 193 entries of `M.modus_vivendi`, identical to `modus-vivendi`'s.
The tinted variant is an override set inside the same table, so the two packs carry
the same colours and differ only in which keys the roles point at: `ui.bg` is
`tinted_bg_main` (`#0d0e1c`) rather than `bg_main` (`#000000`).

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_vivendi_tinted.toml`.

## Non-obvious mappings

**The tinted syntax overrides differ from the operandi ones, and are fewer.** Both
tinted variants reassign `builtin`, `comment`, `docstring`, `keyword`, `fn`,
`identifier`, `string` and `type`, but to different colours, and `preproc` is
overridden **only** for operandi. So this pack's `syn.preproc` stays on the default
`red_cooler`, while `modus-operandi-tinted`'s is `yellow_warmer`.

| Role | `modus-vivendi-tinted` | `modus-operandi-tinted` |
|---|---|---|
| `syn.keyword` | `blue_warmer` | `blue` |
| `syn.string` | `blue` | `cyan` |
| `syn.identifier` | `cyan_warmer` | `green_cooler` |
| `syn.type` | `green_cooler` | `green_warmer` |
| `syn.fun` | `yellow_cooler` | `yellow_cooler` |
| `syn.preproc` | `red_cooler` *(not overridden)* | `yellow_warmer` |

**Comments are salmon.** `tinted_red_faint` resolves to `#ff9f80` here, against
`#7f0000` in the light tinted pack. Same key, same intent, opposite end of the
range. `syn.deprecated` follows it.

**`diff.change` and `diff.text` are unprefixed while `diff.add` and `diff.delete`
are `tinted_*`.** The tinted override set covers `bg_added` and `bg_removed` but not
`bg_changed`, so the changed wash is shared with the untinted variant. Upstream also
sets `DiffChange` and `DiffText` to the same background, which the pack keeps.

**`chrome.cursor` is `fg_main`.** Upstream's tinted vivendi sets `colors.cursor` to
`magenta_warmer`, but `extras/kitty.lua` uses `fg_main` for the terminal cursor and
that is the mapping this pack's terminals follow, as in every other modus
pack.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_vivendi_tinted` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.
