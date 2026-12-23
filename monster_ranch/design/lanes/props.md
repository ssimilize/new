Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `props`: decor, wardrobe, toys, food: every thing in the game that is not a pet or a world

Model Opus 5.6, effort high: a prop is only worth its triangles when somebody plays with it.

**Yours:** `systems/decor/**`, `systems/wardrobe/**` (both new: contract, rules, server, client, specs), `content/{Decor,Wardrobe,Foods}.luau`, all recipes named `<world>/decor_*`, `<world>/hat_*`, `<world>/toy_*`, `<world>/food_*`.

1. **Decor** ("build your own ranch with toys that do something"). At least 12 pieces for each of the nine worlds, in that world's craft: 108 and more. Every one does something: when a player touches it, when a small pet meets it, when a giant steps on it. Trampolines, slides, a piano for paws, bowls that fill themselves, a carousel, bubble machines, a bed that puts
   everybody to sleep, a cannon for hats, a snow globe with your own ranch inside, a fountain that a giant drinks empty. Pets go to them by themselves and play (`Critters` acts); that is the point of buying them.
   Placing: one thumb, a grid that forgives, turn, put away, nothing is ever lost; limits from `budgets.json`; the server checks place, price, number and owner. Bought with hearts (wishes pay hearts; see the bible and `content/Laws.luau`), page prizes and seasons.
2. **Wardrobe** (scarves, hats, poses, trails): at least 45 hats, 24 scarves, 18 poses for the player; hats for pets too, from a kitten to a 40 stud giant (`Critters` `Wear` belongs to lane `effects`: ask there, or add only the hat anchor). What one wears is seen by everybody, on the flyer too (`Flight:Flyer`). A mirror on the ranch instead of a menu.
3. **Food and toys to give by hand**: 27 foods, three for each world, that pets like or not (faces!), a ball, a frisbee, a feather on a string, a laser spot: giants join in.
4. The **shop corner** as a place: a wagon with a keeper who is a character; looks and gifts only, never power, never chance.
5. A gallery scene for each world (`decor_<world>`) and a table of triangles in the README. Keep far things cheap (`Kit` details, `landmark`).

Then: system `shop` (looks and gifts for Robux behind a switch that is off, `content/Release.luau`; prices and products as data; purchases saved safely and exactly once) and system `season` (a free and a paid track of looks, no chance, no pressure, everything can still be had later).
