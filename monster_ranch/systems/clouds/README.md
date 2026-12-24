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
| `client/Puff` | one cloud: rolls, squashes, fills from below, is wrung out · `client/Touch` a finger on it |

Tap = bat (or wring out the one she holds), hold = take (or let it float); on a pad or keys the prompt takes and wrings, a jump beside one bats it.

## Decided here

- **The corners of its way are in the row** (`path`), worked out once by the server: both sides follow them, nobody has to bounce alike.
- **She means that cloud.** Whoever bats about towards another one (28 degrees, 330 studs) hits it. Two that meet push each other on.
- **Light only for her who stands still:** she holds it up. Water, blossoms, smoke and a sleeping back also count while she walks.
- What it has drunk stays in it when she walks away. Another weather begins at nothing.
- Of two that fit, the first row of `Skies` counts: in the lake at noon it is a rainbow.
- Two hills: whoever took it first carries it, the other stays within 170 studs.

## See it

`python tools/shot.py clouds/wool --size 568x320 --scale 1 --strip 4` · `lune run scripts/kit sky_`
