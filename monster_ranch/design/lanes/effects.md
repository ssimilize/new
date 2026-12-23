Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `effects`: the flight finished, 36 tricks as shows, coats, every big moment

Model Opus 5.6, effort high: this is what people film and send to friends, and it has to stay readable and cheap on a weak phone.

**Yours:** `systems/flight/**`; `core/client/Stage/{Fx,Effects,Sprites,Moments,Show}.luau`; `core/client/Critters/Wear.luau` (how a coat looks on a living body); scenes in `systems/flight/preview/` and `core/tests/scenes/fx_*`.

1. **Finish the flight's client half.** Its builder was stopped by a usage limit during the last run over everything. Run its specs, draw all its scenes again (`flight_climb fever tricks top dive land rules whole`), look, mend. The flyer must read as a child
   in the wind, never as a dark block: check it from behind in every world's light. Stars, rings and hazard must be told apart in a tenth of a second.
2. **36 trick shows.** Twelve kinds (`content` Tricks: bolt updraft copy comet bubble float blackhole slam lasso cloud bloom echo), three lines each, and every line does it in its own way: a Staticat's bolt is not a Tempestray's. Four strengths, one for each form: a baby's try is
   funny, an adult's is strong, a mega's fills the sky. The pet leaps off the back, grows to her real size, does it, winks, is gone: at most 2.5 s, the way ahead never covered for longer than 0.4 s. One file a line (`src/client/Tricks/<line>.luau`), a small shared kit beside them,
   its own sound, its own colour (`Line.glow`), its own idea of a joke. What the rules say a trick gives (`Rules`, `Config`) must be visible: whoever sees it knows what it did.
3. **Combos.** Two tricks shortly after each other whose elements fit make a third thing (duets are in the bible: `fathom ask "duets"`): give the twelve best pairs a finale of their own.
4. **Coats** on living bodies: ten and more (`content/Coats.luau`): thunder, frost, rainbow and so on. Not a tint: something that moves, on a baby and on a giant, seen from 5 and from 200 studs.
5. **The big moments** as reusable pieces in `Moments`/`Effects`, each with a scene, for the other lanes to call: bang by weight (20 kg to 100 t), full beat, a new floor in nine crafts, record, bullseye, evolution finale in nine crafts and three sizes, hatch by rarity (four), Great Launch
   (24 players at once), star birth (a giant becomes a constellation; lane `worlds-e` plays it), first pet of a world, page finished. Header comment of each says what to call.
6. **One gallery** `fx_gallery` that shows everything, and a cost table in the README (parts, particles, ms).

Then: trails (18 looks, bought for hearts; lane `props` sells them: names in `content/`), nine fevers (one for each world), six ways to break through a floor, the snow globe effect (everything small on the ranch hops), what giants do to the ground.
