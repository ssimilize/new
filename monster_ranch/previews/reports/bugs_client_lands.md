# Faults in the clients of land, toon, plush, jelly, wild, friends, nests, folk, village, dreams, clouds (independent reading, 25 December 2026)

**State at 03:48 UTC, 25 December:** all nine cases of `core/tests/bug4_lands.spec.luau` are green on the working tree, after the holders' mends. They ran in portions; the whole file in one piece ran out of its 420 seconds once and has not been tried again.

- 7 and 9 never had a run before the mend, so that they were faults rests on reading only.
- Case 5 was wrong as first written: it held on to parts that the Kit replaces. It is corrected. That the glass stayed behind before `1b72ffb2` is plain from the code (nothing moved it), but the corrected case never ran against the old code.
- Left over in 5: the glass runs one frame ahead of its lantern (up to 2 studs between them at 30 frames a second, only while it bows). The case allows for it. Small; it is for the holder of land to judge.
- 10 to 14 have no case. The message of `c6d0a6a1` says that 13 is mended; not checked here.

The table below is the first reading, before the mends. The reader mended nothing. Line numbers are from 02:35 UTC of 25 December; others edit these files, so go by the function name.

- **certain** = the case with the same number in `core/tests/bug4_lands.spec.luau` is red because of it (it says what should be true).
- **suspicion** = followed in the code, not run. Cases 7 and 9 are written, but films in Studio held all runs from 02:30 to 03:02 UTC, so nobody knows yet whether they are red. To see: `lune run scripts/runtime/worker -- core/tests/bug4_lands.spec.luau` (about four minutes, longer than the 170 seconds I had; so the file has never run in one piece).
- What ran: the red cases 1 to 6 and 8 and the control of case 2, in portions, headless on the mock engine. In 4, 5 and 6 the control lines before the red one passed too. Nothing was seen in Studio.

| Nr | What | File:line | Scenario | What goes wrong | Smallest cure |
|---|---|---|---|---|---|
| 1 | certain | `systems/folk/src/client/init.luau:134` (offer), icon at `:248` (places) | She presses the button at the lanterns and is in the cup. | The button keeps the trophy that means "join": an offer that stands is never renewed. She presses it again to be sure, and the server takes her out of the cup (the same press is "I have thought better of it"). The other way round the cross stays after she has left. | Remember the icon with the offer; when it changes, stop the offer and make it anew. |
| 2 | certain | `systems/nests/src/client/World/Nest.luau:64` (_plan) | She stands at her nest and opens an egg that lies in the cradle, without carrying it. | The egg is there twice: one in the show, a second one in the cradle with its button, until the server says it is born. The plan leaves out only the carried egg and the one that hops behind her. | Leave out the id of the running hatch as well. |
| 9 | suspicion, strong: case 9 is written, not run | `systems/dreams/src/client/init.luau:101` (open); `systems/dreams/src/shared/Ground.luau:379` (Friends) | In a dream she puts a friend down at a hole or before a ledge, as the README of dreams says ("lies over it", "his tail is the way up"). | The friend stands there, but nobody can walk on it: `Ground:Friends` is called only by `ride.spec`, nowhere in `src`. That way through the rooms would not exist. | In the step of the dream, give `ground:Friends` the rows of `global.Friends.out` of those who dream here, in studs of the slot. |
| 4 | certain | `systems/friends/src/client/init.luau:233` (look), `Pal.luau:58` | She rides, two friends sit behind her. In the album she presses "Ride" on the third friend. | The order is now third, first, second. The one that was second keeps its side and the first gets the same one: both sit inside each other on her back. On foot they run on the same side. | Where `pal.index` is set, set `pal.side` too. |
| 5 | certain | `systems/land/src/client/Lamps.luau:67` (glass), with `Golden.luau:259` | Somebody touches a lantern with a golden rim. | The lantern bows, its glass, its glow and its light stay in the air where they were. By reading the same for the cottage, the cane and the lamp in Plush. | While an act runs, the glass and the light follow the root of the lamp. |
| 6 | certain | `systems/wild/src/client/init.luau:584` (step), `Perch.luau:114` | A wild one floats on its string like a balloon; another player takes it into a ring or into her hands. | For everybody who looks on, the string, its button and the five flowers stay in the meadow, tied to nothing, as long as it is held. | `perch:Hide(row)` when the act is HELD. |
| 7 | suspicion, strong: case 7 is written, not run | `systems/plush/src/client/init.luau:613` and `Seek.luau:160` (_eyes) | The great sleeper of Plush sits up; somebody looks from Toon, 720 to 980 studs from the middle of Plush. | The slope and her head are drawn that far, her open eyes only up to 720: she would have no open eyes there, and the shut ones would lie on the pillow. | Ask for the eyes with the same distance as for the slope (`wide`). |
| 3 | certain | `systems/jelly/src/client/Frog.luau:142` (_mine) | A kitten has played a tune on the keys in the frog and he is to hum it. | The request is made in the frame itself, so the job of the lagoon waits for the server: no bounce in that frame, a warning, and from then on the job runs without protection and without being counted for the rest of the visit. | `task.spawn` around the request, as everywhere else. |
| 8 | certain | `systems/nests/src/client/World/Back.luau:149` (Step) | The camera is more than 140 studs from whoever carries an egg: a hill looks at herself from outside (165 studs), or somebody else walks off. | The egg, its straps and its bubble stop in the air and stay there until the camera is near again. | Beyond 140 studs place it without the swing, or hide it. |
| 10 | suspicion | `systems/dreams/src/client/World/Live.luau:184` (Tears), `shared/Body.luau:116` | Two dream together; the large one runs through a paper wall or leans the cracked wall down. | Only her own device tears it. For the small one the wall still stands, and she bumps into it. | Tell the others as an `Act`, or say in the README that it is meant so. |
| 11 | suspicion | `systems/toon/src/client/Float.luau:88` (Go) | She takes a balloon and, before the answer is here, something else takes her (a ring, a toy). | The client says no, but for the server she flies: every basket refuses her until the time of a whole trip is over, and the others see balloons over her head. | In this branch send `Float { on = false }`. |
| 12 | suspicion, small | `systems/plush/src/client/init.luau:471`, `Pals.luau` (Knit) | Somebody stands on the needle while she is in another land. | The knitting is kept and played when she next comes into Plush, with nobody there. Seen only by whoever is near the tower in those seconds (a first case for it stayed green). | Keep the time at which it began instead of counting from zero. |
| 13 | suspicion, small | `systems/clouds/src/client/init.luau:160` (wring) | She wrings a cloud, the server refuses. | The mark "I have heard it already" stays, so the next wringing of this cloud by somebody else makes no sound for her. | Clear `wrung` when the answer is no. |
| 14 | suspicion, small | `systems/friends/src/client/Screens/Album.luau:157` (feed) | She feeds a friend its favourite and turns the page within two seconds. | What the friend on the new page is doing is cut off. | Ask `now() == id` there too. |

## Thought to be faults and found sound

- The balloons over somebody who flies away: the body of a rider exists as long as she is in the game, so they go along.
- The sock of the great foot after a visit in a dream: it is so large that the land never takes it down, so it stays where it slid.
- Things that folk and village throw away with their folder instead of giving them back to the Kit: its list is weak, nothing stays behind.

## Read and found sound

- wild: Track, Far, Tuft, Body, Blanket. land: Stream, Hound, Express, Frozen, Litter, Rain, Drawn, Signs. plush: Mother, Lining, Slider, Wave, Cord. toon: Bell, Prints, Screen, Float.
- jelly: Hall, Sock, Night, Sugar, Sleepers, Hics, Heads, Glad, Jar, Bouncer, Show. folk: Sack, Beside, Blanket, Fire, Person, Baron, Den, Belt, Banner. village; clouds; dreams: Bed, Lids, Trouble, Memory, Wish, Sleeper, Lamps, Floor.

## Not covered

- Not read: land Sky, Glitter, Wall and half of Grass; jelly Face; folk Body; dreams' server; toon Stagelet; village Thought; most of the Album and the Book.
- Not done: no count after 50 crossings by a run (read only), no Studio, no two real clients at once.
