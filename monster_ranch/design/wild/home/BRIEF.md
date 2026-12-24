# Home and building: what four designers work out (lead, 24 Dec 2026)

**Why now.** The owner's picks on the concept page (`../OWNER.md`): they like *changing size, battles, the open world, home and work, thirty ways to get monsters*, and *home and building* comes right after the first evening. Their example is Palworld. Their fear: "game play loop seems like it would get boring fast"; their wish: "players never run out of activitys ... go all out be creative no limits".

**What is fixed:** `../DESIGN.md` (one rule: Big is golden light, moved, never made or lost; bodies and things cost 0, 1, 3 or 8), `../NUMBERS.md` 6 (steps, stores, pieces, lights of the home), `../CONTRACTS.md` blocks home, work, bag, big, folk. Change a number only with a reason and say so. Players are 8 to 15, one thumb on a phone held sideways, nothing needs reading. Never hunger, sadness, decay, theft, loss for being away, paid power, paid chance. No game's names, looks or creatures.

## The direction (my ideas; keep what holds, replace what does not, say why)

1. **Any thing, any size, and each size is another thing.** A teacup is a cup, a bath, a pool, a lake with a boat. A spoon is a spoon, a slide, a catapult, a bridge. One model, four uses.
2. **Houses are things that were made big.** Nobody builds walls. A shoe, a teapot, a pumpkin, a hat, a clock at house size has a door and a room. Two of them side by side: the seam between them opens into a passage. A mansion of shoe, teapot and whale.
3. **If you are small enough, you can go in.** A doll's house on the shelf is a house for a kitten. In it stands a shelf with a doll's house.
4. **Stack.** Things stand on things; a home is seen from the horizon by its silhouette.
5. **Dominoes that grow.** A row of bricks from kitten to hill: tickle the first, at the end a hill falls over and the giant under your home wakes up laughing. Chains out of everything that does something.
6. **The size of the worker decides what comes out.** At the oven a kitten bakes a biscuit as fine as lace, a horse buns for the herd, a house a cake for a party, a hill a cake that one lives in. So "who is big at home tonight?" is a question about *what I want*, not about units an hour.
7. **Suction Night.** You ring the dinner bell and call the Baron on purpose: Muchlings with vacuum cleaners come up the hill and want your lights. *Everything you built is your defence, and you have only so much Big: pull it out of one thing and pour it into another while they come.* The trampoline becomes a house, the teacup a lake in their way, a kitten tickles the machine that is as big as a hill. Waves, friends, endless. When you lose, your whole home is as small as a doll's house for a minute, everybody giggles, and it pops back. This joins the four things the owner likes most.
8. **The home that walks.** Lend your giant eight lights and it stands up: your ranch, with you, your friends and the table, walks through the open world and lies down where you like. Your base travels with you.
9. **A village comes to you.** Visitors, folk who open a shop where they like it, wishes that need the right size, other players who leave a light burning, homes shared as a picture with a code.

## Technical frame

Up to 20 homes on a server with up to 300 pieces each; own home in full, others in steps of detail; weakest device a 2 GB Android at 30 pictures a second. Pieces are data (`{ recipe, x, z, turn, size }`), drawn on the client; saves are small. 121 finished pieces that do something: `content/Decor*.luau`, `systems/decor` (README). Things of the lands that can be pocketed: `content/things/*`, `lands/*.md`. Twelve powers: `content/Powers.luau`. Monsters: 36 families in four sizes. What exists already of the new home: `systems/home`, `systems/bag`, `systems/work` and their READMEs.

## What each designer delivers

A file of at most 250 lines in this folder that a builder can build from without asking: rules with numbers, tables that are *complete* (no "and so on"), what the hands do second by second, what one sees and hears, what goes wrong and what then happens, the first ten minutes, hour 10, hour 100, the laziest trick and its answer, limits for memory and network, and the order in which to build it (what can be played after one day). Mark everything that is a guess. If a number carries the design, play it through in a small script (`*.py` beside your file) with a lazy, a normal and a clever player and put the result into the file. End with the five weakest points of your own design.
