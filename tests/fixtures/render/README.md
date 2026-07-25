# render fixtures

One pack and one template, for asserting what the renderer actually emits. The rest
of the suite renders a pack and compares it against another render of the same pack,
which agrees with itself whatever a role resolves to; these two files are where the
values are written down.

`colors.json` is a pack cut to the shapes `lib/render.sh` handles, each of which
occurs in a real pack or a real template:

| shape | where it is real |
|---|---|
| a role naming a palette key | every role in every pack |
| a `#` literal role value | `kanagawa-*`'s `chrome.url`, `rose-pine`'s four `diff` washes |
| a `"none"` role value | `kanagawa-*`'s `syn.variable` |
| `term` as an array | every pack; the renderer's array branch exists only for it |
| `upstream` metadata | every pack, though no shipped template names it |

`palette.claimed_by_nobody` is claimed by no role. A palette is as complete as
upstream's namespace rather than the subset a pack's roles reach, so unclaimed
colours are the normal case, and `{{palette.claimed_by_nobody}}` in the template
covers naming one directly.

`probe.tpl` names every one of those, plus `bare.ui.fg` for the `#`-stripped form
and `{{ui.bg}}` twice, since substitution is a split and join that has to survive a
repeated key. Palette hexes are lowercase, which is what the packs commit, so a
renderer that changed the case of a value would fail the comparison.

Appearance is not a second fixture: the light render is `colors.json` with `jq`
moving that one field, which is the point being asserted. `{{dark}}` is the only
thing a template gets told about appearance, so nothing else in the output may
move with it.

The failure fixtures are derived in the same way, in `$TMP`: an unknown palette
key, a pack with no `palette`, and a template naming a role the pack does not
define.
