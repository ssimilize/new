# Lane stuff: nine materials on every monster, and the powers of the ring (24 Dec 2026, 18:50Z)

- **Every monster in nine stuffs is in the game** (d75547d2): `Critters.New{ stuff }`, `critter:Stuff`, `:Bathe` (one second, from the feet up), `:Poke`, how each moves (`Stuffs/Manner`). Use: `core/client/Critters/README.md`. `CrittersStuffs` and `CrittersLeak` green. **Not seen in Studio yet**: wish #1391/#1596 with engine (nine cats near and at thirty metres, day and night).
- **The powers of the ring can be seen** (90f6583a to 201b1ef1): `Magic` is stage and clock, `Spells` the twelve powers, `Traits` the nine stuffs, `Signs` puts up the forty drawings of `shared/Kit/Signs`. Light of the world, a tenth of a second of stillness, both bodies act; at most 36 drawings; in a dry run nothing is left after two seconds, for all pairs won, lost and slid.
- Judged only as sketches so far: `python systems/ring/tools/sketch.py all [mine] [its] --small` (6 seconds, no queue; bodies are stand-ins). Real strips (`ring/spells_a`, `spells_b`, `stuffs`) and the spec `magic` wait in the queue.
- `body.press` was set by every clash and read by nobody; it works now (0.08 to 2.4), with `critter:Trail(share)` for lane body.
- Things in another stuff: `Kit:Put("toon/barn@jelly", ...)`; nine baths `<land>/bath` in `systems/land/src/shared/Kit/baths.luau`. Unseen.
- Mudpuff has only its old mesh and therefore no stuff yet.
- Sheets for judging: `labs/stuffsheet/build.py`, how to judge: `JUDGE.md` there.
- Next: judge the real strips, mend; then ink, plush, jelly on every family; then the other six.
