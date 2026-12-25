# Lane stuff: running note (25 December 2026, 02:05Z)

1. **Green tonight:** CrittersStuffs 8, CrittersCoat 7, CrittersUnpack 4, CrittersWorn 13; world_jelly client 4, dusk 2, crowd 2, sight 2, way 3; land 6, client 1, feet 2; KitNear, KitLife. Kit.spec 15 of 16: toon and some of the jelly face's recipes over the limit, not of this lane.
2. **Golden coat** (831bfa6a): each keeps its pattern in three golds, a sheen wanders, the sun shows only when it shows off, wakes or wins, four-pointed sparkles in place of cubes, none within three studs of the camera. `previews/reports/golden_before_after.jpg`.
   Heads that lie in the part `face` (Mochibun, Tinselkit, Pengling, Drizzlet) wear every coat now, eyes and mouth do not (4b73bc79, `Kept.skin`, 64 KB each): `previews/reports/golden_heads.jpg`.
   **Plush has no shine** (04eb5b7d): the four families born in it were smooth plastic, borrowed plush was Fabric (measured almost black); both are Plaster, no weather adds a reflection. Fluff families are still smooth plastic.
3. **Ink:** a face stands in even light (dd89e2b9); a hidden collar no longer paints rays over Lodebug's face. A tiny streak below its mouth stays.
4. **Jelly land** (873530c0): deep heart, bright rim, bubbles, six flavours, glow at night (`dusk` in a recipe, `Kit:Lit`). Costs one part more for each deep thing; WorldJelly 60,393 of 70,000 triangles. `previews/reports/jelly_land_before_after.jpg`. At night 0.5 was dark and 0.9 burnt out in the real renderer: pale things have 0.66 to 0.74 now (e3e31985; the bell's number waits in the jelly builder's own floor.luau). The bay's water and floor belong to another system and are unchanged.
5. **Looked at, all 36 families, ink, plush, jelly:** forms 1, 3, 4. Sheets: `lune run labs/stuffsheet/dump`, then `labs/stuffsheet/sheet.py`.
6. **Pictures that wait in the line** (`--show`): critters_golden (frost, gold), critters_plush (all 36, plain and frost), bath, things, ring/stuffs, four bodies.
7. **Open:** ring under 300 instances; bath leaves no memory yet (GAPS 68); the bubble of the ring shows as a white disc in the picture tool; powers and nine cats in Studio (`labs/play/scenes/stuffs.luau`).
