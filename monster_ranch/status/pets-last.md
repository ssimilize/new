# Lane pets-last: running note (24 December 2026, 20:30Z)

1. Pebblet, Castlet, Scarabit, Mudpuff (Clay Canyon) and Floelet (Fluff Peaks) are packed and committed: 44771db7, d2905044. 36 of 36 lines have bodies; a case in `core/tests/CrittersUnpack.spec` holds that.
2. Seen in the game's renderer: all five at 2, 8, 26 and 96 studs (`python tools/shot.py critters_four_bodies`), on the ground, faces clean. On the ranch with all tricks: Pebblet and Castlet complete, baby and teen of Scarabit and Floelet.
3. Mended in the workshop on Mudpuff: the shout that came out at the back, open brows, the hind knee in the ground, elbows through the pinched eyes in `scared`. Left as margin: 2 to 4 % of a drawing on the teen. Notes: `petkit/lines/<line>/NOTES.md`.
4. Mended on Floelet's baby: its own `game_roll` and `game_tumble`, the shared ones turned the long tail into the ground.
5. `core/tests/Critters.spec` "every act in all bodies": what goes too far at 4 frames a second is judged again at 30, as the game plays it (Floelet's roll: 0.58 low at 4, 0.29 at 30).
6. Green: CrittersOwn, CrittersUnpack. STOPPED at 21:50Z (battery), to run again: `python tools/line.py pets-last` works through CrittersWorn, Critters (helper mended for lines with a mega, not run since), the small ones, CrittersPuppet (passed before Mudpuff came, then ran out of time) and seven strips on plain ground, `build/strips/*p.scene.luau`. A strip on the whole ranch takes longer than 420 s now.
7. Wish to lane engine: `LIFT.clay = 1.25` in `Shapes.luau`; clay is a fifth darker in the game than on its sheets.
8. Not filmed in Studio.
