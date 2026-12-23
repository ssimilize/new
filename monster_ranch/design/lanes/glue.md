# Lane `glue`: what lies between the systems

Read `design/lanes/README.md` first (it wins; the section "Since 23 Dec, 13:15Z" too). Model Opus 5.6, effort high.

Nine lanes finished on 23 December and left wishes for each other in `design/lanes/requests/*.md`. The lanes that should answer them are closed. This lane answers them:
small changes in many files, each one seen or heard by a player. **It owns no system.** It works in files whose lane is closed: `systems/{flight,seesaw,pets,together,worlds,companions,shop,
milestones,wardrobe,world_*}` (not `world_shrine`, `world_stage`, `world_kaiju`, `world_comic`), `core/server/Kernel`, `core/client/{Stage,UI}`, `scripts/`.
Files of living lanes stay theirs: `ranch`, `opening` (lane start), `decor`, `toys`, `seasons` (props), `eggs`, `hero*`, `packages/Wear`, `packages/craft` and `Kit` (surfaces), `Critters` bodies (pet lanes make them,
the code is free). `yard who` first, one line by `yard msg` when you need something there.

## How to work

- **First look whether it is done.** Many lines are answered already ("Done by effects ..."), some without a note. Search the code, then write `done`, `open` or `not worth it: why` behind every request, in the file itself. Half an hour, then you know what is left.
- One wish, one commit, with its spec or its picture. Nothing here is worth a rebuild; when an answer needs more than an hour, write it down for the lead instead.
- The PC is full: run only the specs of the system you touched (`python tools/slot.py test lune run scripts/test -- <words> --jobs 3`), never the whole suite; the lead runs that.

## In this order

1. **The first view on a small phone (568 x 320).** The goal board of the seesaw, the feather sign of the flight seat and the height sign lie over each other and cover the player on the pad (`requests/ranch.md` 3, `requests/start.md` 4).
   At this size only the nearest sign is wide, the others are a round picture. This is in every first minute of every child with a phone.
2. **A lost answer** (`requests/start.md` 2): `core/server/Kernel` loses the state patches together with the answer they travel with; the client stays behind until the next change. Send them again when the client asks. A spec with a lossy line for every order of loss.
3. **Silent moments** (`requests/sound.md`, about forty): every sound exists already, only the call is missing. Take them in the order in which a player meets them in the first hour. The crew's voices in the flight first (`Act:Do`). A sound that comes more than
   three times a second is too much. Listen to nothing you cannot hear: check loudness and time in the log of `Stage.Sound`, and keep the rules of `core/client/Stage/README.md`.
4. **A launch of many** (`requests/effects.md`): `Stage.Moment("together", middle of the square)` once instead of one bang for each; `kg = <all who jump>` for the bang of the seesaw (20 kg drops like a sock, from 50 t on the ground cracks).
   And **everything small hops when a giant lands**: `Stage.Ground:Add` for what stands around in the worlds and at the plaza; tell ranch and props the one line for theirs.
5. **A wall in front of the eyes** (`requests/worlds-b.md` 3): in jelly, foil, painted, film, fluff and moon a single thing fills the picture for 0.3 to 1.4 s when one enters. Measure again with the sight spec of `world_clay` (copy it once, for all worlds, into
   `systems/worlds/tests`), then open what is still closed, as Clay and Plush did.
6. **A record is a record** (`requests/start.md` 1): "NEW RECORD!" is shouted in flights that open nothing (Big Mama's throw). And "best of today" beside it: new thumbs see no new record in 37 of 91 flights.
7. **Smaller:** `toon/plaza_pad` 2,668 of 2,500 triangles (`systems/together/src/shared/Kit.luau`); greenish smoke at the seesaw (`requests/ranch.md` 5); the burning yellow block in the jar (`ranch.md` 9); `Critters.Portrait` up to 95 ms in one frame
   (`eggs.md` 4: keep the camera of a line, form and outfit once it is measured); `UI/Touch` looks at far things every fourth frame (`ranch.md` 4); a walking pet is not at home too (`together.md` 6, lane ranch); `more.quiet` and `more.nest`
   for lane start (`start.md`, the hero's first shot); `scripts/kit` counts each system for itself (`worlds-c.md` 2); `Wardrobe:Give` on the server (`start.md` 6); the light push that is released in its own frame (`worlds-c.md` 5).
8. **Promised helpers:** `UI.Hud:Aside(id, on)`, `UI.Field`, `c:Costs(seconds)`: only if somebody uses a stand-in today; replace the stand-ins in the same commit.
9. **The sentence of the pillar `sky`** in the design says a flight takes 45 to 65 s; in the first hour it takes about 35 s, and that is right: correct the sentence.

## Done

Every request in the folder has its word (`done`, `open: who`, `not worth it: why`), points 1 to 6 are in the game with a spec or a picture, `status/glue.md` is true, everything is committed. Last message: at most 25 lines in plain words, three pictures to look at first.
