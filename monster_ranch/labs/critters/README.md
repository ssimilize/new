# Lab: pets from the workshop, in the real engine

```sh
python labs/critters/build.py        # -> build/labs/critters.rbxl
```

Open the place in Studio and press Play. Nothing has to be clicked: every form of every line that has a body goes through her day
(looks, walks, runs, leaps, eats, sleeps, is petted, dressed, coated, her own moves, evolves), then five sizes from 20 kg to 100 t
beside the player, then a crowd of 38 on three qualities. The name of what is shown stands at the bottom; the numbers are printed
as `[Lab] ...`. "Allow Mesh / Image APIs" must be on in the Studio security settings.

To see one thing only, set attributes of Workspace before Play: `LabPart` = `clear`, `forms`, `sizes` or `crowd`; `LabLine` = `staticat`; `LabForm` = 1 to 4.

`core/tests/CrittersLab.spec.luau` plays the same round without Studio.

## What only this can tell

| Question | Where | Good | If not |
|---|---|---|---|
| Which way leads to a picture one can see through (gel, hair cards, part fuzz)? | `LabPart` = `clear`, the first 12 seconds: seven discs before a striped wall | the stripes show through a disc with a green label, on 1, 4, 5 or 7. The three marked STUDIO ONLY do not count: baked pictures in a surface do not work in live games (engine-facts) | none of the four: solid parts, or clear `ForceField` parts as petkit/looks/jelly does. If only a live one works: one picture per form, shared by all clones, kept as long as they live (256 = about 1.7 MB with relief and shine) |
| Does a bake made on the **client** keep the bones? (on the server it does, measured 23 Dec) | `bake keeps bones: true`, `live meshes: 0` | she moves, no live mesh | she still moves: up to 8 live meshes; tell lane pets-in-game, more pets then need stiff copies |
| How long until she is there? | `light copy after`, `full after` | under 1 s and 3 s | raise `SLICE` in `Critters/Meshes.luau` |
| Does loading hitch? | `slowest frame` in the same line | under 40 ms | one bake a frame: `AT_ONCE` in `Meshes.luau` to 1 |
| Does evolution hitch? | `slowest frame while she evolved` | under 40 ms | drawings are made one by one in `Sparks.luau`: spread them further |
| What does the crowd cost? | `crowd of 38 ...: pets alone` | under 4 ms on this PC at quality 3 | `PUPPETS` in `Critters/init.luau` |
| Colours | lightning of the mega, drawn effects | as in `build/shots/critters_sizes`, `critters_puppet_own` | `packages/Craft/Glow.luau` |
| Seams, outline, eyes | every form near | no skin through eyes or mouth, no holes | tell the workshop's lane |
