# Faults in plays, care, warm, kites (strict outside reader, 24 Dec 2026)

Third version, 25 Dec 00:45. The cases of `core/tests/bug5_plays.spec.luau` are numbered like the rows. **Certain** = the case was red on a copy of the
code of 22:26 (fbb4d665, the state in which this was read). **Green now** = the same case passes on the mended code. Where it was not red on the copy, the row says why.
One row (18) is open. `BUG5="18." lune run scripts/runtime/worker -- core/tests/bug5_plays.spec.luau` runs the cases with "18." in the name.

| No. | System, file:line (22:26) | What the player sees | How it happens | State | Smallest cure | Case |
|---|---|---|---|---|---|---|
| 18 | hills `src/server/init.luau:256-279` (`photo`) with plays | On the lawn, while a Hill elsewhere is being photographed: she suddenly has 8 lights, and 90 s later none of the round. In Hot Big the ball in her hands can no longer make her large, until the match ends | `photo` gives its round to every helper whom Mount does not hold, and plays does not hold her with Mount. `Big:Play` overwrites a running round; `Big:Play(player, nil, "stay")` then ends whatever runs. Care gives its lights again by now, the lawn gives them only in `_in` | **OPEN, certain: red on the code of 00:16** (after "stay" she is in the match without a round). The case does to Big what `photo` does; no whole Hill is played in it | `photo`: leave out whom `Big:Givers` says is in a round, and look again later; or `Big:Play(nil, why)` ends only a round of the same `why` | 18 |
| 1 | plays `src/server/Lawn.luau:172` (`Out`), `211-249` | Fetched from the lawn into a dream, a Hill or a fight, she is made small in there and a second later her lights are gone | `Out` ended whatever round ran; for 1.2 s `Lawn:Size` still set her size | certain (0 instead of 1: made small); mended 1da6ab82, green now. The half with the lights ran out of time on the copy | - | 1 (two) |
| 17 | plays `src/shared/Config.luau` LAWNS | The game of Toon cannot be reached: its grass hangs some 45 studs over the meadow | It lay a third on the sleeping dog, and `Rules.lawns` takes the highest of 60 points (told by the lane start; Plush lay on a bed that walks) | reading (the copy cannot run a phone); mended, Toon now lies at 80, 415: green, one runs onto it; Plush and Jelly green at 23:08 | - | 17 (three) |
| 2 | kites `src/server/init.luau:215, 341-358` | Whoever puts the phone down on a peg is paid 4 x 130 stars a hill and day | A horse hangs in the middle lane, things touch her by themselves, one touch made the minute count | certain: 520 stars for nothing; mended c43dec9b, green now: 0 | - | 2 |
| 3 | warm `src/server/init.luau:128-135, 154-160` | Whoever merely stands on the square is carried off without being asked and gets 433 stars, every 114 minutes | `rise` lifted everybody within 165 studs, also cooks at the pan of g_toon_1 | certain: carried, 433 stars; mended ae7fd3b0, green now | - | 3 |
| 5 | care `src/server/init.luau` `thank`, `PlayerRemoving` | The line breaks during the breakfast; back a minute later she finishes it with the others and gets nothing more, no treats either | Leaving marked her as paid, whatever the amount was | certain: 70 stars instead of 180; mended ece70ce1, green now: 180 | - | 5 |
| 4 | plays `src/server/Lawn.luau:391-396` | She comes for the last round, gets a third, and the next whole match pays a tenth | the day was marked as paid whatever the amount was | certain: 105, then 32 for a whole match; mended 1da6ab82, green now: 105, then 288 | - | 4 |
| 9 | plays `src/server/Lawn.luau:390` | Whoever does nothing is paid the whole match | being flung and hopping back counted as running | reading (the copy cannot run a phone); mended 1da6ab82. The lane plays reports its case green (65452906); mine ran out of time | - | 9 |
| 6 | care `src/server/init.luau` `choose` | They have just finished, and the giant stands there needy again | The sun rose while they played, the care kept the old one | reading (on the copy the case did not get as far as the sunrise); mended ece70ce1, green now | - | 6 |
| 7 | care `src/server/init.luau` `gather` | In somebody else's round she suddenly has 4 lights, and none of the round when she leaves the ring | asked only `Mount:Busy` | certain; mended ece70ce1, green now | - | 7 |
| 8 | care `src/server/init.luau` `rings` | After a fight inside the ring she has no equal lights | `rings[player]` stayed set | certain; mended ece70ce1, green now | - | 8 |
| 14 | kites `src/server/init.luau:295` | A peg takes the lights of the round she is in | asked only `Mount:Busy` | certain; mended c43dec9b, green now | - | 14 |
| 13 | kites `src/server/init.luau:427-462` | Two who have hidden each other rub noses and give each other a light | nobody asked `Hud:Hidden` | certain; mended c43dec9b, green now | - | 13 |
| 11 | plays `Lawn:_look`, client `Games/Hot` | On a slow phone she is out of the game after a sneeze | the cushion lies outside the rim, she had 1.2 s to come back | suspicion (never red; my case did not get her thrown, it has been rewritten and waits in the line); mended 1da6ab82 with a case of its own in `client_faults` | - | 11 |
| 10 | plays `src/server/Games/Relay.luau:235-243, 284-291` | The runner changes in the middle of the lap | `_who` counted over the shorter list when the next one walked off | suspicion; mended 1da6ab82, reading only (the relay is not in `Config.GAMES`) | - | - |
| 12 | warm `src/shared/Config.luau:33` | The star stands 15 s too long over the land | 1440 instead of `Lands.DAY` | certain; mended ae7fd3b0, green now | - | 12 |
| 15 | warm `src/server/init.luau:320` | Several who come late fly up inside each other | the same seat for everybody | reading; mended ae7fd3b0, reading only | - | - |
| 16 | care `src/server/init.luau` `play` | The finger points at too few berries when somebody has joined | `hands` changed without `news` | reading; mended ece70ce1, reading only | - | - |
| 19 | care `src/server/init.luau` `gather` | A hill that only walks through the ring (110 + 30 studs) of a giant that still asks is suddenly small: 4 lights | the ring takes everybody at stage "asks", not only who does something | question, not a fault: is that wanted? | give the lights at her first deed | - |
| 20 | kites `src/server/init.luau:126-127` | On some days the breeze of the day does not come | it is skipped when a storm wind or its rest covers its window of 59 s | suspicion (small) | let it come as soon as the hill is free | - |

## Looked at and found sound

- Leaving in the middle: plays (ball, throw, flight), kites (rope, `left`, `met`), warm (ride, seat), care (berry, thorn) are cleared on the server.
- Paid twice: the day is written before the bag in plays; coming back to care is paid the rest only, also on a second server.
- Lying phone: place and NaN on the peg, lines, stars caught in the clouds and `took` are bounded.
- Clients: Mount is given back when the game, the ride or the scene is cleared; care, warm and plays drop their films; the folk of a lawn are cleared before the game reads them.
- Not opened yet: care, warm and kites ask Opening.
- Changes of 22:30 to 23:05 read again: `owed` rounds, the pay by parts, seats, `made` on the peg. Nothing new found.

## Not covered

- Nothing was seen in Studio: whether frames hold on a phone, reduced motion and pictures are not judged.
- Twelve at once was reasoned, not run. An hour of play was not run: that nothing grows was read only.
- No case for soup, football and relay; they are not in `Config.GAMES`.
