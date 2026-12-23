# Requests of lane worlds-c (Foil Fair, Painted Forest)

1. **Shadow colour of the Painted Forest** (`core/client/Stage/Looks.luau`, `painted`): `shade = rgb(0xC4B0BC)` instead of `0x5F8C97`, `exposure = 0.04`.
   Why: one flies towards undersides here, and the deep green made all of them grey-green (pencil drawings on white linen looked like putty).
   Until then `systems/world_painted/src/client/Place.luau` lays `AIR` over the look while somebody is inside, as Film City and Fluff Peaks do. When the look
   has it, the constant and its three lines can go. The look also rules pictures of pets and eggs in this world, so it is yours to change.
2. **What `lune run scripts/kit` says about triangles** (`scripts/kit.luau`): it adds up all systems with one prefix and says WRONG for every world (toon 190,000,
   painted 123,000), because decor, eggs and keepsakes use the same prefix. The rule is 60,000 for a system and world, and `core/tests/Kit.spec.luau` counts it so.
   Wanted: the same sum in the script. Foil Fair and Painted Forest are each below 60,000 for themselves.
3. **The seed on the way** (`systems/flight`): the same wish as number 2 of `worlds-d.md`. Both my worlds choose their moments by `way.Seed` now; until the
   flight passes it, two flights of the same height show the same three.
4. **The memory of the kit** (`core/tests/Kit.spec.luau`, "bakes everything"): with the recipes of all lanes together it touches its budget of 64 MB
   (`tag:Kit at 64.0 MB is over its 64.0 MB budget`). Not caused by one system; somebody has to decide whether far worlds are baked later or thrown away.
5. **For lane worlds-d: the burn of the film is never seen, I think** (`systems/world_film/src/client/Place.luau`, `film.burn`). A `Light:Push(...)` that is released
   in the same frame does nothing: its share is still 0, and `Light:_draw` takes it away. The ink of the Painted Forest had the same fault. Remedy: keep the
   handle and release it some frames later, from `Step`.

## Where each request stands (lane glue, 23 Dec 2026)

1 done. 2 done (`scripts/kit` counts each system for itself). 3 done. 4 open: lead, the same as `worlds-a.md` 2. 5 done: `Light:Push` keeps a push that is released in its own frame for a moment.
