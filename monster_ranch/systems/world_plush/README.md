# Plush Hills

The fourth world: everything was sewn by somebody who meant well, and the ground is a bed. A pack like Toon Meadows
(`systems/world_toon/README.md` says how packs work); no server, no contract.

| File | Holds |
|---|---|
| `src/shared/Plush.luau` | button eyes, sewn mouths, whole faces, cushions, pompoms, threads; helper of all recipes |
| `src/shared/Kit/items.luau` | star, ring, glow, yarn (hazard), nest, weather cell |
| `src/shared/Kit/tower.luau` | 100 studs of cushions, its three faces, the knitting with the cat, the needles |
| `src/shared/Kit/land.luau` | the quilt, its zip, islands that are hats and stools, hills, sun, lamp, tree, spool |
| `src/shared/Kit/folk.luau` | sheep, bunny, elephant, pincushion, owl, caterpillar, whale, octopus, mouse, moth, duck |
| `src/shared/Kit/moments.luau` | needle and thread, bear, washing machine, she who sleeps, mobile, the thing in the dark, cat and paw |
| `src/client/Quilt.luau` | the ground: it breathes, the zip opens at the bang, feet below, a face above |
| `src/client/Place.luau` | tower, islands, sheep, silhouette, item names |
| `src/client/Moments.luau` | three acts of two moments each, see below |
| `src/client/Tangle.luau` | a ball of yarn that hit the flyer leaves its thread on the glass for two seconds |

## What makes it different

- **The ground is somebody's blanket.** From below one sees two enormous feet that itch. From above, on the dive, her face:
  she sleeps, breathes, and wakes up for whoever falls home. The quilt goes up and down with her lungs.
- **The zip.** A mouse pulls it as the flyer comes nearer; at the bang both halves fly aside, stuffing and stars come out.
- **The rule of the world: yarn catches.** Seen and heard: its thread hangs on the glass, is pulled tight and jumps off with a
  twang. For the hand: for a second the hand is followed only half, as the bible says, because a thread holds the flyer to
  the spot where he was hit; whoever steers 8 studs away snaps it sooner. That
  half needs a hook in the flight: `design/lanes/requests/worlds-b.md`.

## Moments

A flight meets three; its height picks one of each pair (`Moments.Pick`, `Moments.Force = 1 or 2` in specs and scenes).

| Act | First | Second |
|---|---|---|
| 0.3 | **The needle** sews the way ahead, one flies through the spiral of its thread | **The mobile**: a hoop with eight sleepy stars that fly up like a skirt |
| 0.57 | **The bear** catches the flyer in both arms | **Something in the dark** comes closer, then somebody finds the switch: a bunny |
| 0.84 | **The washing machine**: in at the door, through the drum, out clean | **The cat** bats a ball of yarn around the way |

## Numbers

55 recipes with about 69,000 triangles (limit 72,000: `Recipes.CARVED`), at most 80,000 of them (45,000 on average over a flight) and twelve large things in one picture (`tests/crowd.spec.luau`);
at most 320 parts in full, 12 as a silhouette.

## Traps

- **The picture stands still for one second in the floor** (`HOLD` in systems/worlds, first visit): a floor that is closed then is a wall
  before the lens. The zip flies open `SOON` = 0.6 s before the flyer is there, not at the bang. `tests/sight.spec.luau` flies with the flight's own camera, up
  and down, and fails when something nearer than 45 studs fills more than 40 % of the picture for longer than 0.25 s.
- A face is a recipe of its own (`Plush.mask`) wherever one body has several moods: two bears would be 2,600 triangles more.
- A cushion is `Shape.ball(size, detail, square)`: 3 = cushion, 4.5 = patch of a quilt.
- Stitches along a seam between two patches must be taller than the patches, or the valley swallows them.
- The bear leans over the way by 33 degrees: upright he shows a climber only his feet and chin. If you change `CHEST`, `LEAN`
  or `ARMS` run `tests/way.spec.luau`: it measures every corner of the meshes at three speeds.

Pictures: `python tools/shot.py world_plush/climb --strip 4 --size 1136x640`, `world_plush/more` (the second of each pair), `world_plush/foot` (from its foot, from above), `world_plush/breath` (the second at the floor), `world_plush/dive`, `world_plush/gallery`, `world_plush/items`.
