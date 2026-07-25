# grid fixtures

Identity-only packs: `name`, `appearance`, `family`, `variant`, `priority` and nothing
else. The family, sibling and ring functions read the pack index, and the index reads
only these five fields. A palette or app files here would be scenery.

Each pack exists for one shape of the family/variant/appearance grid:

| id | covers |
|---|---|
| `fx-ever-dark`, `fx-ever-light` | a family publishing the same variant at both appearances |
| `fx-ever-dark-med`, `fx-ever-dark-soft` | three variants at one appearance, so the ring has somewhere to wrap |
| `fx-rp`, `fx-rp-dawn` | the ragged case: the light rendering is a *different* variant |
| `fx-solo-dark` | a family with no counterpart at the other appearance |
| `fx-orphan` | no `family` field, so the pack is its own family |
| `fx-modus-l`, `fx-modus-l-tinted` | an empty variant beside a named one in the same family |
| `fx-pri-a`, `fx-pri-b`, `fx-pri-light` | two packs at one appearance, so the sibling lookup has to choose |

The `fx-pri-*` family is the one place `priority` changes an answer. `fx-pri-b` sorts
after `fx-pri-a` by id and ahead of it by priority, so a test that reads `fx-pri-b`
proves the ordering came from the field and not from the alphabet.

It is also the family whose numbers straddle the light/dark line: `fx-pri-light`'s
priority falls between those of the two dark packs. `theme list` sorts on family and
priority with appearance not a key, so only an interleaved listing passes, and a
regression that reintroduced appearance as a sort key would fail there.

Every family here numbers with gaps, as the real packs do. Every pack carries a
priority, including the two that are alone in their family: the field is required of all
of them and has no default. A pack set that omits a priority, makes it a string, or gives
one family two packs at the same value is refused by the index, which is loud and
immediate and so has no fixture here.

Ids are prefixed `fx-` and deliberately unlike the real pack ids, so a test pointed at
the wrong `packs/` directory fails loudly rather than accidentally passing.
