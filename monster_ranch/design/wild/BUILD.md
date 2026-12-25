# Building the open world: rules for every lane (lead, 24 Dec 2026)

## 1. What we build first: "The first evening"

One land (Toon Meadows, 1,300 x 1,300 studs, on the ground), forty-five minutes of play for a new player alone or with others, from the first second to the opened eye of the hill under the ranch. It must be so good that one wants to start again.

| Minute | What happens | Proves |
|---|---|---|
| 0 | Ride Big Mama as tall as a hill through the meadow; Baron Most sucks her small; she sneezes in your hands | bodies, camera, sound |
| 1 | One light, a horse, off you ride. The big one on the bridge: written fight (`RING.md` 1.9: house with one star, kitten, horse, kitten) | big, mount, ring |
| 3 | Hold it, give its Big back, first friend, 3 Big | friends |
| 6 | Touch and slide: mushrooms, a house as a bridge, a mouse hole | big, land |
| 10 | Pocket a house; home; put it down, slide it big; show work | home |
| 15 | Free: wild ones, races, puzzles, more friends, team of three | wild, land |
| 20 | The gong: a hill stands up. Everybody pulls. The cub, the Hollow | hills |
| 30 | Shrink the village, be a hill for ninety seconds | big |
| 40 | Home, choose who is big tonight; the hill under the ranch opens an eye | home, story |

After that come the goals of section 6. What belongs to the first release and what is an update stands in `NUMBERS.md` 14.

## 2. Read before the first line

`design/wild/DESIGN.md`, `NUMBERS.md`, `CONTRACTS.md` (your system's part twice), `ARCHITECTURE.md`; then what belongs to you: `lands/*.md`, `ACTIVITIES.md`, `WAYS.md`, `labs/{openland,ring,stuffs}/README.md`. The old rule book is `design/fathom-sky/`; the old systems stay as they are unless the contract says you take one over: take finished code from them, never their rules.

## 3. How we work

1. One lane, one system folder (or the ones named in your brief). A change elsewhere: message the owner of that system (`yard msg <id> "..."`), or the lead. A changed contract: tell the lead first, then write it into `CONTRACTS.md`, then into the code.
2. Work in this checkout. Commit only your own paths, often: `python tools/commit.py "<message>" <paths>`. **The place that is filmed in Studio is built from HEAD: what is not committed does not exist there** (24 Dec 2026, first film: story, friends and wild ones missing, 370 files lay uncommitted). So commit at the end of every step that loads, also while specs and pictures still wait in the queue; a red spec is named in the commit text. Only a file that breaks the start stays back. Never push, never `git stash`, never switch branch or reset, never `git add -A`.
3. Bash calls one at a time (parallel ones are refused in auto mode). `export PATH="$HOME/.rokit/bin:$PATH" PYTHONIOENCODING=utf-8` first. Heavy programs only through `python tools/slot.py`; exit code 75 means "memory is full, again later", not an error.
4. Tests: `python tools/slot.py test lune run scripts/test -- <system> --jobs 3 --limit 420`. Pictures without Studio: `python tools/shot.py`, look at them small with `python tools/look.py`.
   - A spec file that was green counts as green without running while everything it used is the same (the ledger, `build/ledger`): "812 files, 640 unchanged since they were last green, 172 run". `--fresh` runs it all the same; `-- <file> --always` says why one runs. Red ones, and those that use the real clock, a process or write files, run every time: keep these few and short.
   - `python tools/slot.py test yard.cmd check` (without the slot it gives way to whoever waits for memory; its tests are `lune run scripts/test` without another word) goes on where the last run stopped, for 540 seconds, and is red as long as files are open. After a change in `scripts/runtime`, `scripts/lib` or `scripts/test.luau` everything runs again: gather such changes, and try them with `tools/ledger_proof.py`.
5. Roblox Studio is one window for all: lease first, short stays, `yard ram --wait` before play, stop only what you started, give it back. Everything that can be seen headless is seen headless first.
6. Never: uploads, publishing, pushes, pull requests, downloads, installs, paid generation. The owner's word is needed for these; collect them with `yard owner add "<step>"`.
7. Codex pictures are used up until 26 Dec 16:58. We need none: everything is made in code.
8. State every subagent's model and effort. Cheap ones for cheap work: finding things Haiku or Sonnet low, filling tables Sonnet medium.
9. Your note: `status/<lane>.md`, ten lines, true at every commit: done, next, open, what others must know. `yard checkin "<one line>"` when something changes.
10. Never: changing the monster one rides while in the air (its *size* any time), throwing anything at a wild monster, free drawing, chance for money, another game's creatures, names or looks (`research/wild/07`).
11. A hole in the design: do not improvise around it. Choose what keeps the one rule ("who should be big now?") simplest, write it into your README under "Decided here", and tell the lead in one line.

## 4. When is something done

- It was *seen*: in play or in a film of the real thing, by you, at phone size, and you would show it to a friend.
- It answers within 100 ms, with motion and sound. It works with one thumb, with a pad, with keys. Touch targets 44 px, text 15 px, 568 x 320 fits.
- The server decides; the laziest cheat has a spec. Nothing a player has is lost.
- No word is needed to understand it. If there are words, they are in three languages.
- Inside the budget in `CONTRACTS.md`. Created things live in a Bin, repeated ones in a Pool.
- Specs green, selene and stylua clean, README true, committed.

**The owner's eye** (their words from the last days): pets cute, soft and colourful, modelled, not stickers; faces never clip; props far above first previews; rich colours and real shadows, never washed out; "insane detail"; own designs, never a known character. A grey box is fine for the first hour of a system. It is not fine at the end.

## 5. The bot that plays

`qa` keeps a bot that plays the first evening headless, minute by minute, as in the table above, and says where it got stuck; and a second one that does nonsense (taps everything, walks off, comes back). When your system is in the way, it is your turn at once. Whoever breaks the bot mends it before anything else.

## 6. The goals, in order (17:25Z)

Goal one goes before everything else: whoever stands in its way is asked first and mends first. Behind it all goals run at the same time, because each has its own people. A goal is reached when somebody who did not build it has *played* it in Studio and a film of it lies in `previews/film/`.

| | Goal | What one must see | Whose | Gate |
|---|---|---|---|---|
| **1** | **The first evening** | the table above, 45 minutes without a stop, alone and with two others | start; big, ring, hold, wild, friends, home, land, hills, hud, hero, sound | the bot plays it through; ten of the twelve shots of `FILM.md` are real; a stranger would start again |
| **2** | **The first morning: home and building** | one pulls the fourth brick up and forty things fall in a row; in the morning the cake stands on the table and the sleepers have paint on their paws; the giant gets up with the house on his back and walks to Plush Hills | home, chain and powers (tools), work (games), walk (hills), folk | `HOME.md` 6: hours one to five have their own headlines; 300 pieces ride on him under 4 ms |
| **3** | **Three finished lands** | *the gate of a land*, below, for Toon Meadows, Plush Hills, Jelly Lagoon | land for the ground; one lane for each land; hills, ring, games, start for their part in it | the gate, for each |
| **4** | **Battles that last** | at fight thirty one still looks before one taps: nine champions, each with a habit one can say in a sentence; camps of rivals; friends hop in; the powers of the team fit together | ring, tools (powers) | a reader wins 85 to 95 of 100 against wild ones and 55 to 70 against champions, a thoughtless thumb 45 to 60; nobody finds the same answer twice in a row for ten beats |
| **5** | **Twelve ways** | twelve of the thirty, each shown without a word, each certain: give back, cub, visitor, egg, lost egg, stowaway, level plank, breathing house, hat thief, cork, race, footprint | wild, folk, home, games, hills | each played once in Studio; its sign was understood by somebody who had not read `WAYS.md` |
| **6** | **Phones** | the rule of the crowd (`NUMBERS.md` 14.11) | engine, body | the gong with twenty bots: 30 pictures a second, 600 MB |
| **7** | **Day two to day thirty** | three guests every morning, something new every day of the first month, the look of the evening everywhere at home; **from the second week the weather is hers** (`CLOUDS.md`) | folk, wild, home, start (calendar), tools (clouds) | the simulator finds no two empty days in a row; the evening bot plays day 2, 7 and 30 |

Then the slice is whole: owner's yes, tidy up, a small round of real players, release. After it the updates of `NUMBERS.md` 14, each as large as one evening.

**The gate of a land** (goal 3), all seen in play:
1. The ground, its landmarks and its things look like the page at all four sizes, by day and by night, from the seam and from the middle: ten pictures judged beside `LOOK.md`.
2. What it asks of the hands works in at least three places, at every size, and is fun without a goal for five minutes.
3. Its law of stuff can be ridden; its bath gives it to everybody for two minutes.
4. Its four families are at home on their four floors with their own scenes, and each can be met, fought, held and befriended.
5. Its three champions, its Hills (all three at release, one is enough to begin), its camp.
6. The thing the Baron did there, from the first sign to the change that stays for good; eleven hearts can be earned.
7. Six activities of the sixty in its own dress and one that exists only there; its kitten floor behind the mouse holes; its footprint.
8. Its weather, its night, the thing that happens once a week, its music by day and by night.
9. The evening bot plays forty-five minutes there: never two minutes without something new, three things that pull after every end.
10. Inside the budget: things, wild ones, heap, triangles.

**Who builds a land:** `land` makes the ground, the roads, the beds and the recipes of its things for all. *One lane owns the land* and makes everything on its page that no other system makes, in a system of its own (`systems/plush`, `systems/jelly`): the toys of section 4, the places of section 2 that do something, the kitten floor, the footprint, the weekly thing, its ways. It also asks the others for their part, plays the land and says when it is done.

## 7. Studio is a bus (17:25Z)

There is one Studio, and every start costs minutes and 5 GB. So one lane drives (`engine`) and the others ride along. Send `yard msg b2c8e4d6` what you want: the scene or the command, where, what to record or measure, what you want to know; ten lines at most, and what must be committed for it. The bus leaves when four wishes are together or an hour after the last one; before that the driver tells everybody. Whoever has a wish is awake while it runs and looks at the result at once. Results: `previews/wild/<lane>_<what>.png|mp4`, numbers in `status/engine.md`. For long work with your own hands (moving things until they are right) ask the driver for a turn of your own.
