# A wild Hill in the ring, first ladder to last (lane hills, 24 Dec 2026)

Asked by the lead: how long, how many tries, what does she learn, what stays?

**How.** `labs/hillfight/table.spec.luau`: 600 model players for each row, the game's own `Ring.Rules`, `Brains`, `Config`; an old one changes its
habit with every body, as on the server. The player is a model: reaction 1.45 s in her first fight, 0.75 s after some twenty, 0.3 s of scatter.
**Those numbers are guesses, the rows "slower" show how much hangs on them.** No powers, no friends, no hopping by choice.
Repeat: `lune run labs/body/quick labs/hillfight/table.spec.luau` (a minute, no slot). `systems/hills/tests/ladder.spec.luau` plays one on the true server
in each land; it had not run when this was written.

| Who | Toon | Plush | Jelly |
|---|---|---|---|
| Three monsters, first fights: won at the first try | 100 % | 100 % | 100 % |
| ... thumb half a second slower | 100 % | 97 % | 91 % |
| ... a whole second slower | 80 % | 80 % | 78 % |
| **One** monster, first fights | 89 % | 94 % | 75 % |
| ... half a second slower | 44 % | 40 % | 16 % |
| ... a whole second slower: tries until won, half of them / nine of ten | 4 / 8 | 4 / 8 | 6 / 11 |
| One monster, after 15 fights | 60 % | 52 % | 24 % |
| One monster, after 40 fights | 71 % | 62 % | 34 % |
| ... and with a hill as her biggest body, not a house | 77 % | 54 % | 33 % |
| Seconds of a win, three monsters | 36 | 33 | 36 |
| Beats | 12 | 11 | 12 |

**How long.** 33 to 49 s in every row. A lost one with a single monster ends after 26 to 35 s, when it has come down one to three bodies.

**How many tries.** With three monsters: one. Only a very slow thumb needs a second. With one monster it is a real fight.

**What she learns.**
1. To look first and tap then: that is the whole fight in the first ten, while the beat waits for her (`PATIENCE`).
2. After the tenth fight that second is gone, and she looks in time in 61 % of the beats instead of 90 (Toon), 31 instead of 71 (Jelly). With three
   monsters nobody notices. With one she wins 89 % at first, 60 % after fifteen fights and 71 % after forty (Toon, same bodies): the step comes from
   that second, and the model's thumb needs longer than forty fights to make up for it.
3. Not the habit: it changes with every body, some three beats each. Knowing "ink sulks" helps at a horse or house, hardly here.

**What stays** (read from the server's code, not yet seen in a run): 90 stars and 2 of its stuff the first time that day; its lights in her hands,
given back; trust of its family, three hearts at most for one meeting; the memory "fight" for each of hers. Nothing in the land shows that it was she.

## What I would change (lane ring decides)
- **The bench decides, not the land.** A Hill against all three is the easiest large thing in the game, a Hill against one the hardest. A sign for
  whoever wins with one monster alone would give good players a reason to choose the hard way, without taking anything from the others.
- **Let the second of patience fade** from fight 10 to 25 instead of ending at once.
- **Something that stays outside:** a Hill that was beaten could greet her when she comes by, or lie down with its nose towards her.
