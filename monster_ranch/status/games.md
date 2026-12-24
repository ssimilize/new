# Lane games: running note

Newest last. A session that takes this lane over reads the tail first.

- System `tasks`; how it is built and how to add an activity: `systems/tasks/README.md`. Contract: `design/wild/CONTRACTS.md`, section tasks.
- `tasks` (24 Dec): thirty-one kinds in Toon, Plush and Jelly: look-out, living bridge, keyhole, mouse hole, race, bedtime, honest scales, herd,
  footprint trail, steam, runaway sack, singing rocks, pancake sumo, hide and seek, the cork, the hat thief, the footprint pond, the pudding, the bell, the snore bubble, the lamps, the flower that shuts, the picnic, the tug of war, the boats, the zip and the mould (two bodies at once), the night light, the parcel throw, Boo; the watcher, the friend who tugs. Plush and Jelly play the same kinds made of their
  own stuff (`client/Dress`), from rows in studs of their page.
- Ways to a friend, written, not yet run: level plank, race, cork, hat thief, footprint, herd. Silver piece `run`: six mouse holes in one go.
- `dew` (24 Dec): the first go of each kind a real day says `Dew.Shaken`; warms the egg, pays no stars.
- `work` (24 Dec): works, table, line, evening, morning, sliding a worker at any time, buns, flower, biscuit, gliding leaves, the lit party cake, **joining in** (garden, mill, oven), flour on the sleepers and their prints. Rounds and paws
  were played only against stand-ins (`build/labs/work_rounds`), never yet in a real kernel; client spec and pictures wait in the line.
- Green on the server: rules, shelf, look-out, keyhole, hole, watch, Boo, bedtime, scales, trail, herd; work day, tables, uses. Waiting in my line
  (`python tools/line.py games --show`): Boo on a phone, the calm, the running and the new lands on a phone, sumo, seek, work's client.
- Films judged good: steam, bedtime, scales, singing rocks, sack, trail, herd, the twelve works. To be judged: race, keyhole, look-out, hole, Boo, sumo, seek, plush,
  jelly, evening. Bridge plays well, its film stands behind a rock.
- **After the three readers (24 Dec, afternoon), all seven points mended:** wardrobe and sleeper go home when carried away; bridge 18 s and cork 3 breaths without a deed = free;
  180 s count from the last deed, with a yawn before; refusals are read; look-out sends its finds one by one; no place lies on a sleeping Hill (spec `places`); a round of work counts
  once a game day at each place; lantern and rounds stand in the tray of the hud, B leaves them, a thumbstick steers the tray; weather over the ranch gives a note.
- **Hat thief is new:** above ground, blind, hears the large, sees who moves: creep up small, stand still, grow beside it. Simulated: running after it never works, a careful hand 10 to 25 s.
- **Nothing has been played in Studio yet, so no activity is done.**
- Nothing in Toon is shut any more. Third wrong-size problem in Plush (`high_bell`) and Jelly (`snore_path`). Way 13, the breathing house, stands in the washing street.
- The five new ones ran with their real server rules and their real screens against stand-ins (`build/labs/tasks_shut`): a quick and a slow child get there in 10 to 36 s, one size alone never does. Kernel specs `shut`, `phone_shut` and five films wait in the line.
- `work`: the press is open with all four works and buys spare stones; fetching is being built, then dye, tower, post.
- **Three flags** (done, well, clean) at every kind that has a time or a slip; the quickest of another player stands beside them.
- **Night light** (Plush `warm_basket`, Jelly `warm_cup`): five mushrooms, three lights, shy shadows that need 1.6 s in the light. Simulated over 100 seeds: with 0.8 s a slide
  clean, with 1.8 s about one slip, left alone never. **Parcel throw** (Plush `hem_post`, Jelly `drop_post`): the wish says how large the parcel, his mat how large she; 19 to 45 s.
  Both ran with their real rules and views against stand-ins; specs `night`, `parcel` and films have not run.
- Toon of Tasks is full (59,954 of 60,000 triangles): new shapes only under `plush/` and `jelly/`.
- 16:50, battery: the worker of my line is stopped, the line itself is kept (`python tools/line.py games` takes it up again; put `tasks/tests/parcel` in as well).
  `fetch` is open (state and what has not run: `systems/work/README.md`); next dye, tower, post, with the press as model (shapes are made, `systems/made_more`).
- Next: read the line, mend, evening bot, Studio.
- Labs that help (build/labs, not in git): `tasks_check` (is every place flat, dry, free), `tasks_spot <land> <radius> <steepness>`, `tasks_hide`, `tasks_dress`,
  `tasks_pure <spec>` (specs without a kernel, no queue).
- 2026-12-24T17:56:24Z doing: games: 15 kinds in Toon, Plush, Jelly; evening, morning, leaves; runs and films in one line
- Pay (24 Dec, 17:05): plug and keyhole 40, cork 60, seek 120, trail 150. The evening table said herd, bell, lamps, rope, boats, picnic, flower, bubble, sumo, trail are never
  finished: they were asleep under their nightcaps, the bot of that hour only woke what it begins. The bot does now; run the evenings again.
- When power is back, in this order: line (`python tools/line.py games`), `tasks/tests/parcel`, `tasks/tests/phone_ways --limit 600`, evenings `--seed 4`, `--players 6 --seed 7`, films.
- Open question: `stump_count` paid 0 stars in `phone_run`. `build/shots/tasks-hole` is from 11:18, before its mends: do not judge it.
