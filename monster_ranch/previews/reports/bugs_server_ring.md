# Faults in the servers of ring, mount, big, powers, leap, hud, bag, friends (independent reading, 25 December 2026)

Nothing was mended. Line numbers are from 02:03 UTC of 25 December; others edit these files, so go by the function name.

- **certain** = the case with the same number in `core/tests/bug3_ring.spec.luau` is red because of it (it says what should be true). 14 red, 1 control (`ledger`) green.
- **suspicion** = followed in the code, not run.
- How the cases run: the real systems with mock players, no screen. Nothing was seen in Studio.

| Nr | What | File:line | Scenario | Wrong result | Smallest cure |
|---|---|---|---|---|---|
| 1 | certain | `systems/folk/src/server/Cups.luau:291` (Over), with `systems/ring/src/server/init.luau:705` (leave) and `Bout.luau:720` (Remove) | Two players meet in a cup. One presses Flee. | The ring belongs to nobody; whoever stayed gets no win. Cups expects to hear of the leaver while the other one still stands, but Ring stops the whole fight first. So a loser can take the win away by fleeing. The folk specs use a mock ring and cannot see it. | Ring says `fled = true` in the leaver's "Over"; Cups then gives the ring to the other one. Hold back "nobody" until both have been told. |
| 2 | certain, only in a fight that lasts more than 90 s after the first shake | `systems/big/src/server/init.luau:437` (lend: 90 s from the first shake) against `systems/ring/src/server/init.luau` (nobody holds the clock) | A hill is shaken smaller. She plays slowly (20 s a beat, the fight waits up to 40). | After 90 s the lights fly home in the middle: the wild one is a hill on the meadow and a kitten or house in the ring, and her borrowed lights are gone. From 8 starts 8 times. | While a fight runs, the clock of the loans from its foe stands still, or starts again at each beat. |
| 3 | certain | `systems/ring/src/server/init.luau:637` (out, `ctx:After(Config.LOAN)`) | The fight on the bridge: it has become smaller, she flees, and it plays with her again. | The timer of the first fight gives the lights back in the middle of the second: a horse in the ring, a house on the meadow. | Remember the timer for each player and key; a new fight against the same one cancels it. |
| 4 | certain | `systems/ring/src/server/init.luau:385` (hooks.size, `act == n`) | Her first one has sat down, 4 lights. She answers with the second as a house, thinks better of it, takes the third as a house. | "You need more lights for that." The second one keeps 3 lights although it is not in the ring; she can only be a kitten until the fight ends. | Set down every other one of her team that has a size, not only the one with `act == n`; count its lights in `hooks.most`. |
| 5 | certain | `systems/ring/src/server/init.luau:1157` (Duel, the yes) | A asks B for a play fight. A hides B. B says yes within 25 s. | The fight starts, although one has hidden the other (PEOPLE.md 1). | Ask `Hud:Hidden` again at the yes. |
| 6 | certain | `systems/hud/src/server/init.luau:167` (PlayerAdded) | A has hidden B. Both leave and come back. | The server knows it, the screens of both do not, until somebody else joins or somebody is hidden or shown. The one who joins is not "ready" yet in PlayerAdded. The client does not heal it: with nobody blocked on Roblox it sends nothing (`client/init.luau:560`). | Call `tell()` at `Kernel.PlayerReady`. |
| 7 | certain | `systems/big/src/server/init.luau:959` (Lend) | A has hidden B. B stands near A and lends her a light. | It is accepted. PEOPLE.md 1: every action that names another player asks `Hud:Hidden`. | Ask it there. `Ring.Lend` (`ring/init.luau:1128`) needs the same, that half was only read. |
| 8 | certain | `systems/friends/src/server/init.luau:964` (Whistle) | A second one that was set down beside her has hopped into the fight and answers as a house. She whistles. | It becomes a kitten in the middle of the beat, while the ring counts it as a house. | Refuse it while `Mount:Busy(player) == "ring"`. |
| 9 | certain | `systems/ring/src/server/init.luau:933` (Duel) and `:236` (enter) | A asks B; B is taken by something else (a seesaw, a hug) and then says yes. | `Ring.Began` goes out for A, then B is refused: no fight and no `Ring.Over`. By reading: A's count of fights rises, and work uses up a fanfare for it (`work/src/server/Tower.luau:122`). | Ask `Mount:Busy` of both first; publish Began when both are in. |
| 10 | certain | `systems/ring/src/server/init.luau:70` (asked), with `systems/folk/src/server/Asks.luau:118` (Wave) | B waves off A's question. A second later C asks B. | "Somebody is asking already.", for up to 25 s: folk has forgotten the question, ring has not. | Folk tells ring when a question ends, or ring leaves this check to folk. |
| 11 | certain | `systems/mount/src/server/init.luau:512` (Foot) | Q rides behind P. P gets down and goes on foot. | Q still sits "behind" somebody on foot. Climbing up behind such a player is refused. | In `Foot(on)` everybody behind her gets down, as in `Take`. |
| 12 | certain | `systems/big/src/server/init.luau:880` (Play, end) | Pool 3. She borrows 5, lends 5 to a friend, then plays a round (kites, plays, care). The borrowed ones fly home during the round. | After the round she has -2 lights until the lent ones come back: more lights in the world than there are. Found by the ledger. The hills end a round with "stay" and are not touched. | Call `fit(player)` at the end of every round, not only for "stay". |
| 13 | certain | `systems/big/src/server/init.luau:424` (fit) | She leaves a light at a friend's gate, borrows 5, lends 5 on; the borrowed ones fly home first. | The light at the gate is counted back into her hand although it still burns there: 3 free of 3 instead of 2. | `and not loan.sky` in that condition. |
| 14 | certain | `systems/leap/src/server/init.luau:182` | Any flight from a seesaw. | Nobody can ever earn the memory "seesaw": `Friends:Remember` gets the key of the body instead of the id of the monster. | `local _, id = Friends:Of(lead)`, as powers does it. |
| 15 | suspicion | `systems/ring/src/server/init.luau:1013` (welcome) | A has hidden C. A helps B in a fight, then C joins too. | Only the owner of the fight is asked, so A and C stand in one fight. | Ask for everybody in the fight. |
| 16 | suspicion | `systems/folk/src/server/Asks.luau`, Swaps | A question or a swap is running; one hides the other. | Folk does not listen to `Hud.Hid`, so it runs on (PEOPLE.md 1 says it ends). The rule is from 01:25 UTC today; it may be on its way. | Listen to `Hud.Hid`. |
| 17 | suspicion, rare | `systems/mount/src/server/Noses.luau:138` (Gone) | Player 12 leaves; a pair with player 123 is close. | The text "u12" is found in "u123": that pair is forgotten and its kiss is told once more. No light is paid twice. | Compare whole ids. |
| 18 | suspicion, small | `systems/hud/src/server/Pals.luau:49` (_said) | A long server with many visitors. | One entry for each pair stays for ever; `paid` in mount's Noses as well. | Clear them in PlayerRemoving. |

## The ledger

2,000 random actions of four players: sizes of their own monsters and of things, lending, wild fights, helping, play fights, swaps, powers, riding, going on foot, whistle, team, rounds, being taken, leaving and coming back. After every action: nobody below 0, no more lights than pools and loans allow, taken by "ring" exactly while in a fight. At the end: every light home, every thing its own size, nobody taken, no wild one held.

- The spec plays three fixed seeds (6,000 actions), all green. While it was written about 30 more runs were played; one of them found row 12.
- The rounds and the dream in it are stand-ins (`Big:Play`, `Mount:Take`), not the real hills and dreams. Lights left at a gate (row 13) are not in it.

## Read and found sound

- A fight ends when nobody answers, when the other one leaves in each phase, and when both wait. Wild does not take away one that is held.
- Dizzy clocks stop in the ring and in a round.
- What a client sends is checked for type and range before these systems see it.
- Every `GetSystem` in these eight systems is declared; every topic they listen to exists.

## Not covered

The real dreams together with a fight; RING.md against the numbers of `Rules`, `Brains` and `Tricks`; the client files `Doors` and `Stand`; anything on a screen.
