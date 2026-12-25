# Faults in the client halves of hud, story, mount and big (independent reading, 25 December 2026)

Nothing was mended. Line numbers are from about 02:30 UTC of 25 December; others edit these files, so go by the function name.

- **certain** = a case in `core/tests/bug4_hud.spec.luau` is red because of it (it says what should be true), and a control beside it is green.
- **suspicion** = followed in the code, not run.
- **suspicion, strong** = followed on both sides and no guard found, but its case could not be run (see "The spec").
- The cases run the real systems on the mocks (rows 4 and 5: the hud alone). Nothing was seen in Studio.
- The whole file takes longer than the 170 s of one run on this PC today. `ONLY` in its head runs the cases with one piece of a name.

| Nr | What | File:line | Scenario | What goes wrong | Smallest cure |
|---|---|---|---|---|---|
| 1 | certain | `systems/ring/src/client/init.luau:287` (begin), `systems/hud/src/client/init.luau:1204` (quiet "page"), `systems/hud/src/client/Screens/Photo.luau:120-123` | She asks a friend for a fight (he has 25 s to say yes). While she waits she opens the map, the album, the book, the settings or the photo. He says yes. | The fight runs under the open page: nobody closes it, and the page hides the ladder, the power and the way out. In the photo the glass over the whole screen takes every tap as well. She loses beats until she closes it by herself. Red with the map and with the photo. (The evening and the round have the same fault: `bugs_client.md` 1.) | When "fight", "film" or "hold" is set in `Hud:Quiet`: close the page of the Router and `Hud.Photo`. |
| 2 | certain | `systems/story/src/client/Seam.luau:89` (Thread), `systems/story/src/server/Plush.luau:213` (Step) | Plush, first step: she has the red thread in her hand, takes a step over the border into Toon (a ranch on the west side stands there) and comes back. | The server has forgotten the thread and says nothing. Her screen still shows it in her hand, so it is not offered again, and no paw ever comes. She can only get out of it by going more than 1000 studs from the middle of Plush, or by leaving the game. After a caught tear the same: the end lies at the tear, but the server expects her one tear earlier and refuses. | `Plush:Step` tells "spilt" when it drops a row (as `Jelly` does), and the client then clears `held`, `caught`, `post`. |
| 3 | suspicion, strong; case written, not run | `systems/story/src/client/Lambs.luau:321` (_clear), `systems/story/src/server/Fluff.luau:76` (Step is empty) | Fluff (opens later): three lambs on her back, a ride to another land, and back. | Her screen has forgotten them and shows them in the fur again. The server still has them on her back until she leaves the game: every tap on the fur is refused, the pen is not offered. The story of the land stands still. The head of `Fluff.luau` promises the opposite. | `Fluff:Step`: outside the land, `carries[player] = nil`. |
| 4 | certain | `systems/hud/src/client/Screens/Map.luau:446` | The twin egg waits for her and she opens the map; or she looks for the cloud with ears. | The map draws `x, z` of the pin and never asks its `at`. The twin egg gives `x = 0, z = 0` (`systems/chords/src/client/Twin.luau:107`), so its pin always lies in the middle of Toon. The one of the cloud (`Eared.luau:58`) stays where the cloud was at first. | Ask `mark.at()` first, else `x, z`. |
| 5 | suspicion, strong; case written, not run | `systems/hud/src/client/Screens/Map.luau:35` | On a PC: she opens the map once in a large window (1920 x 1080), then makes the window small (800 x 600) and opens it again. | The map keeps the size of the first opening. Book, photo and settings beside it lie partly or wholly off the glass; the settings cannot be reached any other way. Phones are not hit, they are always sideways. | Measure `Kit.Screen` at each opening and build again when it has changed. |
| 6 | suspicion, strong; case written, not run | `systems/hud/src/client/Screens/Photo.luau:80-86` | She sits behind a friend and opens the photo; the friend rides on. | The place is read once, at the opening. The picture stays at the empty meadow, she is carried out of it. | Read `Mount:Place()` in `film` each frame. |
| 7 | suspicion, bites with the 7th hat | `systems/friends/src/client/Screens/Album.luau:618` | She has more than six hats. | The tray is four rows high (16 places), but ten coats and up to 48 hats go in: the rest cannot be reached. Each "Dress" builds the tray again, so it jumps to the top. Only one hat can be had today. | Height from the number of things in it. |
| 8 | suspicion | `systems/hud/src/client/World.luau:216` (Offer) | A system offers again under the id that is shown, and takes it off before the next look. | `Prompted` stays set for ever: E, Y and the touch on things stay dead. All who call it today take the old offer off first. | Clear `World.Prompted` when the shown one is replaced. |
| 9 | suspicion | `systems/hud/src/client/World.luau:89` (best) | An offer has only `at()`, and it is nil at its first look. | `x` is nil in the sum: the look at all offers fails each time, for every system. When `at()` becomes nil later, the prompt stays at the last place. | No place: leave this offer out of this look. |
| 10 | suspicion | `systems/hud/src/client/Screens/Map.luau:205` | Four friends and the button "Call" on a phone of 568 points. | The second column loses about 8 points at the edge; a fifth friend is never shown. | One row more, or a narrower second column. |
| 11 | suspicion | `systems/hud/src/client/Finger.luau` | She holds the stick or a key quite still for more than 3 s. | No new event comes, so the hint "how to walk" can come back while she walks. | Ask whether she moves, not when the last event was. |
| 12 | suspicion | `systems/story/src/client/Swing.luau` (_bites) | She taps the rope and changes size or walks off before the server answers. | It is not looked at again: she is pulled to it from wherever she is, in the wrong size too. | Ask distance, size and `Mount:Busy()` again after the answer. |
| 13 | suspicion | `systems/hud/src/client/Screens/Settings.luau` | "Show me" or "Let folk ask" fails on the server (too fast, no connection). | The switch stays as she has tapped it, the server has the old value. | Put it back when the answer is no. |

## The spec

| Case | Fault | Control |
|---|---|---|
| a fight that begins while Hud.Map / Hud.Photo is open has its ladder | red, red | green (no page open) |
| thread: the paw comes after a step over the border | red | green (without the step) |
| a mark that says where it is with a function | red | green (a fixed place, same case) |
| lambs: the pen takes them after a ride to another land | not run to the end (once, in an older form, over 170 s) | not run |
| the buttons beside the map lie on the glass when the window has become smaller | not run | not run |
| the photo of who sits behind a friend goes along with him | not run | not run |

From 02:29 UTC on the runner was held for films in Studio, so the last three cases never had their turn. To run one: put a piece of its name into `ONLY`, then
`lune run scripts/runtime/worker -- core/tests/bug4_hud.spec.luau`. Rows 3, 5 and 6 are certain when their case is red and its control green.
For row 3 half of it is known: `systems/story/tests/fluff.spec.luau` shows that the server refuses while three are on her back.

Not run: the same with the album open (same way through the code), and fifty openings of five screens.

## Read and found sound

- hud: Pals, Answer, Places, Gift, Wishes, Trick, HillRows, Choice, Team, Weather. The trays of hold, home and folk keep nothing inside that is lost when they are built again.
- mount and big: Eye, Trail, Feel, Rooms, Touch, Lights, Fill, Glow, Rim. Things that nod, lean or turn to glass are given back, also when the land has put them away.
- story: the films of the first evening, Skip, Pour, Hop, Bloom, Lion, Washing, Bay, Whale, Street, Tub, Pond, Pool, Puddle, Plate, Pea, Treads. Every sound in them is a single one; the dusk under the cloth and the night of the counted lambs are given back when she leaves in the middle.
- The tub of Jelly does it right (the server says "spilt" at the border): rows 2 and 3 can copy it.

## Not covered

- mount `Body` only half, hud `Painter`, `Letters`, `Shape`, `Weave`, story `Most`, `Flock`.
- The app in the background for a minute, and 100 friends in the album: read only where they touch these files, not run.
