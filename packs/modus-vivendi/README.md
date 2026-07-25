# Modus Vivendi

Appearance: **dark**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Vivendi, default variant, GPL-3.0-or-later)

## Where the data comes from

Modus Vivendi is the dark counterpart of Modus Operandi: pure black background, no
tint. Colours and mapping both come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0); see `modus-operandi-tinted/README.md` for the full account of which
upstream file supplies which group. Modus targets WCAG AAA contrast, at least 7:1
against the background.

`palette` is all 193 entries of `M.modus_vivendi`.

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_vivendi.toml`.

## Non-obvious mappings

**The role mapping is byte-identical to `modus-operandi`'s.** Every group (`ui`,
`syn`, `vcs`, `diff`, `diag`, `term`, `chrome`) names the same keys; only the table
behind them changes. Modus keeps both appearances in separate tables under the
*same* key names, so an appearance is a palette swap and nothing else. Compare the
rose-pine pair, whose background ladder had to be re-derived, or the flexoki pair,
where every role moved a step along the ramp.

That also means the contrast ordering holds without adjustment: `bg_main`
(`#000000`) → `bg_dim` (`#1e1e1e`) → `bg_inactive` (`#282828`) runs away from the
background in a dark theme exactly as `#ffffff` → `#f2f2f2` → `#e9e9e9` does in a
light one.

**`ui.fg` is pure `#ffffff` on pure `#000000`.** Maximum contrast is the point of
the untinted variants; the tinted ones back off to `#0d0e1c`.

**`syn.keyword` and `syn.storage` are the same colour**, both `magenta_cooler`
(`#b6a0ff`), as in `modus-operandi`, and unlike the tinted variants, which
reassign `keyword`.

**Comments are grey** (`fg_dim`, `#989898`), not the salmon of the tinted variant.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_vivendi_default` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.
