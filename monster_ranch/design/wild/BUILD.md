# Building the open world: rules for every lane (lead, 24 Dec 2026)

## 1. What we build first: "The first evening"

One land (Toon Meadows, 1,300 x 1,300 studs, on the ground), forty-five minutes of play for a new player alone or with others, from the first second to the opened eye of the hill under the ranch. It must be so good that one wants to start again.

| Minute | What happens | Proves |
|---|---|---|
| 0 | Ride Big Mama as tall as a hill through the meadow; Baron Most sucks her small; she sneezes in your hands | bodies, camera, sound |
| 1 | One light, a horse, off you ride. The big one on the bridge: written fight (house, kitten, house, kitten) | big, mount, ring |
| 3 | Hold it, give its Big back, first friend, 3 Big | friends |
| 6 | Touch and slide: mushrooms, a house as a bridge, a mouse hole | big, land |
| 10 | Pocket a house; home; put it down, slide it big; show work | home |
| 15 | Free: wild ones, races, puzzles, more friends, team of three | wild, land |
| 20 | The gong: a hill stands up. Everybody pulls. The cub, the Hollow | hills |
| 30 | Shrink the village, be a hill for ninety seconds | big |
| 40 | Home, choose who is big tonight; the hill under the ranch opens an eye | home, story |

After that: Toon's own Hill, dreams, eggs and stuffs, champions; then the other eight lands.

## 2. Read before the first line

`design/wild/DESIGN.md`, `NUMBERS.md`, `CONTRACTS.md` (your system's part twice), `ARCHITECTURE.md`; then what belongs to you: `lands/*.md`, `ACTIVITIES.md`, `WAYS.md`, `labs/{openland,ring,stuffs}/README.md`. The old rule book is `design/fathom-sky/`; the old systems stay as they are unless the contract says you take one over: take finished code from them, never their rules.

## 3. How we work

1. One lane, one system folder (or the ones named in your brief). A change elsewhere: message the owner of that system (`yard msg <id> "..."`), or the lead. A changed contract: tell the lead first, then write it into `CONTRACTS.md`, then into the code.
2. Work in this checkout. Commit only your own paths, often: `python tools/commit.py "<message>" <paths>`. Never push, never `git stash`, never switch branch or reset, never `git add -A`.
3. Bash calls one at a time (parallel ones are refused in auto mode). `export PATH="$HOME/.rokit/bin:$PATH" PYTHONIOENCODING=utf-8` first. Heavy programs only through `python tools/slot.py`; exit code 75 means "memory is full, again later", not an error.
4. Tests: `python tools/slot.py test lune run scripts/test -- <system> --jobs 3 --limit 420`. Pictures without Studio: `python tools/shot.py`, look at them small with `python tools/look.py`.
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
