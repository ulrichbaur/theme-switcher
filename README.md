# theme-switcher

Multi-app **theme pack** applicator. Packs are data; a table of apps drives the rest.

```text
theme apply <pack-id>
  → check every file the pack owes, before writing any
  → each app.install(pack)   # write ~/.config/theme/active/… (and app-specific bits)
  → write state (current and last choice per appearance)
  → each app.reload()        # best-effort live update
```

## Layout

```text
bin/theme           CLI
adding-a-pack.md    authoring a pack: procedure, pitfalls, traps
lib/
  common.sh         paths, log, pack appearance
  pack.sh           pack index, filter, ring walk, resolve
  apps.sh           app table, default install, dispatch reload|doctor
  apply.sh          apply / reload / toggle / variant / show current
  render.sh         colors.json + template → an active file
  check.sh          theme check / preview
templates/          one <file>.tpl per generated active file
apps/               optional, one file per app with hooks beyond the default install
  kitty.sh
  ghostty.sh
  foot.sh
  tmux.sh
  nvim.sh
  bat.sh
  delta.sh
  lazygit.sh
packs/<id>/         pack data (see Pack convention)
tests/run.sh        the suite; fixtures/ beside it
```

`tests/run.sh` covers the pack index, the renderer, the toggle and step rules, the
staging rollback and one real apply, against fixture packs under `tests/fixtures/`.
It needs only bash and jq, writes nothing outside its own temp root, and takes a
couple of seconds. The pre-commit hook runs `theme check`, not the suite, so run it
by hand after touching `lib/`.

## CLI

```bash
# Chezmoi installs a `theme` launcher in ~/.local/bin.
export PATH="$HOME/.local/bin:$PATH"

theme                     # current (`theme status` is the same thing)
theme help                # the usage block
theme list
theme list dark           # one appearance only
theme apply rose-pine     # unique prefix ok, so `theme apply rose-pine-daw` works
theme reload              # re-apply current + reload hooks
theme toggle              # light ↔ dark, preferring the current theme's sibling
theme variant             # next variant of the current family and appearance
theme cycle               # next theme of the current appearance
theme doctor              # active files, drift vs the current pack, live app state
theme check [<id>]        # fail if any pack no longer renders
theme preview <id> [dir]  # render a pack to a directory, print the path
```

`apply` renders `active/` from the pack's `colors.json`. Nothing is generated
into `packs/`, so there is no committed output to keep in sync, no build step to
forget, and no difference between the source tree and the deployed copy.

Rendering is safe to do at switch time because `theme_apps_install` renders the
whole pack beside `active/` and only then moves it in: a template that cannot
render fails the apply and leaves `active/` on the previous theme, whole.

What that costs is discovery time. A pack is only rendered when someone applies
it, so an unknown palette key in a pack you have not used in a month surfaces at
the moment you switch to it. `theme check` renders every pack in about a second
and is what the pre-commit hook runs.

### Requirements

Bash and `jq` are required. App executables are optional; absent apps skip their
reload hooks.

### Environment

| var | meaning |
|-----|---------|
| `THEME_KITTY_SOCKET_GLOB` | kitty socket glob (default `/tmp/kitty-*`, must match `listen_on` in `kitty.conf`) |
| `THEME_NO_RELOAD` | set to any value to install without running reload hooks, so an apply leaves running apps alone |

The state root is fixed at `~/.config/theme`: every consumer config hardcodes
that path, so it is not a knob the switcher can honor on its own.

## App contract

`THEME_APP_FILES` in `lib/apps.sh` is the registry: it maps each app to the file
it expects in `active/`, and that mapping is the whole default behaviour, a render
of `templates/<file>.tpl` to `active/<file>`. Adding yazi means one entry there
plus `templates/yazi.conf.tpl`, and no module file: the default is the whole of
what an app that reads `active/` needs. Every shipped app has one anyway, but
`apps/foot.sh` shows how little it can be, a doctor hook and nothing else.

`apps/<name>.sh` is optional and defines only the hooks that app actually has:

```bash
theme_<name>_install  pack_dir active_file
                                 # extra work after the default install, for an
                                 # app that cannot read active/ directly
theme_<name>_reload              # live update running instances
theme_<name>_doctor              # state the pack cannot describe: a stale cache,
                                 # an unreachable socket, a config moved upstream
```

`active/<file>` is always written by the same line in `apps.sh`, so the app table
stays the single source of every filename and an install hook only adds to it.
Undefined hooks are skipped, so there are no stubs: only `bat` adds an install
step (it also registers the theme in bat's cache), and only some apps define
reload or doctor hooks (see `apps/*.sh` for which). `theme doctor` checks
active-file presence and content itself: it re-materializes the current pack and
compares, so a pack edited after it was applied reads as stale rather than
passing on presence alone.

Every app in the table gets its file written on every apply, so the active files
and the recorded state always describe one pack. An app that is not installed or
not wired up ignores the file written for it.

### Shipped apps (v1)

`kitty` `foot` `ghostty` `tmux` `nvim` `pi` `bat` `delta` `lazygit`

## Pack convention

```text
packs/<id>/
  colors.json        # SOURCE OF TRUTH: identity + palette + role mapping
  README.md          # hand-written: provenance and non-obvious mappings
  nvim.lua           # hand-maintained: the one app with no template
```

Everything else an app reads (`kitty.conf`, `foot.ini`, `ghostty.theme`,
`tmux.conf`, `bat.tmTheme`, `delta.gitconfig`, `lazygit.yml`) is rendered into
`~/.config/theme/active/` at apply time and lives nowhere else.

**`colors.json` is the source of truth for a pack.** Its first keys are the
pack's identity (`name`, `appearance`, `family`, `variant`, `priority`); the rest
is colour.
Identity lives beside the colours rather than in a second file, so the two cannot
disagree; a directory without a `colors.json` has no identity and does not list
or apply.

The colour half has two layers: `palette` holds the theme's own named colours
verbatim from upstream, and the role groups map a role onto a palette key.
Templates name only roles, so a palette tweak propagates and a role typo fails the
apply instead of silently changing a colour.

`README.md` and `nvim.lua` stay hand-written because no template names them:
`templates/` decides exactly what gets rendered.

**Writing a new pack is `adding-a-pack.md`.** It covers the procedure, the shapes
upstream palettes come in, and the pitfalls the existing packs hit.

Install is mostly a render of `templates/<file>.tpl` to
`~/.config/theme/active/<file>`. Bat additionally replaces its stable cached
`theme-switcher` theme.

### The role groups

Adopted from `kanagawa.nvim`'s own `lua/kanagawa/themes.lua` rather than invented,
because it was designed against real highlight groups and is already documented
there via LuaLS annotations. No pack has needed a role outside it.

| Group | Contents | Drives |
|---|---|---|
| `palette` | upstream's named colours, verbatim and complete | nothing directly; the archive |
| `term` | 16 ANSI + 2 extended | kitty, ghostty, foot, tmux, lazygit |
| `ui` | `fg`, `fg_dim`, `fg_reverse`, `bg_dim`, `bg_m3…bg_p2`, `bg_gutter`, `bg_search`, `bg_visual`, `special`, `nontext`, `whitespace` | every app |
| `syn` | 20 syntax roles | bat, lazygit |
| `vcs` | `added`, `removed`, `changed` (foregrounds) | delta, lazygit |
| `diff` | `add`, `delete`, `add_emph`, `delete_emph`, `change`, `text` (backgrounds) | delta, bat |
| `diag` | `error`, `warning`, `info`, `hint`, `ok` | bat |
| `chrome` | `cursor`, `cursor_fg`, `url`, `accent`, `accent_alt`, `author`, `search` | every app |

The `Drives` column is what `templates/` names, so
`grep -rlE '\{\{(bare\.)?<group>\.' templates/` is the current answer. A group
drives an app through one role as readily as through twenty: `lazygit` reaches into
`syn` for a single commit background, and `tmux` into `term` for one dim grey.

**`bg_m3 → bg_p2` is ordered by contrast with the foreground, not by lightness.**
In a dark pack `bg_p2` is the lightest shade, in a light pack the darkest, so
templates need no appearance conditionals. The scale asks for shades that may not
exist, and it can run out at either end: the everforest dark packs have one shade
below `ui.bg`, so `bg_m1` through `bg_m3` collapse onto it, and the light packs work
on upstream's lightest shade and have none, so those three collapse onto the
background itself.

It is the intended reading of the scale rather than a guarantee, since a pack
reproducing upstream's own mapping inherits upstream's ordering with it. No template
depends on the order, so where the two disagree the pack follows upstream and says
so: `kanagawa-dragon`'s `bg_m1` sits a step *toward* its foreground, not away.

**Appearance is a flag exactly once.** delta's `dark = true/false` is the only
place a template needs to know which way round the appearance runs; it is
`{{dark}}`, derived from `appearance` in `lib/render.sh`, and it is a string
because `paths(scalars)` silently drops a `false` leaf.

`ui.pmenu` and `ui.float` exist upstream and are omitted here: they are
neovim-only. `syn.storage` is the one addition. It separates declaration keywords
from control flow, a distinction several themes make and kanagawa does not, and a
pack that draws no line gives `syn.keyword` and `syn.storage` the same value.

**`palette` is as complete as upstream's own namespace**, not just the subset a
pack's roles claim. Roles reach outside a port's selection often; `flexoki-dark`'s
four `diff` washes all name steps its port does not name. Import only the claimed
subset and the next role sends you back to upstream. Unclaimed colours are normal,
not a smell. Names stay verbatim; hex is normalised to lowercase, since upstream
case varies, carries no information, and churns every generated file.

`chrome` is the only group not taken from upstream. Keep it small: every entry
must be justified by a value that already existed in the pack's app files. If a
pack needs a private role of its own, the generator is becoming a config
language.

### Three levers: family, variant, appearance

`colors.json` addresses a pack by three independent coordinates, and each
navigation command holds two of them fixed:

| Lever | Examples | Moved by |
|---|---|---|
| `family` | `everforest`, `modus`, `rose-pine` | `theme cycle`, `theme apply <id>` |
| `variant` | `hard`, `tinted`, `wave`, `main` (upstream's alternative renderings) | `theme variant` |
| `appearance` | `light`, `dark` | `theme toggle` |

`variant` is optional and omitted where upstream publishes exactly one rendering
per appearance, as with flexoki and plain modus. `appearance` and `priority`
(below) are required of every pack.

The three are kept as separate fields rather than folded into `family` because
they vary independently: modus crosses tinted, deuteranopia and tritanopia × light/dark
as a full grid, and a compound `family: "modus-tinted"` would encode the second axis by
string concatenation, which here would mean four family names for one theme.

**Not every family fills the grid, and toggle handles that.** `rose-pine`'s light
rendering is the `dawn` variant, not `main` at light. So `theme toggle` takes the
family sibling: the same variant at the other appearance where the family
publishes one, any family member at that appearance otherwise. Only a one-sided
family has no sibling at all, and then toggle takes the pack last applied on that
side. If you have applied none, it says so rather than reaching for a pack of
another family, which would answer a toggle by changing theme.

Every shipped family is two-sided, so the remembered pack is the fallback for a
pack set that does not exist yet. It stays because the answer it gives is one you
chose; a pack picked for you by the sort order is not.

### `priority` orders a family

`priority` is a fourth field, and not a lever: nothing moves it. It fixes the order
of a family's packs, which is what settles the second grade above when it holds more
than one candidate. `kanagawa` publishes two dark renderings against one light one,
so toggling from the light pack has to choose between them, and the lower priority
wins. Without the field the winner would be whichever id sorted first, which is the
alphabet making a theme decision.

It orders the variant walk for the same reason, and `theme list` prints in it.
`theme list` groups by family and then priority alone, with appearance not a key. A
family is therefore free to number across the light/dark line, and one that does
lists interleaved rather than in two appearance blocks. `theme list dark` and `theme
list light` narrow to one appearance in that same order, which is where an
interleaved family reads with gaps. Run `theme list` to see the order each family
currently declares; it is a preference and it moves.

Three rules keep it meaningful:

- **Family is always the primary sort key**, so priorities from different families
  are never compared. The same value in two families means nothing to either.
- **Every pack states one.** There is no default. A pack placed by a value nobody
  chose is the arbitrary ordering the field exists to remove, so an absent priority
  is refused exactly like a malformed one, and a family of one is no exception.
- **No two packs of one family may share one.** The pair would have no defined
  order, which is the whole point of the field.

All three are enforced where the pack index is read, and every command reads the
index, so a bad pack set fails `theme check` and with it the pre-commit hook. The
failure is the whole set, not the one pack: an unorderable family has no correct
answer to fall back to.

Leave gaps between values, so a pack can be slotted between two others without
renumbering the family.

The triple is meant to identify a pack uniquely. Nothing enforces it: with the
packs written by hand, a duplicate would be a typo you would see in
`theme list`.

## State

```text
~/.config/theme/
  current            # pack id
  last-light         # most recently applied light pack
  last-dark          # most recently applied dark pack
  active/            # files apps include or the tool manages
```

Chezmoi-friendly: the switcher owns `~/.config/theme/**` plus
`~/.config/bat/themes/theme-switcher.tmTheme`. Chezmoi-managed app configs
provide the stable wiring.

## Wiring

The app configs in this repository include or reference the active theme files.
Bat's config keeps a static `--theme="theme-switcher"`; applying a pack replaces
that cached theme. Pi likewise selects the stable `theme-switcher` name and loads
`active/pi.json`; its custom-theme watcher provides the live update.

`theme doctor` does not re-check those includes. `chezmoi status` already reports
source-vs-deployed drift, and grepping a managed config for a line this repo
commits only ever confirms itself. Doctor probes what chezmoi cannot see: whether
bat's cache still holds the theme, whether git resolves `delta.*` to the include,
whether a kitty socket answers, and whether `LG_CONFIG_FILE` is set in the shell
you are in.

Neovim is pull-based: the managed plugin loads `active/nvim.lua` on startup and
provides `:UserTheme` for manual reloads.

Foot is pull-based with no manual escape hatch, so it has no reload hook. Its
`SIGUSR1`/`SIGUSR2` signals switch between the `[colors-dark]`/`[colors-light]`
sections parsed at startup rather than re-reading `foot.ini`, so signalling a
running window would only flip between two stale palettes. A window keeps the pack
it opened with; open a new one to pick up the current pack. Doctor reports how
many running windows are behind.

## Design notes

- **Match the palette, not each other.** An app file must draw its colours from
  its pack's palette, but apps need not agree on which role plays which part. A
  terminal, a diff viewer and a TUI have different amounts of colour to work with
  and different things worth emphasising; forcing identical role assignments makes
  some of them worse. Where an app looks better with a different choice, make that
  choice in its template and record why in the pack README. Each app should look
  good, and they should visibly belong to the same theme.
- **Packs = data, apps = code.** Theme fidelity is a pack problem; the tool stays
  generic.
- **Convention over schema:** fixed filenames per app, one file per pack.
- **Check before write.** Install verifies the whole pack first, then stages it
  and moves it into place, so neither a broken pack nor a failed copy leaves
  `active/` mixing two themes. That check on apply is the only pack lint; there is
  no separate validate step.
- **Reload is best-effort.** Install always succeeds independently of live hooks.

## Later

- More app modules (yazi, starship, …)
- fzf picker UI
- **nvim.** It keeps its colorscheme plugins and a hand-maintained `nvim.lua` per
  pack; there is no `nvim.lua` template. Generating it would mean extending `syn`
  to treesitter captures and LSP semantic tokens and restoring `ui.pmenu` and
  `ui.float`, a much larger surface than bat's.
- **The pre-commit hook is repo-local.** `.githooks/pre-commit` runs `theme
  check` when a commit touches `templates/` or a `colors.json`, and it is active
  only where `git config core.hooksPath .githooks` has been set.
