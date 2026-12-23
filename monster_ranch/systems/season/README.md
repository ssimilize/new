# Season: a road of looks

Each flight that lands and each wish is a step. The road has eight stops; at each lies one thing on the free side and one on the second
side: hats for pets, a ball, things for the ranch. What they are and how they must look: `THINGS.md`.

| Rule | How it is kept |
|---|---|
| Nobody misses anything | A season begins on its date and **never ends**. Whoever comes in a year walks the same road and finds the same things |
| No chores | No daily tasks, no streak, no timer. Steps come from what one does anyway |
| No power, no chance | Only looks, and every stop shows what lies there, tried on by an own pet, before a single step |
| One road at a time | Steps go to the road she chose; when it is walked to its end, to the first one that is not |
| The second side is for ever | Opened with the shop's pass (or by a present): everything already passed can be taken at once. Without `Shop` it is not even shown |

| Season | From | Things |
|---|---|---|
| Lantern Nights | the first day | 9 hats, the lantern ball, tree, stove, boats, hammock, dragon parade, lighthouse |
| Sneezy Spring | Sat 6 Mar 2027, 15:00 UTC | 9 hats, the dandelion ball, frog pond, snail, rain cloud, bee post, cherry tree, mole |

## What the player sees

The calendar in the fan. A path of stones from left to right with a thing beside each; the road opens at what waits. A tap on a hat puts it
onto an own pet, anything else stands there large. `Take it!` gives it: a hat is worn at once, a thing for the ranch goes straight into the
hand (`Decor:Arrange`). Something reached during a flight is only said back on the ranch, never over a landing.

## Contract

| | |
|---|---|
| `Take { season, stop, side = "free" or "more" }` -> `{ id }` | asked twice it gives once; refused when not reached, not begun, or on the second side without it |
| `Walk { season }` -> `{ season }` | this road from now on |
| Save, version 1 | `{ now = id, walks = { [id] = { points, more, took = { free1 = true, more1 = true } } } }` |
| Session | `{ open = { id } }`: the seasons that have begun |
| Events | `Reached { season, stop }`, `Opened { season }`; topic `Reached { season, stop }` |
| Server API | `Season:Step(player, count?)`, `Unlock(player, season, why) -> boolean`, `Begun(season)`, `Opened(player, season) -> boolean` |
| Client API | `Season:Open(id?)`, `Take`, `Walk` |

The things are given through `Toys:Give` and `Decor:Give`; they lie in those saves, not here.

## A new season

1. A row in `content/Seasons.luau`: its date is a Saturday 15:00 UTC, its id is the "world" of its things.
2. Hats and a ball in `content/Toys.luau`, things for the ranch in `content/Decor<Name>.luau`, all with 0 hearts: they are found, not bought.
3. Recipes in `systems/toys/src/shared/Works/<id>.luau` and `systems/decor/src/shared/Works/<id>.luau`, then `lune run systems/decor/tools/names`.
4. What the ranch things do: `systems/decor/src/client/Acts/<id>.luau`, and `acts_<id>.spec` that plays them.
5. The names in both `Text.luau`, in Spanish and Portuguese. A box in `content/Shop.luau` with `season = <id>` for the second side.

The first spec of `server` fails when a thing of a road does not exist, is sold somewhere, lies on two roads or on none.

Specs: `server` (steps, once each, both sides, dates, cheats), `road` (568x320, by finger, three languages, bad reception, ten rounds).
Picture: `python tools/shot.py season/season_road --strip 2 --size 568x320`.
