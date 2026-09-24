# theme-switcher

Multi-app theme pack applicator. Packs are data; a table of apps drives the rest.

```text
theme apply <pack-id>
  → check every file the pack owes, before writing any
  → each app.install(pack)   # write ~/.config/theme/active/… (and app-specific bits)
  → write state (current and last choice per appearance)
  → each app.reload()        # best-effort live update
```

## Install

The tool targets Linux. It needs bash, GNU coreutils and `jq`.
Clone the repository anywhere and put `bin/theme` on your `PATH`:

```bash
git clone https://github.com/ulrichbaur/theme-switcher.git ~/.local/share/theme-switcher
ln -s ~/.local/share/theme-switcher/bin/theme ~/.local/bin/theme
theme apply rose-pine
```

Then point each app's config at its active file (see [Wiring](#wiring)).
`theme doctor` reports which apps are not wired yet.

To work on the repository, enable the pre-commit hook and run the suite:

```bash
git config core.hooksPath .githooks
tests/run.sh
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
packs/<id>/         pack data (see Pack convention)
tests/run.sh        the suite (bash + jq, a few seconds); run it after touching lib/
```

## CLI

```bash
theme                     # current (`theme status` is the same thing)
theme list [dark|light]   # all packs, or one appearance
theme apply rose-pine     # unique prefix ok
theme reload              # re-apply current + reload hooks
theme toggle              # light ↔ dark, preferring the current theme's sibling
theme variant             # next variant of the current family and appearance
theme cycle               # next theme of the current appearance
theme doctor              # active files, drift vs the current pack, live app state
theme check [<id>]        # fail if any pack no longer renders
theme preview <id> [dir]  # render a pack to a directory, print the path
```

`apply` renders `active/` from the pack's `colors.json` at switch time; nothing is generated into `packs/`.
The pack is rendered beside `active/` and then moved in, so a failed render leaves the previous theme whole.
A pack is only rendered when applied, so `theme check` renders every pack and the pre-commit hook runs it.

Requires bash and `jq`. App executables are optional; absent apps skip their reload hooks.

| var | meaning |
|-----|---------|
| `THEME_KITTY_SOCKET_GLOB` | kitty socket glob (default `/tmp/kitty-*`, must match `listen_on` in `kitty.conf`) |
| `THEME_NO_RELOAD` | install without running reload hooks |

The state root is `$XDG_CONFIG_HOME/theme`, which defaults to `~/.config/theme`.
Every consumer config hardcodes it, so this README writes it as `~/.config/theme`.

## App contract

`THEME_APP_FILES` in `lib/apps.sh` maps each app to its file in `active/`.
By default, the renderer turns `templates/<file>.tpl` into `active/<file>`.
A render hook can customize that step. Simple apps need one table entry and one template, with no module file.

`apps/<name>.sh` is optional and defines only the hooks the app has:

```bash
theme_<name>_render   template colors_json   # app-specific generated output
theme_<name>_install  pack_dir active_file   # extra work for an app that cannot read active/
theme_<name>_reload                          # live update running instances
theme_<name>_doctor                          # state the pack cannot describe
```

`foot` has a render hook for its version-specific config layout.
`lazygit` has a render hook that gives the global git `user.name` its own author colour.
`bat` has an install hook that registers the theme in bat's cache.
Every app gets its file written on every apply, so `active/` always describes one pack.
`theme doctor` re-renders the current pack and compares, so an edited pack reads as stale.

Shipped apps: `kitty` `foot` `ghostty` `tmux` `nvim` `pi` `bat` `delta` `lazygit` `waybar`

## Pack convention

```text
packs/<id>/
  colors.json        # source of truth: identity + palette + role mapping
  README.md          # hand-written: provenance and non-obvious mappings
  nvim.lua           # hand-maintained: the one app with no template
```

`colors.json` starts with the identity keys `name`, `appearance`, `family`, `variant`, `priority`.
A directory without one has no identity and does not list or apply.

`palette` holds upstream's named colours verbatim; the role groups map a role onto a palette key.
Templates name only roles, so a palette tweak propagates and a role typo fails the apply.
Writing a pack is `adding-a-pack.md`.

### The role groups

Adopted from `kanagawa.nvim`'s `lua/kanagawa/themes.lua`. No pack has needed a role outside it.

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

`grep -rlE '\{\{(bare\.)?<group>\.' templates/` shows what a group currently drives.

- `bg_m3 → bg_p2` is ordered by contrast with the foreground, not by lightness,
  so templates need no appearance conditionals. Where a theme lacks a shade, steps collapse onto the nearest one.
- `{{dark}}` is the one appearance flag, for delta. It is a string because `paths(scalars)` drops a `false` leaf.
  Foot names its `[colors-dark]` / `[colors-light]` section with `{{appearance}}` instead.
- `apps/foot.sh` reads the installed foot version and selects the legacy layout below 1.26.
  Missing or unparseable versions use the current layout.
  Run `theme reload` after a foot upgrade to regenerate the active config.
- `ui.pmenu` and `ui.float` are omitted as neovim-only. `syn.storage` is the one addition;
  a theme that draws no line gives it the `syn.keyword` value.
- `chrome` is the only group not from upstream. The pack's `README.md` gives the reason for each entry.

### Three levers: family, variant, appearance

| Lever | Examples | Moved by |
|---|---|---|
| `family` | `everforest`, `modus`, `rose-pine` | `theme cycle`, `theme apply <id>` |
| `variant` | `hard`, `tinted`, `wave`, `main` | `theme variant` |
| `appearance` | `light`, `dark` | `theme toggle` |

`variant` is omitted where upstream publishes one rendering per appearance.
The fields are separate because they vary independently: modus is a full grid of variant × appearance.

`theme toggle` takes the same variant at the other appearance, else any family member there.
A one-sided family falls back to the pack last applied on that side, and says so if there is none.

### `priority` orders a family

`priority` is a sort key, not a lever. It orders a family's packs for toggle, variant and `theme list`.
Family is the primary sort key, every pack states a priority, and no two packs of a family share one.
The index refuses a pack set that breaks any of these, so `theme check` and the pre-commit hook fail.
Leave gaps between values.

## State

```text
~/.config/theme/
  current            # pack id
  last-light         # most recently applied light pack
  last-dark          # most recently applied dark pack
  active/            # files apps include or the tool manages
```

The switcher owns `~/.config/theme/**` plus `~/.config/bat/themes/theme-switcher.tmTheme`.
Your app configs include the active files; the switcher never edits them.

## Wiring

Each app reads its file from `~/.config/theme/active/`.
Add one line per app you use:

| App | Config file | Line |
|---|---|---|
| kitty | `kitty.conf` | `include ~/.config/theme/active/kitty.conf` |
| foot | `foot.ini` | `include=~/.config/theme/active/foot.ini` |
| ghostty | `config` | `theme = /home/<user>/.config/theme/active/ghostty.theme` |
| tmux | `tmux.conf` | `source-file -q ~/.config/theme/active/tmux.conf` |
| delta | git config, after `[delta]` | `[include]` with `path = ~/.config/theme/active/delta.gitconfig` |
| bat | `bat/config` | `--theme="theme-switcher"` |
| lazygit | shell profile | `export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,$HOME/.config/theme/active/lazygit.yml"` |
| waybar | `style.css` | `@import url("../theme/active/waybar.css");` |
| pi | `settings.json` | `"themes": ["~/.config/theme/active/pi.json"]` and `"theme": "theme-switcher"` |

Live reload for kitty needs remote control on a per-process socket:

```text
allow_remote_control socket-only
listen_on unix:/tmp/kitty-{kitty_pid}
```

`active/waybar.css` only defines named colours (`@bar-bg`, `@surface`, `@text`, `@muted`, `@accent`, `@warning`, `@critical`, `@border`).
Your `style.css` sets the layout and uses them.

Neovim needs each family's colorscheme plugin:
[rose-pine/neovim](https://github.com/rose-pine/neovim),
[sainnhe/everforest](https://github.com/sainnhe/everforest),
[rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim),
[kepano/flexoki-neovim](https://github.com/kepano/flexoki-neovim) and
[miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim).
Load the active file once the plugins are loaded, for example from `init.lua`:

```lua
local active = (vim.env.XDG_CONFIG_HOME or vim.env.HOME .. "/.config") .. "/theme/active/nvim.lua"
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = vim.schedule_wrap(function()
    if vim.fn.filereadable(active) == 1 then
      local ok, err = pcall(dofile, active)
      if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
    end
  end),
})
```

A running Neovim picks up a new pack with `:luafile ~/.config/theme/active/nvim.lua`.
Bat keeps a static `--theme="theme-switcher"`; an apply replaces that cached theme.
Pi loads `active/pi.json` under the same stable name and watches it.
Foot parses colours at startup and cannot re-read them, so a window keeps the pack it opened with.

`theme doctor` also probes state outside the config files:
bat's cache, git's resolution of `delta.*`, a kitty socket, and `LG_CONFIG_FILE` in the current shell.

## Design notes

- **Match the palette, not each other.** Apps draw from the pack's palette but need not assign roles identically.
- **Packs = data, apps = code.** Theme fidelity is a pack problem; the tool stays generic.
- **Convention over schema.** Fixed filenames per app, one file per pack.
- **Check before write.** Verify the whole pack, stage it, move it in. There is no separate validate step.
- **Reload is best-effort.** Install always succeeds independently of live hooks.

## Later

- More app modules (starship, bottom, yazi); fzf picker UI.
- No `nvim.lua` template: it would need treesitter and semantic-token roles plus `ui.pmenu` and `ui.float`.

## License

The tool is released under the MIT license; see `LICENSE`.

The colour themes belong to their authors.
Each pack's palette and role mapping come from the projects below, under their own licenses.
Each pack's `README.md` names the exact files it draws on.

| Family | Sources | License |
|---|---|---|
| everforest | [sainnhe/everforest](https://github.com/sainnhe/everforest) | MIT |
| flexoki | [kepano/flexoki](https://github.com/kepano/flexoki), [kepano/flexoki-neovim](https://github.com/kepano/flexoki-neovim) | MIT |
| kanagawa | [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) | MIT |
| modus | [protesilaos/modus-themes](https://github.com/protesilaos/modus-themes), [miikanissi/modus-themes.nvim](https://github.com/miikanissi/modus-themes.nvim) | GPL-3.0-or-later, GPL-3.0 |
| rose-pine | [rose-pine/neovim](https://github.com/rose-pine/neovim) | MIT |
