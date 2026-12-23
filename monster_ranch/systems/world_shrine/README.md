# Blossom Shrine

The first dream (`content/Dreams.luau`, rules in `design/DREAMS.md`): a feast at dusk in the sky. A floor of the tower wears it for a day;
stars, heights and hazards stay the floor's own. No server and no contract: `src/client/Place.luau` goes to the Stack like any world pack.

| File | Holds |
|---|---|
| `src/shared/Kit/items.luau` | star of folded gold, ring (a round gate), glow ring of blossoms, hazard (a cross old lantern), `drum_small` (to bounce off), nest, cell |
| `src/shared/Kit/gates.luau`, `tower.luau`, `land.luau`, `folk.luau`, `fox.luau` | red gate; storeys, windows, stair, blossom branch; ponds, islands, paws, moon, torn drum; cat, foxlet, drummer, carps, crane; the great fox in pieces |
| `src/shared/Feast.luau` | colours and small parts: blossom, paw, rope, lantern, eyes, zigzag paper |
| `src/shared/Skin.luau` | one smooth skin over balls and limbs (faces, paws); `Skin.matte` makes large things dull |
| `src/shared/Ribbon.luau`, `Fox.luau` | how the pieces of the fox lie along a curve; her head |
| `src/client/Place.luau` | tower, near and far islands, carps on the wind, the storm of petals that flies with the lens |
| `src/client/Ceiling.luau` | the floor: two rings of lotus ponds, koi half in the air; the pond on the way sags, a catfish wakes in it |
| `src/client/Moments.luau` | gates (0.24), drum (0.53), fox (0.84), paws on the dive |

What one tells friends: "I flew through a fox as long as a train, and she looked at me."

Numbers: 313 parts in full (limit 320), 59,991 triangles (limit 60,000), 2.5 s on the way up. **Both are full**: whoever adds something takes something away.
Specs: `tests/client.spec.luau` (budget, every moment once, petals only inside, gone without a trace), `tests/way.spec.luau` (22 free studs from every
ranch, in every frame), `tests/sight.spec.luau` (nothing fills the picture right before the lens). `tests/Dressed.luau` puts the dream on a floor.
Pictures: `world_shrine/climb` and `/dive` (WHAT = one view), `/poster`, and sheets `/land`, `/tower`, `/folk`, `/fox`, `/ring`, `/gallery`.

## What looked expensive

- **One tunnel.** Seven gates, 34 studs apart, each with its own drum: the simplest thing here, and the picture everybody remembers.
- **The next wonder is already in the picture.** Through the gates one sees the drum, behind the drum the moon of the fox.
- **A light behind her.** The fox was lost on the sky until a golden moon stood behind her; its halves slide apart like a paper door.
- **She looks at the lens.** Her head turns to the flyer every frame, her body runs on. Eyes that follow are worth more than any fur.
- **Dull skins.** `Skin.matte`: on smooth plastic the low sun burns white spots into everything large.
- Petals that fly with the lens and past it (`ride = true` and a wind made of the speed): at 200 studs a second one that hangs in the air is never seen.

## What cost time

- The way goes steeper than the lens looks (52 degrees). What one flies through faces the lens (`facing()`), not the way, and it hangs lower while
  somebody is still far away (`data.low` in the drum), or it stands at the upper edge of the picture where nobody looks.
- The drum tears `OPEN` studs before its middle. Its shell is only the front half, or the lens spends three frames in a red barrel.
- Corners are counted at the rim of a thing, not on it: 28 sides where a disc fills the picture, 12 where it does not.
- `fine` of `Skin.make` is an edge length, `smooth` of a tube a whole number of steps. Mixing them up made the ruff coarser, not finer.
- `Skin.smooth` again after the craft: `Split` puts new vertices in, and their own normals show every facet.
- Red curls of cloud on her flank said the title of a known game to a stranger. Blossoms say only "fox at a feast". The same for one red drum with a
  black swirl: a paw is ours.

- White in the shade of an evening is dust. The palms of the paws are painted a breath of pink towards the rim, and they stay clean.
- A second stranger said "a fox festival in the sky at dusk" from the poster of 256 pixels and named no title for it.

## Decided

Only the costume changes, never the rules of the floor. The dream is worn on floor 2 or 3 and on the highest open one, never on the first.
Texts: "BOOM!" (the sound word of a Japanese drum made two strangers name one particular game), "HELLO, LITTLE ONE.", "PAWS UP!" (`src/shared/Text.luau`, Spanish and Portuguese with them).

**Flashes:** at most three a second, none with reduced motion (`Calm` in `Ceiling`): spec `flash`.
