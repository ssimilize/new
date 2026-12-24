# Ring: a beat, a body, a clash

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section ring. Rules: `design/wild/RING.md`. Messages: `src/shared/Contract.luau`. State and
API: the headers of `src/server/init.luau` and `src/client/init.luau`.

## What the player sees
She bows, the grass between them is the ring, and the ladder of four bodies is hers. On the beat the wild one pops into a new body. She taps another
one, and her monster is it in the same frame. On the next beat they run at each other. A hill flattens a house, a house sits down on a horse, a horse
carries a kitten off by the scruff, and a kitten tickles whatever is large. A star for whoever was hit. Two stars and the wild one falls out of its
golden skin, one body smaller, and its lights fly to her. When it has nothing smaller left it sits down, and `hold` begins.

No health bar, no level, no word on the screen.

## Where things are
| File | What |
|---|---|
| `shared/Rules` | one beat, pure: answers in, stars out. Server, bots and the clash on the screen use the same |
| `shared/Tricks` | twelve powers and nine stuffs, one row each; a new one is a new row |
| `shared/Brains` | how somebody chooses: habits of wild ones, rivals, champions, and `herself` (`Ring:Habit`) |
| `shared/Answers` | what a champion plays, from the solver. Made by `tests/solver_rows.py` |
| `shared/Places` | where everybody stands and where the lens is |
| `shared/Mirror` | a fight between two people, seen from the other side |
| `server/Bout` | one fight on the clock: who may answer, when it closes, who is hidden |
| `client/Show` | one fight as one sees it; the row of the state and the event `Beat` are all it knows |
| `client/Clashes` | sixteen meetings as functions of time. Ten everybody knows, six only a power makes possible |
| `client/Magic` | what powers and stuffs look like; drawn by the hand of system `powers` |
| `client/Doors` | who can be asked, joined, answered |

Pictures: `python tools/shot.py ring/<scene> --size 568x320` with `house` (a whole fight), `try` (the light one), `spells_a`, `spells_b`, `stuffs`.
`tools/` holds what the scenes share.

## Decided here
- **The last tap counts**, until 0.2 s before the clash. Whoever says nothing stays as she is and loses ties.
- **Near the beat means near any quarter of it.** A tap is measured to the closest beat of the music, four to a beat of the ring. So whoever answers
  early but in rhythm loses no tie. (RING.md measures to the clash.)
- **The length of a beat follows the largest body the wild one can still have**, not the one it takes now: steady music, and no hint in it.
- **Cloud and float in the wild** show its next body at once; they do not stretch the beat.
- **Its last body always gets a beat of its own**, however many stars came at once: the last picture is a kitten.
- **Two ropes at once** (lasso) pull both. A rope brings in the one of the bench who has the most stars; nobody has to point.
- **My own hand counts until the clash.** Whatever the server last heard of this beat never undoes a newer tap on the screen.
- **In her very first fight** nobody waits on the bench: one thing at a time. From then on her friends may hop in against anybody, but against a
  wild one that is no hill the first of hers that rests ends it.
- **A champion** plays the solver's mix with one beat in five by chance; after a tie its "anything goes" row.
- **Somebody new** (her first ten fights) is waited for, one second at most, on both sides alike.
- **An old hill feints** from the seventh land on, in every second beat at most: for 0.7 s it is something else, then what it will be, with the
  same time to answer as always. Never in the beat of its trick.
- **Three silent beats** and both laugh: a draw, nobody has lost.
- **A duet** (two friends' powers in the same beat) is one of the twelve wonders of `powers`, and no star more.

## Cheats, each with a spec
A late, early or forged answer; a body one has no Big for; an answer for somebody else's fight; reading a hidden choice out of the state; asking after
one has seen (whoever has looked is locked); joining from afar; leaving to keep the lights; the same win paid twice.
