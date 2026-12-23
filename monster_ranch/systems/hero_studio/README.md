# Hero studio

Where a player makes, collects and shows their own hero. Looks only: no piece changes weight, height, stars or luck.
Gulp, a hungry wardrobe, eats what one takes off and spits out what one wants.

## What there is

| Part | File |
|---|---|
| Pieces: every `systems/hero*/src/shared/Wear/<slot>/<id>.luau` is one, found by itself; a broken file is left out with a warning | `shared/Rows` |
| Slots, pages, sets | `shared/Slots`, `shared/Sets` |
| The look as data and as a code to share; `Look.dress` makes what `Hero.New` takes | `shared/Look`, `shared/Numbers`, `shared/Colours` |
| Owning, prices, parcels, wishes (pure rules) and their numbers | `shared/Rules`, `shared/Config` |
| Actions, saving, `Give`, `Has`, `Code`; the row of the stage | `server/init`, `server/Show` |
| The place behind the screen and the living wardrobe | `client/Room`, `client/Gulp` |
| Photos of pieces on one's own hero, on clothes lines | `client/Portrait`, `client/Photo`, `client/Line` |
| Studio, first visit ("Who are you?"), unpacking a parcel | `client/Screens/` |
| Parcel in the flight, button on the ranch, stage on the plaza | `client/Sky`, `client/Hud`, `client/Show` |

## How pieces are found

- Parcels in flights 2, 5, 10, 17 and 26, then two a day; up to six wait for somebody who was away. Never by chance, never
  a duplicate: the wish first, then the set nearest to whole. The piece that makes a set whole waits for ten parcels if
  others can fly (`Config.WHOLE`).
- Hearts of the ranch, a finished set, every tenth piece found (a pose; what everybody has from the start does not count), and `HeroStudio:Give(player, path, why)`.
- Everything can be tried on. What is only borrowed is not saved.

## A new piece

1. Put the file into `Wear/<slot>/`. It is in the studio, the book and the parcels.
2. `lune run systems/hero_studio/tools/numbers` gives it a number, so that codes stay short. Without one it still works.
3. `lune run systems/hero_studio/tools/words` prints names without Spanish or Portuguese; they go into `shared/Text`.
4. `client_pages`, `client_pages2` and `client_pages3` tap every piece in the studio.

## Proofs

`lune run systems/hero_studio/tools/pace -- hour` and `-- week` play the real servers.

**The stage on the plaza.** Who stands up there is filmed from close and low in a slow half circle; on the screen are only "Step down" and the
hearts. A heart flies from the hand that gave it (`stage.from`). The awakening comes by itself, at the start and with a heart. The button or five
studs of walking end it, and the camera, the HUD and the character come back.

**Photos.** Until one is drawn its card shows a head in the shade. `Portrait` keeps the last 40; `Portrait.ahead(list)` makes what will be asked next
(the first visit does so for every answer one may give, and `HeroStudio:Ready()` for its first question). She always wears a top and trousers.

Specs: `look server show sets` (`sets` compares names and ideas with design/hero/sets.json), and `client_first wear hangers pages pages2 pages3 parcel photos fit sky show rounds words story`.
Scenes: `python tools/shot.py hero_studio/studio_tour --size 568x320 --strip 2` (also `_first _unpack _show _hair _sets`).

## Not done

- Finish and pattern of a piece cannot be chosen: `packages/Wear` has no such choice for a look yet.
- A portrait costs about 0.35 s of work on this PC, nearly all of it her hair, and half of that is one piece (`Wear.dress`) that lets no frame pass.
  Painting it smaller saves nothing (128 instead of 256 pixels: the same). So the portraits are made ahead, not smaller.
- Aura, trail and steps are played in the studio and on the stage (aura), not yet while walking or flying: lane hero.
