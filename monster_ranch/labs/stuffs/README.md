# Nine stuffs on any finished monster

Question: can a recipe turn a finished body into ink, jelly, clay, plush, foil, paint, film, fluff or moon on the player's
device, with no new model and no upload? Yes, on this PC. Memory and frame rate on a phone are not measured yet.

The game's copy is `core/client/Critters/Stuffs/` (lane stuff). This folder is the lab: change here, look, then carry over.

## Pictures (`shots/`, Studio, order ink jelly clay plush foil paint film fluff moon)
- `one_cat_nine_stuffs.jpg`, `three_families.jpg`, `four_bodies.jpg` (baby, teen, adult, mega): the final recipe
- `jump.jpg`: crouch and flight, two frozen moments (moon is cut off at the right edge)
- `before_after_jelly.jpg`: finished body beside its jelly
- `six_families.jpg`: lodebug, mochibun, wyrmlet, silklet, cindlet, orbiton. Taken BEFORE the last change of clay (darker,
  terracotta) and plush (paler, bigger stitches); in the final recipe those two are further apart than here

## What works
- All nine on 9 families (adult), and on all four bodies of Staticat, with no line per family. No skin over eyes or mouth seen.
- Shrunk to about 55 pixels of height: ink, jelly, film, fluff and moon read at once. Clay and plush read by colour.
- In a jump the added pieces (stitches, tufts, drips, ink hull) stay on the body.

## What does not, or only half
- Foil is the weakest: a shiny balloon near, only "a bit glossy" far away. Its float helps, its material does not.
- Paint far away looks like a wild coat. It also loses part of the family's markings.
- Ink on nearly black bodies (wyrmlet) partly loses its line.
- Clay shows patches of the belly picture on gravitoad. Neon parts stay cyan in all but film (Staticat mega).
- Ripples in the clay of Staticat's legs look like wood grain when close.
- Not possible yet: families without a packed workshop body (pebblet, mudpuff, castlet, scarabit, floelet when this was made).
- Motion was judged from frozen frames, not from a film or in play. Jelly's wobble hardly shows in them.

## Cost, adult Staticat, this PC, Studio in Edit mode
| stuff | parts | triangles | work to make | richest adult seen |
|---|---|---|---|---|
| native | 3 | not counted | - | - |
| ink | 3 | 15,601 | 0.8 s | 37,790 (cindlet) |
| jelly | 5 | 16,202 | 0.7 s | 46,117 (cindlet) |
| clay | 3 | 8,906 | 1.8 s | 19,805 (cindlet) |
| plush | 3 | 11,258 | 1.6 s | 25,452 (lodebug) |
| foil | 3 | 10,694 | 1.5 s | 22,176 (lodebug) |
| paint | 3 | 9,930 | 1.9 s | 21,580 (lodebug) |
| film | 3 | 15,601 | 1.7 s | 37,790 (cindlet) |
| fluff | 3 | 19,386 | 0.6 s | 30,300 (cindlet) |
| moon | 3 | 8,906 | 1.4 s | 19,805 (cindlet) |

- Script a frame, nine bodies together: native 1.45 ms, jelly 1.42, the other eight 1.05 to 1.25. So no stuff costs script time
  worth naming. The engine's own render numbers did not tell them apart either (GPU about 1 ms for the whole view).
- Memory, computed and not measured: picture 1024 x 1024 about 5.6 MB a body (film 3 x 512 x 512, 4.2 MB), mesh about 90
  bytes a triangle. Same family + body + stuff is made once and shared.
- Far copy: 512 x 512, about 1.4 MB, 3,000 to 8,000 triangles, there in 0.8 to 1.7 s at 3 ms a frame. Near copy: 2.6 to 12.5 s.
- While making: usual slowest frames 20 to 60 ms, some 100 to 140. Stalls of 0.4 to 3.4 s were seen on a full PC, also while
  nothing of this ran; the cause is open. Studio itself grew to over 6 GB in long lab stays: reopen it between series.

## A tenth stuff
1. Add its name to `Stuffs.List` and a row `Of.<name>` in `Stuffs.luau`. The head of that file lists every field.
2. Start with `tint` and `look`. Add `height` (dents, bumps), `shade` (light painted in), `add` (small pieces) as needed.
3. It must differ from its neighbours in outline or brightness, not only in surface: surface is gone at ten steps.
4. Look at Staticat, a dark body (wyrmlet) and a smooth one (gravitoad), then shrink the picture to 55 pixels.

## Run
    STUFF_ARGS="staticat,3,,ink+jelly" STUFF_OUT=name python labs/stuffs/shot.py nine     # without Studio
    python labs/stuffs/studio.py open        # own Studio; then lease <studio id>, and close at the end
In Studio, Edit mode: `local Lab = require(game.ReplicatedStorage.Lab.lab)  Lab.start()  Lab.row("staticat", 3)`.
A white picture means the window is minimised: `tools/studio_behind.ps1 -StudioPid <pid>`.

## Engine facts
- SmoothPlastic with a picture is glossy; Plaster is matt and keeps the picture. Fabric is not used any more: seen matt here,
  but measured almost black in design/engine-facts.md, section 8.
- An EditableMesh takes 20,000 triangles, so richer bodies are split over several.
- Some bodies hold closed shells turned inside out; an ink hull makes them a black face. `Form.outward` drops them.
