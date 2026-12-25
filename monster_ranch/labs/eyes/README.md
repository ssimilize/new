# Eyes: play the game without knowing it, and without Roblox

The bot of `scripts/evening` knows the way. This is for somebody who does not: he gets a picture, says where his fingers go, time passes only then,
and he gets the next picture. The whole shipping game runs behind it (`content/Release`, set "wild"), the real servers and the real client on a phone.

```sh
python labs/eyes/eyes.py start anna                        # --size 800x450 --seed 1 --minute 5 (a save of the evening bot) --fps 60
python labs/eyes/eyes.py do anna "wait 2; stick 0 -1 1.5; keep tap 620 300"
python labs/eyes/eyes.py start anna --on                   # goes on with a game that the queue has ended
python labs/eyes/eyes.py stop anna
python labs/eyes/eyes.py diary anna                        # for you, never for the player
```

Brief for the player: give him the first three lines and `python labs/eyes/eyes.py --help`, and nothing about the game. He opens each picture with
Read. He must not look into the repository, nor into `build/eyes/<name>/diary.jsonl`.

`eyes.py` parses, waits, draws (the viewer of `tools/snapshot`, kept open by `draw.mjs`), puts the picture together and keeps the diary. `game.luau`
is one long process that holds the world; both talk through `ask.json` and `answer.json` in `build/eyes/<name>/`. It takes one `shot` slot for as
long as it lives, the browser one `draw`. One game at a time: stop it when you are done.

Measured on 24 Dec 2026: a step of 2 to 5 seconds of play takes 9 to 24 s with `SLOT_FAST` (45 to 75 without, the PC was full); one second of play costs
about two of a core at 60 frames, less with `--fps 30`. The process grows to 2.0 to 2.5 GB, so the queue may end it when the PC is full. Every step leaves
`keep.json`: `start <name> --on` goes on from there, as if she had left and come back (she stands where everybody arrives).

What grows: each row of the diary has `memory` (`meter.luau`: live MB after a full collect, instances, connections), and `do <name> "measure 7"`
writes who holds what into `owners-7.json`. The numbers are the mock's, not a phone's.

Two things the mock does otherwise than Roblox, mended here only (`game.luau`): `os.clock` stands still inside a frame, so work done in slices
never ended a slice; and `task.wait()` came back in the same frame, so a loop that waits a frame at a time turned for ever.

## What these pictures cannot show

- **Terrain**: drawn from the same numbers (`Land/Far.tile`), but as a coarse mesh with flat water; no grass blades, no caves of the water's edge.
- **Light, bloom, materials, clouds**: look-alikes (`tools/snapshot/README.md`). Do not judge brightness here.
- **Physics**: none. Whatever the game moves by itself moves; what it leaves to the engine (falling parts, ropes, collisions with parts) stands still.
- **Sound**: only which one was started, not how loud, from where, or whether it fits. Music and loops are not named.
- **Loading, streaming, slow phones, a slow line**: everything is there at once, calls are answered at once, the quality is the best.
- **Roblox itself**: its stick and jump button are rebuilt here (place and size from memory of the default scripts); its bar on top, chat and menu are missing.
- **Avatar**: the block of the mock is hidden. Other players are not there.
- `design/engine-facts.md` has the rest of what the mock does kinder than Roblox.
