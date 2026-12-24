# Film City

World 7: an old black-and-white cartoon that somebody has wound up again. Everything is ink and paper; only the player, the
pets and the stars have a colour. Built after `systems/world_toon/README.md`; no server, no contract.

| File | Holds |
|---|---|
| `src/shared/Cel.luau` | the drawing style: greys, pie eyes, rubber hoses, gloves, shoes; `Cel.AIR`, the light that keeps colours |
| `src/shared/Kit/items.luau` | star, ring, glow, skip (hazard: a torn frame), nest, weather cell |
| `src/shared/Kit/tower.luau` | four houses that dance on each other's heads, their eyes balls with lids; the arm all of them share |
| `src/shared/Kit/floor.luau` | the reel (690 studs), a face: eyes that roll in two of its holes under brows and lashes, the hole that counts is its mouth; the countdown 3 2 1, the strip that runs around it |
| `src/shared/Kit/land.luau` | torn-off street, houses that walk along the horizon |
| `src/shared/Kit/props.luau`, `folk.luau`, `moments.luau` | things on the islands; seven inhabitants; what the moments need |
| `src/shared/Text.luau` | the title cards in Spanish and Portuguese |
| `src/client/Place.luau` | tower (`dance`: who is flown past puts their arms up), streets, walking houses, search lights, silhouette, the rule of the world |
| `src/client/Reel.luau` | its floor: a reel whose hole is turned under the way. In it a leader counts 3, 2, 1 while somebody comes, bursts, and is new after 2.2 s; the eyes in the other holes follow the flyer |
| `src/client/Moments.luau` | six moments, a flight meets three |
| `core/client/Stage/Sky/Painters/film.luau` | the painted sky: a title card around a moon that winks, search lights, and far below a city by night whose towers lean away with lit windows |

**Moments**, one of each pair, picked by the seed of the flight (`Moments.Pick`; by its height while the way has no `Seed`; `Moments.Force = 1 or 2` in specs and scenes):
at 0.22 the piano that falls on the flyer mouth first, or two clapperboards that bite; at 0.5 the train that chases its own
smoke, or ten applauding gloves; at 0.78 the iris that closes on the flyer, or the projector whose light finds them.
Each has a title card.

**Rule: the film skips.** All movement has twelve drawings a second. Every eight beats the lamp blinks. A torn frame
(`Flight.Hit` with hazard `skip`) holds the picture for 0.09 s, burns it bright and rips: `Place.Bump()`.

**Colour**: the look `film` takes all colour away. While the camera is between floor and ceiling, `Place.Step` pushes `Cel.AIR`,
which gives it back; the props are grey by themselves. The world below keeps its colours when seen from here on the dive.

Numbers: 50 recipes, 70,860 triangles (its limit is 72,000: `Recipes.CARVED`), at most 320 parts, 12 as a silhouette, at most
80,000 triangles (45,000 on average over a flight) and twelve large things in one picture (`tests/crowd.spec.luau`).
Specs: `tests/client.spec.luau` (budget, countdown, arms, colour, skip, ten rounds without a leak), `tests/way.spec.luau` (22 free studs from
every ranch and through all six moments, slow and fast). Scenes: `items`, `gallery`, `climb`, `climb_b` (the other moments), `dive`.

Black shows a little blue from below in the snapshot viewer, because it lights with a plain blue sky; in Roblox the painted
sky does it. To be checked in Studio.
