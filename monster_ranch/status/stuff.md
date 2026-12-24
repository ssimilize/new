# Lane stuff: running note

Nine materials on every monster, thing and bath. Written 24 Dec 2026, 15:45Z. Page: `design/wild/lanes/stuff.md`, how to use it: `core/client/Critters/README.md`, "What she is made of".

- Code written, NOT yet seen in Studio: `Critters.New{ stuff }`, `critter:Stuff`, `critter:Bathe`, `Critters.Portrait{ stuff }`, `Preload(line, form, stuff)`. Everything in `core/client/Critters/Stuffs/`: `Form` + `Recipes` (made from `labs/stuffs`), `Manner` (how it moves), `Bath`, `Bands`.
- A body of a stuff is one template in `Meshes`, shared, worn instead of the plain one. A line born in the stuff (Staticat = ink, Jellow = jelly) keeps its hand-made body.
- Order: picture, coat's colours, stuff, coat's light, Big's gold. Steps and landings play lane sound's `step` / `drop` with `stuff`.
- Things: `World.Kit:Put("toon/barn@jelly")` makes any recipe of the kit in another stuff (`Craft.as`).
- Specs: `CrittersStuffs`, `Kit`. Pictures: scenes `critters_stuffs`, `critters_bath`. Studio sheets: `labs/stuffsheet/build.py`.
- Open: the lab (`labs/stuffs`) is still an agent's of the lead; when it commits, its recipes move here for good. Mudpuff has only its old mesh and therefore no stuff yet.
- Next: nine cats in Studio near and at thirty metres by day and night, then the sheets of all families.
