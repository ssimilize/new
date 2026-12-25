# Toon: what Toon Meadows asks of the hands

Page: `design/wild/lands/toon.md`, places `four corners`, `four dents`, wet stones. Ground and things are `land`'s; here is what one does there.

**One verb: be the right size at the right moment.** Every toy takes every size, and does something else with each.

| What | Where | What it asks |
|---|---|---|
| the hat cannon (SW, -552, 552) | `shared/Cannon`, `client/Shot` | climb in, it looks about by itself; press when it looks where you want to go (it goes off on the next beat, or when the fuse is down). A kitten flies 304 studs, a horse 190, a house 86 and sits in the muzzle with its seat. A hill does not fit: she sits on it like a plug, every beat pumps her higher, and then it is the cannon that flies, three times over, and comes down on its place |
| the balloon post (NW, -552, -552) | `shared/Balloon`, `client/Float` | hop into a basket, the wind blows once round the land, the thumb steers a little. Small is light: a kitten goes up to 150 over the ground, a horse to 92; a house sinks and after five seconds it bursts. Large ones take several (`POST.needs`): two lift a house, all four a hill, who hangs 30 over the grass until they have burst one by one. Who has too few holds them by the rope for half a minute, and rises as soon as she is light enough. Jump lets go |
| the gong stone (NE, 552, -552) | `client/Bell` | sounds as large as you are, everybody smaller within its reach hops. For a minute before a Hill wakes it trembles and leans to where that one lies |
| four dents (133..180, 359..398) | `shared/Dents`, server, `client/Prints` | stand in the print of your size: it hums for 20 s more. All four are a chord, alone (pour quickly) or with friends: everybody flies, 40 stars once a day |
| the beanstalk (-380, -85) | `shared/Stalk`, `client/Climb`, `server/Sky` | a leaf bends under you, and the leaf it would throw you to glints and sounds: pour yourself small and you fly up round the stalk, one leaf for each size you lose, one more when it was on the beat. A kitten that may only be a horse needs about 13 pours, a house 7 |
| the cloud on top (331 high) | the same | who comes up opens the flower for the whole land (2.5 minutes, 40 stars once a day). The small cloud beside it goes by weight: kittens rise, a horse stays, a house sinks, a hill sinks faster. Alone it goes home, up, after 25 s: whoever was on top has a lift for the others |
| the drawing board behind the inkwell (-222, 341) | `land` (`Kit/desk`) | the law of ink, shown without a word: climb out of the bath, run up the board and on through the air, along the paw prints that hang there, to the table with the golden nib, 63 studs away. Two seconds are just enough for a horse; whoever stops or looks down lands in the brook |
| the dog's rounds | `shared/Round`, `client/Under` | when he turns before he lies down, his back carries everybody round with it; whoever stands under him is blown out |
| five wet stones (lake) | `client/Prints` | each is a note; the first, third and fifth one after the other call Bolster: Cue `Toon.Chord` |

The server says who may be how fast (`Mount:Lend`), which dents hum, which baskets are empty and who hangs under a balloon. Flights are movement on
the own phone (near the stalk the server lends 170 studs a second for 4 s to whoever has just grown smaller); while a toy has her, `client/Tells` says to the server where she is, since Mount only tells what it moves itself.

The cannon, the stones and the gong are rows of `land` and move with `Land:Lay`; dents and balloons are put here, only while somebody is near.

| Crow Screen (SE, 575, 575) | `shared/Film`, `client/Screen`, `server/Reel` | every evening at 18:06 the bed sheet shows who did what in the land today, with their own monsters. Five bales are the benches |
| the house that leans on the dog | `client/Lean`, server | lean against him as a house and he rolls away for ten seconds; what lies under him is free |

## Not there yet
Played headless from end to end (`tests/client.spec`, `tests/hill.spec`), not seen in Studio. `Toon.Chord` is answered by `hills`: with ten hearts it calls Bolster from there, with fewer he stirs and yawns.
