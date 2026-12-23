# Milestones

90 proud moments. A player sees them as things on the ranch, across the front corner of the plot, behind the jar: nine cups on a shelf, eight pictures of first times over them, a pennant for each world that is open, and a post that measures the heaviest pet in her true size. The book behind it (a touch on the shelf, or More) has the numbers.

## Rules
| Rule | Numbers |
|---|---|
| Families | 9, each with 1 to 5 ladders; a ladder counts one thing (`stat`), each of its steps is a medal: `src/shared/Medals.luau` |
| Metal of a medal | first step bronze, last step a star, between them silver and gold; ladders of one or two steps end in gold |
| Cup of a family | bronze from the first medal, silver from 35%, gold from 70%, a star when all are there |
| What a medal gives | the thing on the ranch, nothing else: no stars, no strength, nothing to collect, nothing that runs out |
| Kept | a medal stays, also when the number falls again (a pet goes to the stars) |
| Old saves | what other systems know (height, weight, pets, eggs, pages) is read from them, so it counts from the first day; flights, rings and so on count from the day this system is in |
| Surprises | while an egg waits to be opened nothing about pets and eggs is looked at |
| Opening | Big Mama's flight counts its stars, not as a flight of the player |
| Codes | `src/server/Codes.luau`, on the server only; once in the life of a ranch; spaces, signs and small letters do not matter; not used up when the system that gives the present is missing |
| Roblox badges | `Config.BADGES_ON = false`; put ids into `Config.BADGES` (`kg3` = third step of `kg`), then turn it on |

## Files
| File | Holds |
|---|---|
| `src/shared/Medals.luau` | all families, ladders, steps; `FIRSTS` = what hangs on the wall. **Extension point: a row, or a step at the end** |
| `src/shared/Rules.luau` | steps reached, metals, cups, what a code looks like |
| `src/shared/Kit.luau` | shelf, nine cups, frame, pennant, post, mark (22,800 triangles together) |
| `src/server/init.luau` | hears the topics, looks once a second at whoever had something happen, codes, badges, `Milestones:Count(player)` |
| `src/server/Codes.luau` | **Extension point: a code is a row** `{ system, id, from, to }`; the system needs `Give(player, id, count, why)` (Decor has it, Wardrobe will) |
| `src/client/Shelf.luau` | the things; also for neighbours (cups only), from `global.Ranch.plots.p<n>.cups` |
| `src/client/init.luau` | when something new may be shown: at home, no page open, no flight, no egg, the opening over, 1.6 s of calm |
| `src/client/Screens/Book.luau` | nine families, a family, codes |

## Look at it
```sh
python tools/shot.py milestones_shelf --size 568x320 --strip 4
lune run scripts/test -- milestones
```
