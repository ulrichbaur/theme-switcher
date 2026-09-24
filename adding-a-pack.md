# Adding a theme pack

`README.md` covers what a pack is. This is how to write one, and what has gone wrong before.

## The procedure

1. Find upstream's palette **and** its role mapping.
   The theme's Neovim port is authoritative; rose-pine's is the `rose-pine/neovim` repository.
   Read its source from your plugin directory, or fetch it from GitHub.
2. Import the complete palette into `colors.json`, verbatim names, lowercase hex (see below).
3. Write the role mapping from upstream's own definitions.
   Where upstream contradicts itself, prefer the layer closest to this variant's intent.
4. `theme preview <pack>` and check that every colour in the output is one the pack claims.
   Apps need not assign roles identically; each must look good and draw from the palette.
5. Record non-obvious mappings in the pack's `README.md`, current state only.
   A role no template names is data: give it the variant's own key and move on.
   `grep -rhoE '\{\{(bare\.)?[a-z]+\.[a-z0-9_]+\}\}' templates/ | sed 's/bare\.//'` lists the roles that matter.
6. Apply, look at it, commit.

No registration is needed; packs are discovered by their `colors.json`.
Pick a `priority` no sibling holds, with the family's primary rendering first;
a missing or duplicate value refuses the whole pack set.

## What "complete" means

`palette` is as complete as upstream's own namespace:

- **One flat table** (kanagawa, flexoki): import all of it, other variants included.
- **Per-variant slices with colliding keys** (everforest, rose-pine): import the pack's own slice,
  plus the other appearance of the same variant under a `light_*` or `dark_*` prefix.
  everforest's dark packs need it because ANSI 8 to 15 come from the light slice.
- **Not carried:** other renderings of the same appearance. Each is a pack of its own.

Unclaimed colours are normal.

## What to watch for

- **Upstream terminal mappings are often unusable.** everforest's bright row repeats the normal row;
  the packs build 8 to 15 from the light variant instead. Check `term` before trusting it.
- **A vendored app file can disagree with its own upstream.** Prefer upstream; note it in the pack README.
- **The `bg_m*`/`bg_p*` scale may bottom out at either end.** Say which steps collapse, and onto what.
- **A pack may have no diff backgrounds.** Rosé Pine blends them, so its `diff` roles are hex literals.
- **Measure background steps against the `ui.bg` the pack actually uses.**
  everforest-light on `bg_dim` looked compressed and needed hacks; on `bg0` the plain steps were right.
- **Upstream may contradict itself.** modus sets `keyword` twice; the packs follow the nvim port and note the loser.
- **A theme's own app files outrank the plugin where they overlap.**
  modus ships `extras/`; everforest's author published an Alacritty gist that settled `ui.bg` and ANSI 0 to 7.
  A third-party port is only a data point. rose-pine has neither.
- **A variant may be an override set, not a table.** All eight modus packs share one palette;
  they differ only in which keys the roles name.
- **A light/dark pair may invert cleanly (flexoki) or not at all (Rosé Pine).**
  The background ladder in particular has to be re-derived per appearance.

## Traps

- **Templates are `.tpl`, never `.tmpl`.** Dotfile managers such as chezmoi render `.tmpl` files with their own engine.
- **`paths(scalars)` drops a `false` leaf** (jq 1.8 removed `leaf_paths`). Booleans are `"true"`/`"false"` strings.
- **`theme_die` inside a substitution does not stop the caller.** See the note above it in `lib/common.sh`.
- **Never add a `README.md.tpl`.** It would turn the pack's prose into generated output.

## Comparing related packs

`theme check` cannot catch a role fixed in one pack and forgotten in its sibling.
Preview both and compare resolved colours within one role group.
Palette keys and colour classes do not compare across packs.

Known oddity: in the modus plain-to-tinted pairs, `syn.identifier` and `syn.variable` move
while `syn.parameter` stays `cyan`. It follows upstream.

## Variant coverage

| Family | Present | Upstream also has |
|---|---|---|
| `everforest` | `hard`, `medium`, `soft` | |
| `flexoki` | `-` | |
| `kanagawa` | `wave`, `dragon`, `lotus` | |
| `modus` | `-`, `tinted`, `deuteranopia`, `tritanopia` | |
| `rose-pine` | `main`, `dawn`, `moon` | |

`kanagawa` and `rose-pine` have two dark variants against one light one,
so toggling from the light pack picks the lower priority and `theme variant` reaches the other.
