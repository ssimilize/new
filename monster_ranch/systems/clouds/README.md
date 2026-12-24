# Clouds: the weather is hers

A monster as big as a hill reaches the clouds, and they are her balls of wool. She bats them, takes one between her paws, soaks it in
the lake, the low sun, the smoke of a camp, and wrings it out: four minutes of that weather for the whole land. Page: `design/wild/CLOUDS.md`.

| File | What |
|---|---|
| `content/Skies` | what a cloud can be soaked in, one row a weather; the field of blossoms of each land; what each Hill rains after its gong |
| `shared/Config` | all numbers |
| `shared/Sky` | where a cloud is, what it drinks here, who runs into whom: pure, the same on both sides |
| `shared/Kit/clouds` | three storeys and three faces; the storeys are white and get their colour here (`client/Puff`) |
| `server` | who may touch one, drinking, wringing, `Clouds:Rain`: the one door to a made weather |
| `shared/Laws`, `server/Laws`, `client/Glass` | the laws of rainbow and prism, below |
| `client/Ears` | the two ears of way 30 and the shadow with four feet |
| `client/Puff` | one cloud: rolls, squashes, fills from below, is wrung out · `client/Touch` a finger on it |

Tap = bat (or wring out the one she holds), hold = take (or let it float); on a pad or keys the prompt takes and wrings, a jump beside one bats it.

## Decided here

- **The corners of its way are in the row** (`path`), worked out once by the server: both sides follow them, nobody has to bounce alike.
- **She means that cloud.** Whoever bats about towards another one (28 degrees, 330 studs) hits it. Two that meet push each other on.
- **Light only for her who stands still:** she holds it up. Water, blossoms, smoke and a sleeping back also count while she walks.
- What it has drunk stays in it when she walks away. Another weather begins at nothing.
- Of two that fit, the first row of `Skies` counts: in the lake at noon it is a rainbow.
- Two hills: whoever took it first carries it, the other stays within 170 studs.

## A weather is a law (`NUMBERS.md` 21.2)

| weather | what it changes in the land | where |
|---|---|---|
| comet | two lights more for everybody in the land (`Big:Shine`) | here |
| rainbow | every water is a bath in another stuff, never her own; the same as long as she stays in it (`Mount:Dip`) | here |
| prism | the body she leaves stays for ten seconds, made of glass: a floor on its back, and `Clouds:Glass(x, z, reach)` for whoever weighs or counts. Whoever shrinks in the water is thrown up onto it: a bridge | here |
| thunder, ember | tricks one size larger; warm air over lamps, ovens and houses | `powers` |
| frost, aurora | water carries; everything weighs half | `mount` |
| candy | every treat is a favorite treat | `hold` |
| shadow | who wakes at night is out | `wild` |
| golden | crumbs as big as apples, every size sees them, three for one | `crumbs` |

Whoever makes a law says `Clouds:Use(player, coat)` each time it was good for something; the first time is told (`Used`).

## The cloud with two ears (`WAYS.md` 30): for `systems/chords`

Clouds draws it and moves it, chords says when there is one and who jumps out of it. Everything on the server:

```lua
Clouds:Ear("toon") -> id | nil          -- one cloud of this land has two ears from now on, for everybody. One a land: called again it answers
                                        -- the same id. nil: all three are being held, ask again later
Clouds:Ear("toon", false)               -- off again (nobody came, the hour is over)
Clouds:Eared("toon") -> { id, x, y, z, coat | false, full = 0..1, pushed = 0..3, waits, by = player | nil } | nil

Bus "Clouds.Pushed"  player, { land, id, n = 1..3, waits, x, z }     -- batted instead of caught: it giggles and drifts 40 studs on, to x, z.
                                                                      -- waits (the third time): it lies down on a hilltop and stays there
Bus "Clouds.Soaked"  player, { land, id, coat | false, x, z, by = { userId }, under = { userId } }
```

- `Soaked` comes once, when it is wrung out, and the ears are gone with it. x, z = where the puddle is, coat = the look she comes in (false: a
  white one). `under` = everybody who gets one, the wringers included: the whole land under a weather, 90 studs under a mere shower. It comes
  out even while the land still rests from the last weather, so nobody has wrung in vain.
- When you hear `Soaked`, `Clouds.Rain` or `Clouds.Shower` has been published just before it.
- Nothing is saved here: after a restart of the server there is none until you call `Ear`. A stand-in for your spec: those two functions and the two topics.
- Client, only to look at: `Clouds:Eared(land) -> id | nil`, `Clouds:Where(id) -> Vector3`. Which family it is a client never hears from here.

## See it

`python tools/shot.py clouds/wool --size 568x320 --scale 1 --strip 4` · `clouds/eared` (way 30) · `lune run scripts/kit sky_`
