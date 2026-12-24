# Wild

Monsters nobody owns, as numbers on the server and as bodies on the screen.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section wild. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`.

## What the player sees

About 65 monsters in every land, in 13 herds of 36 families. They graze, nap, wash, play, drink, look up at you and move on. Every family
does one thing no other does (`shared/Habits`, one row each, with the sentence of the book): Batterfly play in an orchestra, Pebblet are
stones until one sneezes. A herd has a leader, goes to other places through the day and sleeps at night; night families do it the other way round.

They take you by your size (`server/Notice`, gap = your size minus its own):

| You are | What they do |
|---|---|
| the same, both small or horses | come, stop, look, come: nose to nose |
| galloping beside a horse | it races you |
| the same, a house or a hill | leans on you |
| two sizes bigger | small ones run and look back; some babies take you for their mother |
| smaller | it looks down, lies down, you see its face |

Whoever liked it **bows**: chest down, rump up. That is the only way a fight begins, never by touching. The cue `Bowed` goes to the ring.

## How it works

| File | |
|---|---|
| `herds.py` -> `shared/Herds.luau` | who lives where, from the tables in `design/wild/lands/*.md`. Run it again after a land changed |
| `server/Life`, `Scenes`, `Notice` | walking, needs and mood; what a herd does together; how one takes a player |
| `server/LostBaby` | way 22. A way of its own file is the pattern for the next |
| `shared/Herd` | eight bytes a monster, ten times a second for those who do something new, twice for those who stand |
| `client/Track`, `Body`, `Far` | the way between two packets (0.2 s late); a critter; four balls for those who are small in the picture |

A herd nobody is near is not moved at all: it is put where it would be now when somebody comes.

## Decided here

- How far one hears of a monster goes by its size (170, 260, 420, 800 studs): all are then equally small in the picture when they appear.
- A monster that came with a `way` takes no notice of anybody and never bows: whoever owns the way leads it (`Tell`, `Follow`).
- What came for a while leaves only when nobody looks, however late that is.
- The lights of a wild one can be borrowed only while its herd sleeps, or in a fight.
- `Meet` counts days by the clock of the world (UTC) and by the player's number: leaving and coming back makes no strangers.
- The lost baby comes with eight lights, or after ten hours of play without them; one at a time in a land; a rest is two hours of play.

## Cheats and their specs

A fight with one that is held already, a second first meeting, asking for `Who` of one that belongs to somebody else, a baby without a hill:
`tests/server.spec.luau`. The cost of 600: `tests/life.spec.luau`.
