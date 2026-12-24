# Lane stuff: nine materials on every monster, the powers of the ring, the looks of a weather (24 Dec 2026, 20:05Z)

- **Every monster in nine stuffs is in the game** (d75547d2 .. d3e0a896): `Critters.New{ stuff }`, `:Stuff`, `:Bathe` (one second, from the feet up; bursts into drops over her head), `:Poke` with its sound. Each dot keeps the hue of the picture she came with: castles have windows, markings an edge.
- **Every family can be seen without Studio** (3cc3509a): `python labs/stuffsheet/sheet.py ink plush jelly --form 3`, eight seconds a body; `faces.luau` finds by numbers what lies over a face. All 36 x 4 in ink, plush, jelly wait in the queue; the cat is good in all three.
- **A weather changes everybody** (cb2937a3): a coat is a picture laid over a body, one for each shape: `Critters.Ahead(coat, seconds)`, then `critter:Coat(id, true)` in the same frame. Told to wild, tools, hills. Spec and picture wait in the queue.
- **The powers of the ring** (90f6583a .. 2e590867): the drawings missing in the first strips were the scene, not the renderer: the kit builds in the order of asking and the meadow came first. `systems/ring/tests/Drawings.luau` puts them in front (62 frames). The echo left its parts lying when it met a Model: mended. Strips wait.
- Sketches of all powers in six seconds: `python systems/ring/tools/sketch.py all [mine] [its] --small`.
- **Studio, for the bus of engine**: scene `stuffs` in labs/play (nine cats near and far, day and night, bath, a weather over thirty with frame times, every power held still). Nothing of this lane has been seen in Studio yet.
- Things in another stuff (`Kit:Put("toon/barn@jelly", ...)`) and the nine baths: scene `stuffs_things` waits. All nine baths are inside their triangles.
- Mudpuff has only its old mesh and therefore no stuff yet.
- Next: judge the sheets of the first three, mend; the real strips; then clay, foil, paint, film, fluff, moon.
