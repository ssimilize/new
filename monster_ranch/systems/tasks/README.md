# Tasks

Everything one can do for half a minute to a quarter of an hour. Nobody ever sees a list: the world shows it, one tries a size, and a wrong
body is funny and costs nothing. What there should be: `design/wild/ACTIVITIES.md`. Contract, cheat and budget: `design/wild/CONTRACTS.md`,
section tasks. State and API: the headers of `src/server/init.luau` and `src/client/init.luau`.

## What the player sees

| Kind | Sign | What one does | When it goes wrong | Feast |
|---|---|---|---|---|
| `boo` (anywhere) | the back of a grazing wild one | sneak up as a kitten, pop big behind it | it looks: it sees you, nothing happens | it jumps, giggles, drops a treat |
| `bridge` | a queue at a torn bridge | lie across as a house and hold; let go when it tickles | a small one splashes, a laugh shakes them off | they march over you |
| `keyhole` | a mouse before a wardrobe and a tiny door | slide the thing small, carry it in on your back, slide it big | who grows inside flies out like a cork | the mouse sits on it |
| `lookout` | two huge prints on a square | stand up as a hill, turn, tap what glitters (3 of 6) | too small: a stretch and a hop | marks on the map for what was found |
| `hole` | a light that blinks in a round black hole | three rooms, each shut by something in the wrong size | too big: a bump | out again in daylight |
| `race` | a snail with a flag | six hoops with ears, each as wide as the body it wants | the hoop shakes its head | confetti, the best time stays |
| `bedtime` | a house-sized sleeper in the road and a queue behind it | slide it only while its bubble grows, carry it to its bed | a pop throws it off your back | a blanket |
| `scales` | a crooked plank, a stone that looks to the heavy side | slide the things until they weigh what the snail laid down | it tips over to the other side; a bird sits down on it | the snail hops |
| `herd` | a crowd on a meadow, a pen with a heart | lead it one size bigger, or drive it two sizes bigger | too big: they run | they dance in the pen |
| `trail` | a warm print in the grass, a column of light | stand in ten prints in the body that made them | it tickles | who made them sits at the end and trusts you |
| `plug` | washing on a jet of steam | sit on it as a house | a horse flies, a kitten flies higher | the washing sails onto its line |

What a kind pays and how long it rests: `src/shared/Config.luau`, KINDS. Paid once a game day (24 minutes) for each place; played as often
as one likes. `Watch` wakes a resting place early when a player has nothing of some length (short, middle, long) or mood (calm, wild)
within 400 studs. Rows with `later = true` have rules but no face yet, so they stay shut.

## A new activity

1. A row in `KINDS`, one in `PLACES`. Look for free ground with `Land:Spots(land, "clear")` first.
2. What both sides must know as pure functions of the seed: `src/shared/Kinds/<Module>.luau`. The tenth time is another one: that is the seed.
3. `src/server/Kinds/<Module>.luau`: `Open` puts it there, `Tick` looks whether it is right, `Hint` says what somebody who knows the game does
   next (the evening bot and the specs play by it). The server never believes "done".
4. `src/client/Kinds/<Module>.luau`: a view (see the header of the client). `Thing` = something one can slide, `Walls` = what mount cannot
   walk through, `Ghost` = the white hand, `Count` = so many of so many.
5. `tests/<name>.spec.luau`: `World.new():Play(player, task)` solves it by its hints; and one that cheats. `preview/<name>.scene.luau` with `tests/Film`.

Something in the wrong size that only wants bodies to stand there needs no code on the server: a row in `PROBLEMS` and `client/Problems/<Name>`.
