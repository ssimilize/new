# Pitch: a video of the real game, cut on the beat

The owner, 24 December 2026: "create a small gameplay pitch video to show games potential". Everything seen is the game itself in Studio: a director
places pets and heroes, flies the camera and runs real flights, awakenings and dream worlds. The band of the game plays the music, and the sounds are
the ones that were heard while filming. Result: `previews/pitch/pitch.mp4` (60 s, 1920 x 1080, 60 pictures a second) and `pitch_share.mp4`, the same at 45 MB for
sending around. Git keeps neither of them.

| File | What it does |
|---|---|
| `build.py <name> [paths]` | the last commit, with the paths given taken from the working tree, plus the director `systems/pitch`: `build/labs/<name>.rbxl` |
| `studio.py <name>`, `--close` | opens it in a Studio of its own and closes only that one |
| `window.py` | puts the window where the picture is exactly 1920 x 1080 |
| `systems/pitch/src/client/Shots.luau` | the shots: who stands where, what they do, the way of the camera |
| `systems/pitch/src/client/init.luau` | the director. In Play, on the client: `workspace:SetAttribute("Pitch", "@story:big,hatch")`; `PitchState` says what goes on |
| `film.py <name> <seconds>` | records the window. A coloured square in the corner tells which shot runs, so its beginning is found to the picture |
| `pick.py <take> <out> <columns> <shot:second> ...` | single pictures of a take on one sheet |
| `still.py <video>`, `still.py <video> sheet <from> <to> <step> <out>` | where the film stands still; a sheet of its pictures |
| `edit.py` | the cut: which second of which take is seen when, words, hits, flashes, music, extra sounds |
| `cut.py [--draft] [--still 1 2.5] [--sounds]` | the film, a quick version, single pictures, or the list of sounds |
| `score.luau`, `mix.py` | band and sounds as two scores (`lune run audio/studio/score pitch`), then both together at -14 LUFS |
| `board.luau` | painted squares to measure the light with (`core/client/Stage/Measure.luau`) |

From nothing to a film:

```sh
python labs/pitch/build.py pitch && python labs/pitch/studio.py pitch      # Studio lease first; press Play; wait for PitchState = "ready"
python labs/pitch/film.py f1 130                                           # and send the orders while it records
python labs/pitch/cut.py --sounds && lune run audio/studio/score pitch && python audio/studio/render.py pitch_music pitch_sounds
python labs/pitch/mix.py 6 -4 && python labs/pitch/cut.py
```

What was learned:

- Fly once before filming: pets, clothes and surfaces are made at first sight. Ask for a quiet PC (`tools/slot.py --quiet 6`), or the picture stands still.
- `hatch` goes directly after `big`, which brings the egg.
- Two takes of one flight can be cut at any gate: the way is the same to the hundredth of a second.
- The player's name never shows: the sign over the gate says "My Ranch".
- Filming found faults no test had seen: washed-out light, a block in the awakenings, a grey wall in place of the rainbow, a PC that forgot the worlds
  it had flown through. They are mended in the game, not in the film.
