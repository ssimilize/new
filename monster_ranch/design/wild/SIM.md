# Thirteenth round: six hearts for the first Hill (24 Dec 2026)

`design/fathom/economy.json`. Regular 2 x 26 min a day, casual 15 min, heavy 3 h. Hours are hours *played*, d = the player's own days. Nobody has played any of this.

**New in the model**
- A land's own Hill asks for six hearts, one more for each land that has had enough, ten at most (`Rules.needed`; the lead's decision, D161). Round twelve had ten.
- **The first gong is played by everybody at minute 20,** as the story asks. Before, the simulated player rode past it and learnt how to call a Hill only at hour 2. So the hours of round twelve below hour 10 were wrong in both directions; the comparison here is made anew, with the same model.
- What is left of a patch counts for its own land, and silver opens at ten hearts, as in the code.

## Six or ten

| | regular | casual | heavy |
|---|---|---|---|
| **first own Hill, six** | **1.0 h, d2** | **1.3 h, d6** | 1.3 h, d1 |
| the same with ten | 3.2 h, d4 | **8.0 h, d32** | 1.6 h, d1 |
| **own hill (eight lights), six** | **3.9 h, d5** | 6.0 h, d24 | 3.4 h, d2 |
| the same with ten | 6.5 h, d8 | 8.0 h, d32 | 3.9 h, d2 |
| patch of the first three lands full (ten hearts each), six | d6, 7, 8 | d77, 98, 119 | d2, all three |
| the same with ten | d4, 8, 11 | d32, 55, 73 | d1, 2, 2 |
| longest wait for something new to h 12, six / ten | 35 / 52 min | 30 / 30 min | 28 / 41 min |
| waits over 2 h after h 12, six / ten | 12 / 11 (130 days) | 3 / 2 (130 days) | 10 / 10 (60 days) |
| runs of 7 days and more without a first time of a kind, six | d61 (17), 79 (7), 87 (26), 114 (13) | first d61 (7), longest d83 (19) | d44 (13) |
| the same with ten | d61 (17), 86 (27), 114 (13) | longest d81 (24) | d44 (13) |

The core's "hour 5 to 7" is now "hour 4 to 6".

## Is there a hole later?

**Six hearts open none that ten did not have.** The late quiet stretches are the same. What shows:
1. **Days 8 to 23, regular (hour 6 to 20):** no heart is left in any open land, the next light comes with the fourth land. Caps and weathers carry these days, the patches do not (with ten: from day 11).
2. **Nobody but the heavy player sews silver by hand.** Holes in one go, the Hill called again, the wonder: 0 of 9 each after 130 days (regular) and 200 days (casual), with ten hearts 0 to 1. What comes by itself (families of a stuff, somebody born there) does come. So the silver has no pull of its own, whatever the gate.
3. **The casual player leaves four hearts lying in Toon for 71 days** (its patch is full on d77, with ten on d32). Partly the model: it goes back only when no newer land is left. In the game the light on her shoulder shows the pieces of the land she stands in.

The reason to fill a patch is missing at the tenth heart, not at the sixth.

## With the cord of the land and the lessons of the silver (25 Dec, D162, `NUMBERS.md` 22 E)

"Greedy" always does what is new soonest. "Wants it" is an assumption, not a result: she pulls a cord whenever she may, and a silver piece by hand is worth eight small new things to her.

| | regular (130 d) | casual (200 d) | heavy (60 d) |
|---|---|---|---|
| first cord hangs and is pulled | 4.7 h, d6 (the next d7, 8) | **19.4 h, d77** (d98, 111) | 3.7 h, d2 |
| the same if she fills Toon before the second land | 1.8 h, d3; second light 3.4 h instead of 2.8 | 5.6 h, **d22**; second light d38 instead of d15 | not run |
| silver by hand (holes / Hill), greedy | **0 / 0 of 9, as before** | **0 / 0, as before** | 5 / 5, as before |
| the same, wants it | 9 / 8; the first three lands by d9 | 5 / 5, from d79 | 5 / 5 |
| what wanting it costs | twelve lights d19 instead of d15, page 100 d27 instead of d25 | page 100 d187 instead of d167 | nothing |
| silver "wonder", greedy: before / now | 0 / 1 | 0 / 1 | 5 / 5 |
| treats a day without a cord / pulled daily, d8 to 23 | 7.9 / 10.5 | 2.9 / 2.9 (no cord yet) | 5.7 / 9.9 |
| the same later | d61 to 100: 7.0 / 11.5 | d121 to 200: 2.5 / 6.3 | d24 to 60: 1.4 / 5.5 |

- **The lessons alone do not make a greedy player sew by hand.** Seven minutes in one piece always lose against a page in 90 seconds. At four times the worth of a small new thing she rides the holes in every land, at eight she calls the Hill too. Whether the grey shadow is worth that much only real players can say.
- **Days 8 to 23, regular:** every day still has one to six first things, mostly two or three and nearly all of them caps, and no heart is left. The cord adds about one wonder an evening (7 % of her time), always one of the same three. Silver by hand is over by day 9 if she wants it. So the cord is a habit for these days, not news; the next news is the fourth land (d23).
- **Treats:** five a day are harmless. No goal comes earlier; nearly all of the extra ones flow over and become stitches (regular about 340 in 130 days).
- **The joined holes** save a horse 1 second a way, a house 4, a kitten 9 of 39. The Hill's round (44 studs a second, a horse has 60) saves none. Both are worth seeing, not worth minutes.
- **One server has room for about three wonders an hour.** With one hand for each cord and ten owners there, 12 of 100 evenings of 26 minutes bring the own one, with all hands together 98 (57 of 100 for evenings of 15 minutes). Counted by a small model of its own, not by the players above.

## Ten threads, the loud weeks, one table of pay (25 Dec, D163 to D165, `NUMBERS.md` 22 F)

**The cord with strangers.** A small model of its own: servers with 3 or 8 strangers who have three to ten hearts a land, each on for 26 minutes, half of them lay a hand on each cord; the casual player comes for 15 minutes with the hearts of her day.

| | alone | 3 strangers | 8 strangers |
|---|---|---|---|
| **patches laid together** (22 F.23): first cord under her hand, middle / nine of ten | never before her tenth heart | **d4 / d8** | **d4 / d9** |
| evenings of the first four weeks with one | 0 | 52 % | 37 % |
| wonders an hour on the server | 0 | 2.0 | 3.3 |
| each hand lights only its whole *kinds* (as built on 25 Dec): first cord | never | d13 / d24 | d6 / d14, only when somebody has a full patch |
| evenings with one / wonders an hour | 0 | 9 % / 0.8 | 20 % / 1.7 |
| before D163, one full patch needed: wonders an hour | 0 | 0.8 | 1.6 |

- With 8 strangers she gets *fewer* own cords than with 3: the queue is full, and the rest of eleven minutes is the ceiling.
- A full patch stays worth something: in 26 minutes with one other person 100 % against 51 % with six hearts and 24 % with three; with eight others the difference is gone.
- **The laziest abuse:** people who stand at the cord with next to no hearts. Eight hands with two hearts each make it in 28 of 100 cases, four with three hearts in 4. Nobody gets more than one wonder and five treats a land and real day for it, and the server not one wonder more, because the rest decides. So the entrance may stay low: one whole heart (one, three or six as the entrance: 3.3, 3.3, 3.1 wonders an hour).

**All three together.** In the big model the casual and the regular player have a hand on a falling cord every second day from their first Hill on: an assumption taken from the table above.

| before (D162) / now | regular | casual | heavy |
|---|---|---|---|
| first cord under her hand | d5 / **d1** | d76 / **d7** | d1 / d1 |
| stars a day, d8 to 23 | 1,911 / 2,102 | 622 / 706 | 5,900 / 5,800 |
| **treats a day, d8 to 23** | 7.8 / **12.1** | 2.9 / 3.3 | 6.4 / 11.7 (first week 14 / 31) |
| home step 7 / 10 | 12.3 / 12.0 h, 51.9 / 48.0 h | 15.1 / 13.6 h, not in 100 d | 10.7 / 10.0 h, 40.7 / 36.1 h |
| twelve lights | d14 / d13 | d59 / d53 | d7 / d7 |
| Small Cup open, first played | after d56 / d28, d30 | d56 / d28 | after d30 / d28 |

- **No hole.** Nothing comes later except the casual player's first dream (d37 / d45: she has more to do before it).
- **One flood, a small one: treats.** Without the treat for a second reason (22 F.35) the regular player has 8.7 a day, without the flowers of the cord 13.4: so it is the second reason. Once a real day instead of at every meeting gives 8.9, and 15.6 instead of 31 in the first week of the heavy one. Proposed, not changed.
- **Days 8 to 23** have new large things on day 14 and 21, and the champions come back (d16). The regular player still meets the giant and the night only on paper: like all greedy ones she never picks a block of seven minutes.
- **Guesses in it:** half of the meetings with a second reason (0.6 treats a meeting), a leap with its way 45 s.

## The rest

| | regular | casual | heavy |
|---|---|---|---|
| he gets up and walks | 1.2 h, d2 | 1.2 h, d5 | 4.8 h, d2 |
| step 5 / 6 / 7 of the home | 4.2 / 7.1 / 12.8 h | 4.5 / 8.3 / 15.1 h | 6.0 / 7.6 / 11.3 h |
| step 8 / 9 / 10 | 20.3 / 32.9 / 51.6 h, d60 | 25.9 h, d102 / 47.1 h, d187 / not | 17.3 / 26.8 / 41.6 h, d14 |
| twelve lights | 12.9 h, d15 | 15.1 h, d60 (was 19.6) | 22.0 h, d8 |
| page 100 | 21 h, d25 | 42 h, d167 | 66 h, d23 |
| page 200 | 74 h, d86 | 48 h, d191 | not in 60 days |
| full book | 132 h, d152 (was d159) | not in 200 days | - |

The heavy player walks late because he takes three Hills first and the home after them.

## Guesses

- The simulated player is quick: he calls the first Hill in the first minutes of the second evening, DAY2 has it at its end (about 1.6 h). An hour either way is noise.
- A cap is 200 s, a dyed place 190 s. All 62 sleepers fly here. One guest a day, a second after a heart, is a wall here and only a light in the game.
- **Not in the runs:** noses, stamping, what a law does to a fight, the cub in its Hill's weather, what a picture or a scarf is worth to somebody.
- `fathom sim` is the run of 30 days (`design/fathom/sim/REPORT.md`); numbers beyond d30 are from longer runs with the same file.

---

# What still holds from the earlier rounds

Tables of rounds two to eleven are in git (98b96b52, 8afa2f51, 0d9fb951, cfec3a7c, 9ecf8a8e, ab0b0f00, 5f484bca); where they differ, the hours above count.

**Twelfth (the cap brought forward, guests of three days)**
- Its hours are replaced above; the tables are in git (f82f27d6).
- Eighteen guests who move every three days pull a small player away from his land: the light shows a heart first, a guest once a day, a second one after a heart.
- What opens by the calendar goes first on its day, else Suction Night comes three weeks late.
- 64 flags (kind x law) were gone on d57, 690 stripes on 69 places are not.
- The late calendar does not hold: giants, wonders and the belt lie unused by the regular player, who always takes the nearer thing. The heavy one lives after hour 12 on camp fires and dyed places.
- Stars rise to about 34,600 around d60, before the last step of the home, and are gone on d90.

**Eleventh (sleepers, blankets)**
- Without caps the regular player waits up to 120 minutes for something new before hour 12, six times.
- Units never hold a step of the home up, stars do; stars never pile up for long.

**Eighth to tenth (later starters, dreams sew, the Baron, the hem)**
- Later starters keep step with the release (own hill 3.9 h regular, 5.3 h casual; before section 21). Dreams fill 36 % of the casual one's hours 8 to 12 then, 20 % now.
- The first dream of a day sews a quarter heart, four a land, beside the eight of golden friends. One limit for both left the casual later starter's third Hill open for 60 days.
- Without the press's hand on the purse a regular player had step 7 at 17.5 h instead of 12.1.
- The hem costs the regular player no step. The heavy one sews 12 to 18 stitches a day.
- The Baron's problem, one part an evening, is played in every new land when it comes first: the time is there, not proof that people want it.
- The first release alone (round six): one kind of play alone ends at six lights, any two reach the own hill, first empty run of the mixed player d35.

**Seventh (buyers, latecomers, 130 days)**
- Regular: Hills 4 to 9 on d22, 43, 64, 85, 106, 127; no three empty days to d126; without counting clothes six from d57. Something new on every day of the cup week.
- The first evening of a later starter does not drown: 114 to 119 new things on day 1, 114 at the release.
- Clothes first costs the regular player nothing. The casual one had step 4 at 10.0 h with a piece from each tailor, 3.0 h with one a day in all.
- Film City: nearly all of it fell on d105 and d106; Fathom's texts and the two cup beats were mended.

**Sixth (clouds, clothes)**
- The second week holds for the regular player; the casual one meets the clouds only with the own hill, in his third week.
- Whoever chases every piece of clothing dreams 42 % of hours 50 to 70.

**Fifth (calendar, twelve chances)**
- Any two of the four kinds of play are enough for the own hill; one alone ends at six lights. For builders everything waits for step 7.
- Land four on d21 comes in time. All nine lands at once would leave the regular player without news from d81.
- After the book is full (now d145) nothing one-off is left.
- `homecoming` counts once each real morning; after the 48 works it brings nothing new.
- The own hill hangs on how eager the player is: about 4 to 5 h is the honest range.

**Fourth (four sources of light)**
- The locked lands are the only real brake on making friends; trust alone is none.
- One more land is worth about 2 h to the regular player and 3.3 h to the casual one.
- Full pay for 15 waves a day closes the endless bell without moving any other time.

**Third (the home)**
- Units never hold a step up, stars do.
- The purse is never hopeless and never enough for all wishes; from about hour 25 a modest evening is free.
- Kittens as the only workers hardly slow the steps: who is big tonight matters little for them.

**Second (hearts, eggs)**
- The egg clock, wishes and bed eggs decide when the book is full, not the families.
- One rule that pays for a single goal draws the simulated player to that one thing. Shares of time are the softest numbers here, days to a goal the firmest.
- As built, `systems/nests` (`HEAT`) warmed the egg faster beside a house or a hill. That is not in any run.

**Always:** greedy players without taste, friends or seasons. Read times as "about", an hour either way, more after day 60.
