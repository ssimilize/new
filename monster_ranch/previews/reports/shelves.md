# Shelves: what a player is sent at joining

25 December 2026. Rules: `packages/Shelf.luau` (who asks), `core/server/Shelves.luau` (who gives), `core/server/ShelfList.luau` (what), `scripts/lib/shelves.luau` (works out from the files what may go).
Numbers: kB compressed, without Studio (`lune run scripts/weigh -- <place>`). A Roblox client packs differently; the shares are what counts.

| A place built from the same files | Modules | Source | Compiled | Packed |
|---|---|---|---|---|
| without shelves: at joining | 2,714 | 25.5 MB | 30.2 MB | **9.01 MB** |
| with shelves: at joining | 1,550 | 13.5 MB | 14.4 MB | **4.66 MB** |

The goal was 4 MB; what stands in the way is at the end.

- **How much:** `lune run scripts/shelves` lists what stays and why; `scripts/weigh` and `scripts/census` (`script_bytes_joining`) say what is sent at joining.
- **Switched on** only by `play.py --shelves` and `playable.py --shelves`, until scene `shelves` has been seen in the engine. Without the word a place sends all, as before.

## By group

"Read at the start" = modules the client of the open world required while it started (headless, logged by `require`, without the index of recipes,
so all kits count as read). An evening was not logged: the one long run was cut off after the start. Instead `core/tests/ShelfGame.spec` starts the whole client with
everything on its shelves and fails when something is asked for in the first seconds. By hand the same was run for eight seconds.
Sizes in the table are estimates from another packer (zlib x 0.725), good to about 5 %.

| Group | Modules | Source kB | Packed | Read at the start | Sent now |
|---|---|---|---|---|---|
| systems/hero_fx | 203 | 2457 | 963 | 25 | 29 |
| core/client/Critters/Kit | 169 | 2166 | 813 | 250 | 335 |
| systems/world_* (lands, closed ones and the first three) | 201 | 1831 | 638 | 613 | 85 |
| systems/hero_wear | 215 | 1353 | 551 | 24 | 32 |
| core/client | 121 | 1527 | 462 | 460 | 462 |
| core/client/Stage/Sky | 33 | 984 | 438 | 59 | 59 |
| content/pets | 36 | 1491 | 426 | 147 | 115 |
| systems/hero_hair | 167 | 994 | 414 | 34 | 36 |
| systems/decor | 42 | 965 | 371 | 93 | 145 |
| systems/hero_wings | 114 | 722 | 296 | 5 | 7 |
| packages/Wear | 50 | 712 | 254 | 254 | 254 |
| systems/hills | 61 | 650 | 235 | 235 | 133 |
| systems/land | 71 | 618 | 199 | 186 | 199 |
| systems/tasks | 114 | 536 | 179 | 178 | 179 |
| systems/hero_studio | 50 | 508 | 163 | 115 | 162 |
| systems/story | 60 | 487 | 161 | 161 | 161 |
| systems/hud | 66 | 468 | 161 | 99 | 161 |
| systems/home | 51 | 473 | 157 | 156 | 157 |
| systems/mount | 16 | 431 | 142 | 142 | 142 |
| systems/hero | 80 | 359 | 134 | 37 | 43 |
| core/client/Hero/Fur | 38 | 374 | 129 | 7 | 53 |
| systems/ring | 35 | 362 | 119 | 117 | 107 |
| systems/folk | 35 | 254 | 83 | 82 | 83 |
| systems/work | 26 | 246 | 82 | 78 | 82 |
| systems/toys | 17 | 190 | 74 | 11 | 7 |
| systems/dreams | 29 | 187 | 61 | 60 | 61 |

## What is where

- **When somebody first wants it:** 601 pieces of the wardrobe and what they are sewn with; 21 painters of the sky; the kits of 21 closed worlds.
- **By itself from the fifth second on, one every 0.05 s** (or at once when wanted): 26 monster lines (moves, bones, where a rider sits), the kits of Plush and
  Jelly, six of the nine giants and the insides of all, workplaces, ring, night.
- **Sent as before:** everything a sent module requires at its top, Toon Meadows, ten monster lines that are met at the start, what a newcomer wears.

## What is still in the way of 4 MB

1. `packages/Wear` (254), `systems/land` (199), `tasks` (179), `home` (157), `story` (161), `hud` (161), `hero_studio` (162): code that `init.luau` requires at its top. Each could require its
   later parts through `Shelf.load` in the function that opens them: Studio's screens, the 26 kinds of `tasks/src/client/Kinds`, the insides of `home`.
2. `mount/src/shared/Shapes.luau`: 231 kB of numbers in one file for all lines; one file for each line would go with the line.
3. `decor/src/shared/Acts` (nine files, read by name in `World/Troupe`) and `hud/src/shared/Outlines` (36 files, `Kit.Outline` has a paw to stand for one that is missing).
4. Texts: three languages for everybody (113); one of them is needed.

## Only the engine can show

`python labs/play/play.py --shelves`, scene `shelves`, one client, 60 seconds; then the same without the word.
Memory of a module nobody has required; seconds until one piece, one sky, one monster and 200 pieces are there; whether a module that arrives in the PlayerGui and is
moved by the client to its old folder can be required and stays there.
