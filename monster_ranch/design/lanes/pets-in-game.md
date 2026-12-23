Read `design/lanes/README.md` first, then `petkit/METHOD.md` and `petkit/lanes/README.md` in the pet workshop (`C:\Users\sim\Documents\monster ranch\monster-ranch-idle\tools\forge\atelier\`).

# Lane `pets-in-game`: the new pets live in the game

Model Opus 5.6, effort high: two movement systems have to become one without a player or another lane noticing the seam.

**Yours:** `core/client/Critters/**` without `Wear.luau` (lane `effects`), `tools/pets*.py`, `content/pets/**` (generated data), scenes `core/tests/scenes/critters_*`, specs `Critters*`. In the workshop you only read; what you need there goes to lane `petkit` (`petkit/lanes/requests/pets-in-game.md`).

Today `Critters` shows 36 lines with the bodies of the old game (`Bodies.luau`). The workshop makes the real ones: hand-made, 56 to 83 bones, their own moves, faces, effects and player scenes. Finished: the thunder kittens (Staticat, Sparkitty, Voltpanther, mega); nearly finished: the space toads; six more lanes are building.

1. **The bridge, with the Staticat line first.** A tool (`python tools/pets.py <line>`) takes a finished line out of the workshop: the shared runtime (`Solver Clips Player Friend Person Fx Build ...`) as generated files here, the line's own moves and effects, and its shapes and pictures as data. A critter of such a line keeps every function other systems use today (`core/client/Critters/README.md`), but is driven by the workshop's solver: walk, leap to the plank, land by weight, eat stars, swell, sleep,
   be petted, wear a scarf, evolve with the line's own evolution, 20 kg to 100 t. Seesaw, pets, flight and ranch must run unchanged; their specs stay green.
2. **Data that fits.** Nothing may be uploaded without the owner's yes, so shapes and pictures come out of the place itself for now: measure size on disk, in the place file, on the wire and in memory for one line and for 36; make it small (quantised points, flat pictures compress well, light copies first, full ones only near the camera); load on demand in slices, never a grey pet, never a hitch over 4 ms. Then write down
   exactly what an upload would change and what the owner would have to do (`yard owner add`), so that it is one decision.
3. **Crowds**: 20 own pets, 12 neighbours' pets, six giants on the plank, on a weak phone: distances at which copies, bones and rates change; a spec that holds the budget.
4. **Faces and character in the game**: she looks at the player, at food, at the flyer in the sky; line's own moves come up by themselves; a new `critter:Own(name)` for the tricks of lane `effects`.
5. Then every further line the moment its `NOTES.md` says it is finished; look at each at 20 kg, 1 t and 100 t beside the player.

You cannot use Studio (the lead does): prepare `labs/critters/` with a place that shows a line in every state by itself, and tell the lead what to look at.
