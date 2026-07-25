# Adding a theme pack

The procedure, and what has gone wrong before. `README.md` covers what a pack *is*:
the role groups, the palette layer, the three addressing coordinates.

## The procedure

1. Find upstream's palette **and** its role mapping. Prefer the plugin installed
   under `~/.local/share/nvim/site/pack/core/opt/` over reverse-engineering the
   vendored app files, and treat it as authoritative when the two disagree, since a
   vendored file can be older than the theme it came from. Every shipped family has
   its plugin there, listed in `plugin/40_plugins.lua`. Note that rose-pine's
   directory is `neovim`, after its repo `rose-pine/neovim`, not `rose-pine`. For a
   theme with no plugin installed, fetch the source: `curl` to
   `raw.githubusercontent.com`, and the GitHub trees API lists a repo.
   A theme's nvim port is where its role mapping comes from, so it is worth reading
   even for the apps that are not neovim.
2. Import the complete palette into `colors.json`, verbatim names, lowercase hex.
   See *What "complete" means*.
3. Write the role mapping from upstream's own definitions. Where upstream states the
   same thing twice and contradicts itself, prefer the layer closest to the theme's
   intent; see the modus `keyword` case below.
4. `theme preview <pack>`, then read what it rendered. Nothing is committed to
   diff against, so the check is against the palette rather than against a previous
   render: every colour in the output should be one the pack claims. The bar is
   that each app looks good and draws from the palette, not that all apps assign
   roles identically (see *Match the palette, not each other* in `README.md`).
   Compare sorted unique hex values per file rather than text; a colour outside the
   palette is the thing to chase.
5. Record non-obvious mappings in the pack's `README.md`. Current state only, no
   change-log. Spend the words where a rendered file changes or where a reader would
   otherwise take the mapping for a mistake. A role no template names is data: give it
   the variant's own key, note it in a sentence if at all, and do not go upstream
   hunting for intent.
   `grep -rhoE '\{\{(bare\.)?[a-z]+\.[a-z0-9_]+\}\}' templates/ | sed 's/bare\.//'`
   lists what is actually consumed, which is well short of all 73 roles. The
   `bare.` alternative is not optional: half of what the terminals consume is spelled
   that way, and a pattern without it under-reports the roles that matter most.
6. Apply, look at it, commit. Touching `lib/` as well? `tests/run.sh`.

Adding a pack needs no registration: `theme_packs` discovers packs by their
`colors.json`.

Every pack states a `priority`, and no sibling may already hold the value. Omit it,
misspell it or collide with a sibling and the index refuses the whole pack set, so
every command fails, `theme check` and the pre-commit hook included. Families number
with gaps, so there is usually room to slot a pack in without renumbering; read the
family's current values out of its packs rather than assuming them. Where the pack
lands is a decision, not bookkeeping: `priority` is what `theme toggle` and `theme
variant` order a family by, so the family's primary rendering belongs first. See
*`priority` orders a family* in `README.md`.

## What "complete" means

`palette` is as complete as upstream's own namespace (the reasoning is in
`README.md`). In practice that depends on the shape of upstream:

- **One flat table** (kanagawa, flexoki): import all of it, other variants
  included. `kanagawa-wave` carries 103 keys, of which only 39 are Wave's own; the
  rest are Dragon's and Lotus's. `flexoki-dark` carries the full spec.
- **Per-variant slices with colliding keys** (everforest, rose-pine): import the
  pack's own slice under upstream's names, plus the **other appearance** of the same
  variant family under a prefix (`light_*`, `dark_*`). This is not optional:
  `everforest-dark-hard` carries 27 `light_*` keys because ANSI 8–15 are all drawn from
  them (see below).
- **Not** carried: alternative renderings of the *same* appearance. Those are the
  same roles at a different lightness rather than additional colours, and inside one
  pack they would need compound prefixes (`soft_bg0`, `light_medium_bg0`) naming no
  pack. Such a rendering becomes a pack of its own instead, carrying its own slice
  under upstream's names. `everforest-dark-medium` keeps hard's `palette2` and
  replaces `palette1`, 13 of its 27 own keys; `rose-pine-moon` holds moon's 17 keys
  and no prefixed slice at all, since nothing in it draws on another variant.

Unclaimed colours are normal. In `kanagawa-wave` exactly two of Wave's own colours
are unclaimed, `boatYellow1` and `lightBlue`. Upstream's `colors.lua:43` annotates
`lightBlue` `-- unused yet` itself.

## What to watch for

**Upstream terminal mappings are often unusable.** `colors/everforest.vim`
assigns `terminal_color_8`–`15` the identical values as `0`–`7`, so the bright row
carries no information, and sainnhe's own Alacritty config duplicates it the same
way. `everforest-dark-hard` takes 0–7 from him verbatim and builds 8–15 from the
*light* variant instead, which is why it carries `light_*` palette entries. Check
`term` against upstream before trusting it, and expect to keep the half that is
usable rather than all or none of it.

**A vendored app file can disagree with its own upstream.** A hand-edit outlives
the reason for it, and a vendored file can predate the theme it came from. Where the
two disagree, prefer upstream and note the choice in the pack README.

**The `bg_m*`/`bg_p*` scale may bottom out, at either end.** The everforest dark
packs have exactly one shade below `ui.bg`, so `bg_m1` through `bg_m3` resolve onto
it. The light packs work on `bg0`, upstream's lightest shade, so their recessive side
has nothing at all and those three resolve onto the background. The scale asks for
shades that may not exist; say which, and on which side.

**A pack may have no diff backgrounds at all.** Rosé Pine renders `DiffAdd` and
friends by blending a `git_*` foreground into `base`, so `rose-pine`'s four `diff`
roles are hex literals (`#333c48`, `#43293a`, `#433842`, `#6d5960`), those blends
evaluated against the pack's own background. Neutral surfaces instead would leave
bat unable to tell added from deleted lines, which only have a background.

**Measure a background step against the background the pack actually uses.** Get
`ui.bg` wrong and the rest of the ladder invents problems to solve.
`everforest-light-hard`'s `bg1`–`bg4` sit 4.9, 0.0, 4.0 and 7.9 percentage points of
relative luminance from `bg_dim`, with `bg2` *identical* to it: on that background the
palette reads as too compressed to mark invisible characters, and the honest fix is to
reach past all four to `bg5`. Against `bg0`, which is upstream's own background for the
variant, the same four sit 5.6, 10.6, 14.6 and 18.5 apart and `bg3` is simply the right
answer. An earlier revision of that pack worked on `bg_dim` and carried both the `bg5`
jump and three hand-darkened terminal literals; moving `ui.bg` deleted the need for
all four. Measure the spread rather than trusting the step index, and check the
reference before trusting the spread.

**Upstream may state the same mapping twice and contradict itself.** modus's
`colors.lua:498` sets `keyword = magenta_cooler`, then `:578` reassigns it to
`blue` for the tinted variants, but the port's own committed bat theme uses
`#531ab6` (`magenta_cooler`) for the `keyword` scope in *both*
`modus_operandi.tmTheme` and `modus_operandi_tinted.tmTheme`. This repo follows the
neovim port: `modus-operandi-tinted` maps `syn.keyword` to `blue` (`#0031a9`).
Prefer whichever layer expresses the intent for *this* variant; note the loser in
the pack README.

**A theme's own app files are worth looking for, and may not be in the repo.**
modus's port ships generators for 26 targets under `lua/modus-themes/extras/`,
covering all seven of ours but lazygit. They settled `term`, `vcs`, `diff` and most
of `chrome`. everforest keeps nothing comparable in-tree, but its
[wiki](https://github.com/sainnhe/everforest/wiki) links ports for most of our apps,
and one of them, the
[Alacritty config](https://gist.github.com/sainnhe/6432f83181c4520ea87b5211fed27950),
is by sainnhe himself and covers all six variants. Sort those by authorship: the
theme author's own terminal config settles what a terminal should look like, a
third-party port is a data point. rose-pine offers neither.

**Upstream's app files are a free test, and they outrank the plugin where they
overlap.** modus commits `extras/alacritty/*.toml` per variant; everforest's is the
gist above. Diffing background, foreground and the sixteen ANSI colours against those
is a stronger check than "every difference is explainable", and it is an external
baseline, which `theme preview` on its own cannot give you. It is also worth letting
them win: all six everforest packs take `ui.bg` and ANSI 0–7 from that gist, which is
what moved them off `bg_dim`, and where it disagrees with `s:terminal` in
`colors/everforest.vim` on light white (`bg4` against `bg3`) the config is what the
packs follow.

**A documentation file can be an independent check on the source.** everforest's
`palette.md` restates every `palette1` and `palette2` set, so it verifies a generator
that read `autoload/everforest.vim` without sharing its input. Its Highlights table
also names a usage for each shade, which is where the everforest `ui` ladder comes
from. Note that the table's own values are the *medium* variant's.

**A variant may be an override set rather than a table.** modus keeps `tinted_*`
(32 keys), `deuteranopia_*` (23) and `tritanopia_*` (28) inside the same table as the
base, so all eight modus packs share one 193-key namespace and the four packs of one
appearance have **identical** palettes; they differ only in which keys some two dozen
of the 73 roles name, tritanopia reaching furthest and deuteranopia least. Across
appearances the namespace is the same but 185 of 193 values differ, and the role
mapping copies over untouched: `modus-operandi` and `modus-vivendi` have
byte-identical `ui`, `syn`, `vcs`, `diff`, `diag`, `term` and `chrome` groups.

**A light/dark pair may invert cleanly, or not at all.** flexoki does: both packs
carry the identical palette and the identical role keys, and every role but the two
ANSI blacks names a different step of the one ramp. `flexoki-light` was a table
lookup away from `flexoki-dark`. Rosé Pine does not, and the difference is worth
checking early.

**A light/dark pair does not simply invert its `bg_*` shades.** Rosé Pine's
`surface` is lighter than `base` in *both* variants, which is toward the foreground
in the dark pack and away from it in dawn, so it fills `bg_gutter` in `rose-pine`
and `bg_m1`–`bg_m3` in `rose-pine-dawn`. The rest of a sibling's mapping copies
across; the background ladder has to be re-derived per appearance.

## Traps

**Templates are `.tpl`, never `.tmpl`.** chezmoi renders `.tmpl` with its own
`{{ }}` engine, so a renamed template fails at `chezmoi apply` with
`template: function "ui" not defined`. chezmoi consumed the placeholder before
`theme_render` ever saw it. A `.tpl` file is copied through untouched.

**`jq` 1.8 removed `leaf_paths`.** `paths(scalars)` is the replacement, and it
silently drops a `false` leaf: on jq 1.8.2, `{"a":false,"b":true,"c":1}` yields
`[["b"],["c"]]`. Any boolean placeholder has to be a `"true"`/`"false"` string;
`{{dark}}` is.

**`theme_die` inside a subshell does not stop the caller.** Command and process
substitutions swallow the `exit`, so the caller has to check the return value
explicitly. `theme_render` is always called this way: `lib/check.sh` and the
staging loop in `lib/apps.sh` both read its status, and in `apps.sh` that check is
what keeps a broken template out of `active/`.

**Never add a `README.md.tpl`.** A pack's `README.md` holds what `colors.json`
cannot express, and `templates/` decides what gets rendered, so a template of that
name would quietly turn prose into generated output. Don't.

## Comparing related packs

`theme check` catches a pack that no longer renders. It cannot catch a role fixed
in one pack and forgotten in its sibling: both render cleanly. To check that by
hand, `theme preview` both and compare **resolved colours within one role group**.

Palette keys do not compare across related packs: modus's tinted variants read
`tinted_*`, and flexoki's two variants name different steps of one ramp. Neither do
colour classes across groups: a theme with one pink uses it for `syn.fun`,
`chrome.author` and `term.5` without that being a decision.

One difference is unexplained. In both plain-to-tinted modus pairs, `syn.identifier`
and `syn.variable` move (`cyan` → `green_cooler` in operandi, `cyan` →
`cyan_warmer` in vivendi) while `syn.parameter` stays `cyan`. It follows upstream,
so it is probably intentional there.

## Variant coverage

Every family carries every variant its upstream publishes, so the right-hand column is
empty. It stays in the table because that is the column a new family fills in.

| Family | Present | Upstream also has |
|---|---|---|
| `everforest` | `hard`, `medium`, `soft` | |
| `flexoki` | `-` | |
| `kanagawa` | `wave`, `dragon`, `lotus` | |
| `modus` | `-`, `tinted`, `deuteranopia`, `tritanopia` | |
| `rose-pine` | `main`, `dawn`, `moon` | |

Whether adding a variant leaves a hole depends on whether upstream publishes it at
both appearances. `theme toggle` grades its sibling lookup: same variant at the other
appearance first, then any pack in the family, each in priority order.

`everforest`, `flexoki` and `modus` fill their grids, so every pack has a
same-variant counterpart and toggle never leaves the variant it is on.

`kanagawa` and `rose-pine` reach the second grade instead. `wave` and `dragon` are
both dark, so toggling from `kanagawa-lotus` has two candidates and neither shares
the `lotus` variant; `main` and `moon` put `rose-pine-dawn` in the same position.
`priority` is what chooses, and the lower value wins, so each family's primary dark
rendering keeps the toggle and the alternative is reached with `theme variant`. Any
family that grows a same-appearance variant without its counterpart faces the same
choice, and has to state it: two packs of one family may not share a priority.
