# Modus Vivendi Tritanopia

Appearance: **dark**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Vivendi Tritanopia, GPL-3.0-or-later)

## Where the data comes from

Modus Vivendi with its tritanopia override set applied: the variant for blue-yellow
colour vision deficiency. Colours and mapping both come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0); see `modus-operandi-tinted/README.md` for the full account of which upstream
file supplies which group, and `modus-operandi-tritanopia/README.md` for why removals
keep their red while additions go cyan, why `diag.warning` is magenta, why `diag.ok` is
`cyan`, and why `syn.special3` keeps an unprefixed `yellow_faint`.

`palette` is all 193 entries of `M.modus_vivendi`, identical to the other three dark
modus packs'. **The role mapping is byte-identical to
`modus-operandi-tritanopia`'s**, as every modus pair's is: an appearance is a palette
swap and nothing else.

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_vivendi_tritanopia.toml`, and both extended slots equal
`extras/kitty/modus_vivendi_tritanopia.conf`, which also confirms cursor, selection and
url.

## Non-obvious mappings

**`ui.bg_p1` names `tritanopia_bg_hl_line` and gets the same colour anyway.** Upstream
gives the key the value the plain variant already has, `#2f3849`, so the current line
does not move here the way it does in the light pack. The pack still names the
variant's own key, since that is the key this variant defines and a future upstream
change belongs to it.

**Comments are salmon** (`tritanopia_red_faint`, `#ff9070`), against `#702000` in the
light pack, and `syn.deprecated` follows. Note that `modus-vivendi-tinted`'s comments
are a different salmon (`tinted_red_faint`, `#ff9f80`); the two variants override the
same key to nearly the same colour by different routes.

**Additions are a pale cyan** (`#9fdfdf` on `#004254`) and removals stay the plain
pack's red (`#ffbfbf` on `#4f1119`), the asymmetry the light pack's README explains.

**`diag.ok` and `diag.info` are both `cyan` (`#00d3d0`), which `syn.string` also
names.** Colours are shared across role groups throughout this repo and that is not a
decision; what matters is that no pair a reader must tell apart is a blue against a
yellow.

**`chrome.cursor` is `fg_main`.** Upstream's tritanopia vivendi sets `colors.cursor` to
`red_intense`, but `extras/kitty.lua` uses `fg_main` for the terminal cursor and that is
the mapping this pack's terminals follow, as in every other modus pack.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_vivendi_tritanopia` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.
