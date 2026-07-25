# Modus Operandi Tinted

Appearance: **light**
Upstream: [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes) (Modus Operandi Tinted, GPL-3.0-or-later)

## Where the data comes from

Modus is an Emacs theme. Both the colours and the mapping here come from
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim)
(GPL-3.0 as well), which transcribes Protesilaos Stavrou's palette and is where
this pack's hand-maintained files were generated from in the first place. Modus
targets WCAG AAA contrast (at least 7:1 against the background), which is the
constraint behind most of its choices.

That port is unusually generous about mappings. It defines:

- `colors.lua`: the palette, plus a `setup()` that adds a **semantic layer** on
  top of it: `comment`, `string`, `keyword`, `identifier`, `fn`, `type`,
  `preproc`, `builtin`, `docstring`, `error`, `warning`, `info`, `hint`, `ok`,
  `accent`, `visual`, `cursor`. The tinted variant overrides several of these.
- `theme.lua`: those roles assigned to vim highlight groups, close enough to our
  `syn` names to read straight across.
- `extras/{bat,delta,foot,ghostty,kitty,tmux}.lua`: generators for six of our
  seven targets; only lazygit has none. `term` and most of `chrome` here came from
  `extras/kitty.lua`, `vcs` and `diff` from `extras/delta.lua`.

**The tinted variant is an override set, not a separate table.** `palette` holds
all 193 entries of `M.modus_operandi`, and each role references the effective key:
`ui.bg` is `tinted_bg_main`, not `bg_main`. The `deuteranopia_*` and
`tritanopia_*` entries (Modus's colour-vision-deficiency variants) are carried
too, since upstream keeps them in the same flat table under their own names.

`ui.bg`, `ui.fg` and all sixteen `term` entries equal upstream's committed
`extras/alacritty/modus_operandi_tinted.toml`.

## Non-obvious mappings

**`syn` follows the theme's semantic roles, not the port's own bat theme.**
`extras/bat.lua` hardcodes the *default* variant's palette names: it colours
`keyword` as `magenta_cooler`, while the tinted variant reassigns `keyword` to
`blue`. Where the two disagree the semantic layer wins, so bat matches what
neovim would show for this variant rather than what upstream's bat generator
emits.

**`diag.ok` is the port's own role, and the port supplies it.** The Emacs original has
no `ok` or `success` entry in its palette: its signalling mappings are `err`, `warning`
and `info`, and the `success` *face* is `:foreground ,info`. `ok` exists because
neovim has a `DiagnosticOk` to fill, so it is the port that decides it, and this pack
and the other three plain and tinted packs take its `green_cooler`. Where the port
states nothing is the two colour-vision variants: both override sets reassign `error`,
`warning`, `info` and `success` and skip `ok`, so `modus-operandi-deuteranopia` and
`modus-operandi-tritanopia` follow the theme's own intent instead, and give their
reasons.

**Comments are dark red.** `comment` resolves to `tinted_red_faint` (`#7f0000`),
upstream's choice for the tinted variants specifically, and unlike any other pack
here. `syn.deprecated` follows it, since upstream's bat theme colours
`invalid.deprecated` with the comment colour.

**`syn.keyword` and `syn.storage` genuinely differ.** `Keyword` is `blue` while
`StorageClass`, `Structure`, `Statement`, `Conditional`, `Repeat` and `Exception`
are `magenta_cooler`. Modus draws the line the opposite way round from everforest,
which separates control flow from declarations; here it is the *bare* keyword
that stands apart from both.

**`diff.change` and `diff.text` are both `bg_changed`.** `theme.lua` sets
`DiffChange` and `DiffText` to the same background, so the pack does too rather
than inventing a distinction. `bg_changed` is also one of the few diff colours the
tinted variant does not override, which is why it is unprefixed while `diff.add`
and `diff.delete` are `tinted_*`.

**`chrome.cursor` is `fg_main`, and upstream has three opinions about it.** The
tinted variant sets `colors.cursor` to `red`, `extras/bat.lua` uses `fg_dim` for
the caret, and `extras/kitty.lua` uses `fg_main`. The terminal generator wins: it
is what the hand-maintained files carried, and what a cursor has to be readable
against.

**`ui.bg_search` is `bg_magenta_intense`.** Upstream's selection colour is a
lavender (`#dfa0f0`), not a yellow, and it drives terminal selection, bat's
selection and lazygit's selected line. bat's find-highlight loses upstream's
separate `bg_yellow_intense`, which our template has no role for.

**`chrome.accent` is `blue_warmer`, `accent_alt` is `blue`.** Modus names a whole
accent ladder (`accent_light`, `accent`, `accent_darker`, `accent_dark`); these are
its middle two. `accent` is what `extras/kitty.lua` uses for the active window
border. The hand-maintained tmux and lazygit files used `blue` for both.

**`syn.special3` is `yellow_faint`.** The role covers `invalid` and escape
characters, which upstream colours differently: `comment` and `yellow_faint`
respectively. Escapes are the common case, so they win; `invalid` in bat is rare
and would read oddly in the comment colour anyway.

## Neovim

The plugin ships `modus.lua`, `modus_operandi.lua` and `modus_vivendi.lua` only, so
there is no `modus_operandi_tinted` colorscheme to call. `nvim.lua` selects the
variant through `setup()` instead.

## Sibling packs

`modus-operandi`, `modus-vivendi` and `modus-vivendi-tinted` are the other three
corners of the same theme, and the `deuteranopia` and `tritanopia` pairs are the same
grid at two further variants. All eight share this README's provenance; each records
only its own deviations.
