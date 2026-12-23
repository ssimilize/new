# Film City

World 7: an old black-and-white cartoon that somebody has wound up again. Everything is ink and paper; only the player, the
pets and the stars have a colour. Built after `systems/world_toon/README.md`; no server, no contract.

| File | Holds |
|---|---|
| `src/shared/Cel.luau` | the drawing style: greys, pie eyes, rubber hoses, gloves, shoes; `Cel.AIR`, the light that keeps colours |
| `src/shared/Kit/items.luau` | star, ring, glow, skip (hazard: a torn frame), nest, weather cell |
| `src/shared/Kit/tower.luau`, `land.luau` | four houses that dance on each other's heads; tins, torn-off street, skyline, reels, moon |
| `src/shared/Kit/props.luau`, `folk.luau`, `moments.luau` | things on the islands; seven inhabitants; what the moments need |
| `src/shared/Text.luau` | the title cards in Spanish and Portuguese |
| `src/client/Place.luau` | tower, islands, skyline, silhouette, the rule of the world |
| `src/client/Ceiling.luau` | its floor, the ceiling of the Painted Forest: 21 reels and sleeping moons that open their eyes |
| `src/client/Moments.luau` | six moments, a flight meets three |
| `core/client/Stage/Sky/Painters/film.luau` | the painted sky: countdown leader, search lights, theatre curtain |

**Moments**, one of each pair, picked by the seed of the flight (`Moments.Pick`; by its height while the way has no `Seed`; `Moments.Force = 1 or 2` in specs and scenes):
at 0.22 the piano that falls on the flyer mouth first, or two clapperboards that bite; at 0.5 the train that chases its own
smoke, or ten applauding gloves; at 0.78 the iris that closes on the flyer, or the projector whose light finds them.
Each has a title card.

**Rule: the film skips.** All movement has twelve drawings a second. Every eight beats the lamp blinks. A torn frame
(`Flight.Hit` with hazard `skip`) holds the picture for 0.09 s, burns it bright and rips: `Place.Bump()`.

**Colour**: the look `film` takes all colour away. While the camera is between floor and ceiling, `Place.Step` pushes `Cel.AIR`,
which gives it back; the props are grey by themselves. The world below keeps its colours when seen from here on the dive.

Numbers: 47 recipes, just under 60,000 triangles (the limit: a new prop must be paid for), at most 320 parts, 12 as a silhouette.
Specs: `tests/client.spec.luau` (budget, moons, colour, skip, ten rounds without a leak), `tests/way.spec.luau` (22 free studs from
every ranch and through all six moments, slow and fast). Scenes: `items`, `gallery`, `climb`, `climb_b` (the other moments), `dive`.

Black shows a little blue from below in the snapshot viewer, because it lights with a plain blue sky; in Roblox the painted
sky does it. To be checked in Studio.
