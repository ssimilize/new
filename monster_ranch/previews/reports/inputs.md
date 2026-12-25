# Everything with one thumb, with a pad alone, with keys and mouse?

Read and tried on 25 Dec 2026, 01:00 to 01:45Z, by somebody who did not build it. The wild set of `content/Release.luau`. Headless only: nobody
has held a phone or a pad. **proven** = a red spec shows it, **measured** = sizes read off the running client at 568 x 320, **read** = seen in the
code only. Points are points of the glass, 0, 0 upper left. `x/y.luau` is short for `systems/x/src/client/y.luau`, `init` for `init.luau`.

## The short answer

- **Phone, one thumb:** everything can be reached. One extra cannot: zoom in the photo (needs two fingers). Two things are in the way of a
  thumb: the prompt may hang under the thumb that walks (proven), and the smallest size at home is 34 points (measured).
- **Pad alone:** no. Building at home cannot be begun and does not work (proven); the evening opens only while her power rests (proven); the look-out cannot be won,
  the hero in the wardrobe cannot be turned round, the photo cannot zoom (read).
- **Keys and mouse:** everything can be reached; without the mouse not (building, look-out, wardrobe). What conflicts is small: chat letters that reach three kinds of play, and E at a mouse hole.
- **In the middle of something:** a second finger spoils two kinds of play (proven), a pad that goes away leaves the picture spinning (proven).

## 1. Faults, worst first

| # | What happens | Where | Smallest cure | How sure |
|---|---|---|---|---|
| 1 | Building with a pad. (a) No button begins it: the house button has no key and nothing is chosen while she rides; what is left is the Select button of the engine, not tried. (b) Once begun, the screen chooses the first button of the tray by itself, and home leaves A to whatever is chosen. With nothing in hand A opens the workshop, never picks up what lies in the middle. With a thing in hand A puts it **into the bag** instead of down. No key takes the choice away. | `hud/Answer.luau:80-99`, `home/World/Pad.luau:39`, `hud/Places.luau:92-99`; (a) `home/init.luau:425-441` | (a) A key for the place `tool`, for example hold cross right, and B on the keyboard, or a prompt at the gate. (b) `Answer.step` chooses nothing in `tray` while `quiet.build`; the cross then still walks to the cards when it is pressed first | proven, `inputs_padbuild` |
| 2 | Whatever has no prompt but is only touched answers X on a pad, and X belongs to the power as long as that is ready. So the lantern of the evening does nothing until she has cast it. The same for thoughts, gains, beds inside, the washing line, the thoughts over a mouse hole. | `powers/init.luau:416`, `work/Evening.luau:82`, `core/client/UI/Touch.luau:462` | The lantern is a `Hud:Offer` (Y) as everything else at home is; or the power gives X away while a thing with an `Icon` is the nearest | proven, `inputs_padtouch` |
| 3 | The look-out (one of the tasks) with a pad or without a mouse: the view turns only under a finger that drags. A and Space take what stands in the middle, and that never changes. The three finds cannot be had. | `tasks/Kinds/LookOut.luau:73-94`, `core/client/UI/Touch.luau:472` (a glass hears no stick) | In `step` of its camera: right or left stick and WASD turn, 1.2 radians a second | read |
| 4 | The prompt hangs over its thing also lower left. A thumb that comes down there to walk presses it: swap, get off, into the hole. | `hud/World.luau:640-669`; `tools.fingers()` is asked for the pins only (from 687) | The same loop over `tools.fingers()` for the prompt as for the pins | proven, `inputs_prompt` (corner of the button at 44, 136 + the bar of 58; it is under a thumb at 72, 245) |
| 5 | Evening: a second finger anywhere gives or takes lights, and when it lifts the first one slides for nothing. | `work/Evening.luau:204-209`, `:279-303` | Keep the finger in `hold`; `_move` and `Up` return for another one | proven, `inputs_fingers` |
| 6 | Cloud: the walking thumb lifts while another finger rests on the cloud: it is hit (or wrung out) instead of taken. | `clouds/Touch.luau:58-67` | For a touch only `input == now.input` | proven, `inputs_fingers` |
| 7 | The pad goes away with its right stick pushed: the picture goes round, 146 degrees a second, until a pad is back. Nothing in the tree listens to `GamepadDisconnected`. The same pattern: sticks of build mode, the hand and A of a wild one in the lap, a held A in a glass (bridge, cork). | `mount/Eye.luau:95-107`, `home/World/Pad.luau:51`, `hold/init.luau:80`, `core/client/UI/Touch.luau:523` | One listener in Eye that sets the stick to zero, one in Touch that does what `WindowFocusReleased` does; hold and home the same line | proven for the picture, `inputs_unplug`; the others read. That the engine says nothing more about the stick is an assumption: its own PlayerModule resets itself on that signal. Try once with a real pad |
| 8 | Smallest size in the build tray: 34 x 34 (the others 44, 55, 68). | `home/Bar.luau:17`, `:192-197` | The button at least 44, the picture as it is; there are 6 points to its right | measured |
| 9 | A ribbon that B has chosen is pressed by A for three seconds. In a round at mill, garden or oven A is the play: B once by mistake, then the next leap leaves the round. In a fight A is the shove, nose to nose. | `hud/Answer.luau:143-150`, `work/Rounds.luau:231` | Mark the ribbon without `SelectedObject` (`Pull` of the fight's ribbon does that already) | read |
| 10 | In a fight one tap on the ribbon runs away at once; pad and keys ask twice. It hangs upper left, not beside the power, so a slip is rare, but there is no way back. | `ring/Bar.luau:95-100` | The first tap pulls it halfway, as `bar:Pull(Config.TWICE)` for keys | read |
| 11 | The hero in the wardrobe and in the photo studio is turned by a finger only: no stick, no key. On a pad nobody sees her back, on which wings and capes hang. The field one drags on is a button, so the focus can land on it, where A does nothing. | `hero_studio/Screens/Studio.luau:1485-1520`, `hero_studio/Shoot.luau:656-685` | Right stick turns (as in `hud/Screens/Photo.luau:166`), `Selectable = false` | read |
| 12 | Photo: closer and further only with two fingers or the wheel. One thumb and a pad cannot. | `hud/Screens/Photo.luau:106-155` | L2 and R2; for a thumb a double tap, or a slide on the shutter | read |
| 13 | Letters typed into the chat play on: in a fight nose to nose any key is the shove (`taken` is not asked in that branch); with a wild one in the lap Space holds and the arrows rub. | `ring/init.luau:477`, `hold/init.luau:70-78`, `:122` | `not taken` for keys, and `GetFocusedTextBox()` where keys are asked by `IsKeyDown`. In a round A and D too (`work/Rounds.luau:592`) | read |
| 14 | At a mouse hole E is the prompt "in", so the thoughts "to another hole" beside it answer the mouse only (keys), or X while the power rests (pad). | `tasks/Slide.luau:80-93`, `hud/init.luau:1134` | Offer them as a tray, or as a second prompt | read |
| 15 | Hill that laughs: the first finger counts and it may be the one that walks. Lifts that one, the pull ends although a second is still down. | `hills/init.luau:633-660` | On the way up look for another finger that is down | read |

Weak, for the record: the map's three hill flags are 88 x 42 (measured). The power (54) touches the map button (56) without a gap. The boxes of size
1 and 2 overlap by a corner. The shutter lies over the engine's jump button by about 17 points (ours is above). The prompt hides when its thing is
behind the camera, E and Y still press it (`hud/World.luau:667`). After a pad the glass shows pad letters until the mouse moves
(`core/client/UI/Overlay.luau:806`).

## 2. The table

Size: the area that hears the thumb. "walks" = lies where the left thumb walks (left 42 %, lower two thirds). Bold = something is wrong, number = row above.

### Moving and size

| Deed | Thumb: where, how large | Pad | Keys | Note |
|---|---|---|---|---|
| Walk | engine's stick, lower left | left stick | WASD, arrows | |
| Look around | drag anywhere right, or upper left | right stick | right mouse | Not needed: the camera comes round behind her by itself. No zoom, on purpose. **7** |
| Sizes 1 to 4 | ladder round the jump button: 44, 48, 56, 66 | cross up, down | 1 to 4, wheel | At home it folds to one body after 8 s: then two taps. Notch: inside the safe area |
| Size of another thing | slide on it, 46 points a size | R2, L2 (the nearest) | R, F | not begun in the walking area; at night the same keys pull light |
| Jump, hop, swing, off the rope | engine's jump button, 80 | A | Space | |
| Power | 54, upper right under the map | X | Q | X is also "touch the nearest": power wins. **2** |
| Get off, get on | tap the hero; prompt | L3; Y | C; E | C is also bench 2 in a fight: no clash, she is busy there |
| Prompt, the one | 54, at its thing | Y | E | **4** |
| Touch a thing without a prompt | 44 at least | X | E, if no prompt shows | **2**, **14** |

### On the glass

| Deed | Thumb | Pad | Keys | Note |
|---|---|---|---|---|
| Album | first flag 58 x 70, upper left beside the engine's buttons | cross left | T | |
| Set down, whistle back | flags 2 and 3, 46 x 55 | LB, RB | F2, F3 | the same buttons are the bench in a fight |
| Map | 56, upper right | cross right | M | the places on it 136 x 83, friends 44; hill flags 42 high |
| Book, photo, settings | on the map, 52 | cross, A | mouse | |
| Photo: look, take | drag; shutter 68 | right stick; A | mouse; Enter | **12** |
| Settings | 44 high, sliders 112 wide | A steps by a fifth | mouse | |
| Close, leave | ribbon 48 x 66 | B | Backspace | costly ones twice within 3 s, **9**, **10** |
| Feelings | tap her monster; 8 discs of 54 | R3, cross, A | G, 5 to 8; 6 = help always | closes after 6 s |
| Bag | no page, on purpose | | | things lie where they are used |

### Fight and what comes after

| Deed | Thumb | Pad | Keys | Note |
|---|---|---|---|---|
| Answer with a size | ladder, or anywhere on it | cross | 1 to 4 | each step answers, a later one replaces it |
| Power | 54 | X | Q | |
| Swap the monster | two pictures of 56, lower middle | LB, RB | Z, C | |
| Pour light on a friend | slide 32 points on her | R2 | R | |
| Shove, nose to nose | tap anywhere | any button | any key | 0.4 s to both sides, one try. **13** |
| Run away | ribbon, one tap | B twice | Backspace twice | **9**, **10** |
| Wild one in the lap | hold or rub, whole glass, first finger only | A, left stick | Space, arrows | helps itself after 9 s. **7**, **13** |
| Keep, treat, give back | pictures of 92 | cross, A; B = back | arrows, Enter | |

### Kinds of play (tasks and lands)

| Deed | Thumb | Pad | Keys | Note |
|---|---|---|---|---|
| Most tasks (herd, race, trail, lamps, scales, flower, pudding, sumo, rope, seek, copy, ...) | stick and ladder, slide on things | the same | the same | nothing of their own |
| Bridge | hold anywhere, let go when it tickles (1.1 s) | hold A | hold Space | any second finger that lifts lets go too |
| Cork | hold while he breathes out | hold A | hold Space | as the bridge; the ladder works meanwhile |
| Look-out | drag, tap | **the view cannot be turned**; A takes the middle | mouse; Space takes the middle | **3** |
| Mouse hole: in, out, to another | prompt; ribbon; thought above it | Y; B twice; X | E; Backspace; mouse | **14** |
| Leap | tap to jump; left thumb steers, right half taps | A; stick | Space; WASD | jump button and touch both arrive, harmless |
| Hat cannon, balloon, jelly, stones | jump button | A | Space | |
| Cord of a pillow land | prompt, walk, prompt again; ride: tap | Y; A or Y | E; Space or E | |
| Cloud: take, hit, wring out | rest 0.35 s; tap | Y; A | E; Space | only as a hill. **6** |
| Hill: call, scratch, pull | walk; tap; hold anywhere | walk; hold X or R2 | walk; hold E | the keys do nothing else meanwhile. **15** |
| Hem of the next land | rub, right side only | - | mouse | **no key and no pad**: extra, costs stars, nothing hangs on it |
| Dusk, walk, dreams, nests in the grass | walk, prompt | Y | E | |
| Night: pull light | drag from thing to thing, 46 points | R2, L2 | R, F | |
| Egg: open | prompt, then taps anywhere | Y, then A | E, then Space | goes on by itself after 2.6 s |
| First minute: catch the light, skip | tap; ribbon 0.7 s | A; hold B | Space; hold Backspace | |

### Home

| Deed | Thumb | Pad | Keys | Note |
|---|---|---|---|---|
| Begin building, end | 52 and 52 | **no button**; B | mouse | **1** |
| Choose, move, turn, copy, put away | tap, drag, tap, hold 0.5 s, drag to the bottom | A, right stick, X, Y, B; LB, RB next | mouse the same way | **1**. One finger only, others are ignored: good |
| Size of a thing | **34**, 44, 55, 68 | cross, A | mouse | **8** |
| Evening: open, give lights, good night | lantern; slide 46 a light; 54 | X; cross; A or B | E; mouse; Backspace | **2**, **5** |
| Morning | a finger anywhere ends it | A | Space | |
| Rounds at mill, garden, oven | tap, hold, drag sideways | A, left stick | Space, A and D | **9**, **13** |
| Swap with a friend, ask a player | cards of 44, tray 190 wide | cross, A, B | mouse, Backspace | |
| Wardrobe, tailor, photo studio | cards; drag turns her | cross, A | mouse | **11** |

The engine's buttons (upper left) are asked for (`Topbar`), the notch is kept free by `DeviceSafeInsets` (`core/client/UI/init.luau:109`), the list of
players is off, the chat begins closed. Opened on a phone it should lie upper left, over the flags and
in a fight over the ribbon (assumed from the engine's usual place, not seen). No tilt is used anywhere.

## 3. In the middle of a hold

| | A thumb slides off | A second finger | The app goes away | The pad goes away |
|---|---|---|---|---|
| Bridge, cork | whole glass, cannot slide off | its lifting lets go | lets go, good | A stays held (7) |
| Lap | cannot | ignored, good | glass lets go; stick and Space keep their last word | keeps (7) |
| Hill | stays, good | only the first counts (15) | key: ends only if the engine sends the end | keeps |
| Build | ends as "into the bag" only at the very bottom | ignored, good | finger lifts: it stands there | stick keeps pushing it (7) |
| Evening | goes on, good | **spoils it (5)** | lets go | one step a push: nothing runs on |
| Cloud | 22 points: it becomes looking around | **hits it (6)** | nothing | no hold on a pad |
| Night, slide on a thing | goes on, finger is claimed | ignored, good | ends | keys: one step a press |
| Camera | goes on | each on its own | mouse is let go | **spins (7)** |
| Fight | no holds | tap is a tap | the beat runs on; four beats without an answer and she has gone | the same |

## 4. Who cannot do everything

| Without | Can one play? | What one setting would mend it |
|---|---|---|
| Sound | Yes. Every call that counts has a picture too: the ring that closes, the stone that shines, the egg that leans, sparks at the cannon, the tail in the bale. Weakest: a friend who asks (a sound, and a picture only near her) and the gong a minute before a Hill. | Exists by half: "Buzz". Let it buzz for those two as well |
| Red and green | Yes. Sizes are shapes, places are pictures, ready is gold against chalk (bright against dark). No task asks for a colour by its name or hue. Rarity has a colour and as many stars (`hero_studio/Screens/Studio.luau:362`). | None needed |
| One hand | Left out on purpose (`hud/Screens/Settings.luau:153`): the ladder is always right, the stick always left. One thumb after the other works, as the camera follows alone. What needs both at once: steering in the leap, hitting a cloud while walking; both can be left | "Left hand": the engine's stick cannot move, so the ladder should go to the middle left above the stick, not onto it. It also helps who holds the phone in the right hand |
| Quick taps | Mostly. An egg, the lap, the first fight wait or help. Not forgiving: the shove (0.4 s, against a player it decides), the leap (0.26 s for good), jelly (0.15 s), letting go on the bridge (1.1 s) | "Calm": windows twice as wide where only she plays (leap, jelly, bridge, rounds); in a fight between players the shove is decided by size then, for both |
| Long holds | Bridge, cork, hill, skip (0.7 s), copying a thing | "Hold by tapping": the first tap holds, the second lets go. One place: `UI.Glass`, plus `hills/init.luau:633` |
| Much movement | "Wild camera" off takes shakes, swings and fast flights away, and the system's own setting is heard (`core/client/Prefs.luau:33`) | exists |

## 5. The specs

One at a time: `lune run scripts/runtime/worker -- core/tests/<file>`. All are red on purpose; every one has a control that is green.

| File | Green | Red | Fault |
|---|---|---|---|
| `core/tests/inputs_padbuild.spec.luau` | 1 | 3 | 1 (50 seconds) |
| `core/tests/inputs_padtouch.spec.luau` | 1 | 1 | 2 |
| `core/tests/inputs_prompt.spec.luau` | 1 | 1 | 4 |
| `core/tests/inputs_fingers.spec.luau` | 2 | 3 | 5, 6 (70 seconds) |
| `core/tests/inputs_unplug.spec.luau` | 1 | 1 | 7 |

They use `systems/odd/tests/Phone.luau`: whoever changes that file runs them too.
