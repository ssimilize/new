# Decor

121 things for the ranch, at least twelve for each world and six for each season, and every one of them does something: when the player runs into it or
taps it, when a small pet comes, and when a giant steps on it. Pets go to them by themselves. How good they have to look: `LOOK.md`.

## What the player sees

A chest with all things as they look; shut worlds show outlines. One tap puts a thing into the hand, a thumb pushes it over the
grass seen from above, it always sits on a free place, `Here!` sets it down. A tap picks up what stands. Nothing is ever lost: what
is put away lies in the chest again. After `Done` the nearest pet runs to the new thing first.

**The shop corner** (47, 43 on every ranch): Hermann, a hermit crab whose shell is a painted caravan, a chest that eats benches, and
a mirror that thinks you look great. A finger on them opens the toy basket (`Toys:Open`), the chest, and the hero's room
(`Hero:Open`, when that is there; until then she only pays a compliment). Walk past and they talk; pets get an apple on the house, or
hide in the chest and are burped out again; when a giant comes, Hermann is closed, until one eye has had a look. Rows in
`content/Decor.Corner`, places in `Config.CORNER`, acts in `Acts/corner.luau`: not for sale, not movable, in no save.

## Rules (`src/shared/Rules.luau`, numbers in `Config.luau`)

| Rule | Numbers |
|---|---|
| Grid | cells of 2 studs, -28 to 28 each way, eight directions |
| Room | a circle for each thing (`size` in content), 0.8 of both circles may not touch; the ranch's own places are kept free |
| Nearest place | `Rules.near(placed, id, x, z, except)`: a finger is never told "no", the thing goes to the nearest free cell |
| Most | 40 on the grass, 20 of one kind |
| Price | hearts, 2 to 12. Hearts of the pets are only counted: what is spent is saved here, no pet ever loses one |
| Open | the things of a world can be bought once that world is open |
| Presents | the first thing of a world when it opens, two when its page is full |
| Seasons | the things of `content/DecorLantern.luau` and `DecorSpring.luau` are found on the road of `Season`, never sold; the chest shows them once she has one |

## Save (version 1)

`{ spent, owned = { [id] = count }, placed = { s1 = { id, x, z, turn } }, seen = { open, pages }, loved = { [line] = food } }`.
`owned` counts all, also what stands. Neighbours see `global.Ranch.plots.p<n>.decor`, the same as `placed`.

## Actions

| Action | Takes | Answers | Refuses |
|---|---|---|---|
| `Buy` | `id, have` (how many the phone knows of) | `count, hearts`; asked twice it buys one | shut world, 20 already, too few hearts |
| `Place` | `id, x, z, turn` | `slot, x, z, turn`; asked twice it places one | nothing in the chest, 40 stand, no room |
| `Move` | `slot, x, z, turn` | the same | no such slot, no room |
| `Away` | `slot` | `slot`, also when it is away already | |
| `Treat` | `line, food` | `taste, first, hearts` | a pet that does not live here |

Event `Gift { ids, why }`: told at home, never over the first minute or in a flight. Topics `Bought Given Placed Loved`. Cues `Played(id, "touch" | "pet" | "giant")`, `Placing(on)`.

## API

```lua
Decor:Hearts(player): number                    Decor:SpendHearts(player, count, why): boolean      -- the wardrobe pays here too
Decor:Give(player, id, count, why): number      Decor:Count(player, id): number      Decor:Placed(player)
-- client
Decor:Open(world?)      the chest               Decor:Arrange(id?)      look down on the grass, with this thing in the hand
```

## How a thing works (client)

| File | What it does |
|---|---|
| `../shared/Acts/<world>.luau` | what each thing does: `{ touch, pet, giant, step, idle, seat ... }`. Pieces of an act: `Acts/Kit.luau` |
| `../shared/World/Piece.luau` | one thing: its parts on springs, runs, throws, sounds, rides |
| `../shared/World/Guest.luau` | whoever plays with it, the player or a pet: rides, is thrown, wears, says |
| `World/Cast.luau` | pets borrowed from `Pets`; giants leap home before they are given back |
| `World/Troupe.luau` | all things of one ranch, and the stage the acts talk to |
| `World/Play.luau` | pets that go to a thing by themselves; a giant now and then |
| `World/Build.luau` | arranging. `../shared/World/Picture.luau`: a thing on a card |

The bar for arranging (`DecorBar`) is built when it is needed for the first time.

A new thing is a row in `content/Decor.luau`, recipes `<world>/decor_*` in `src/shared/Works/<world>.luau`, an act, and its name in
`Text.luau`; then `lune run systems/decor/tools/names`, which writes the list of recipes (`Kit/index.luau`): a phone reads that at
start, and a world's recipes only when it must make one itself. `tests/acts_<world>.spec` plays it as player, pet and giant without being told.
Whatever another system owns may be missing: hats (`Wardrobe`) are left out, pets stay at home without `Pets`.
All pets go home in the same frame when the picture leaves the ranch (`UI.Hud.Now()`), so the seesaw always gets her jumpers.
Things of neighbours are built within 105 studs and dropped beyond 135, 30 of each.

## Triangles (`lune run scripts/kit -- <world>/decor`), at most 60,000 for a world

| World | Triangles | World | Triangles |
|---|---|---|---|
| toon | 59,889 | film | 59,945 |
| jelly | 59,849 | fluff | 59,952 |
| clay | 59,743 | moon | 59,137 |
| plush | 59,923 | lantern (season) | 59,056 |
| foil | 58,804 | spring (season) | 55,850 |
| painted | 55,539 | | |

40 things on the grass cost about 1 ms a frame in the mock on this PC, the engine is several times faster.
