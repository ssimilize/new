# Faults in the client halves (independent review by reading, 25 December 2026, 01:00Z)

Scope: the client halves of ring, mount, home, bag, wild, work, story, walk, and across all systems who owns camera, speed, E, HUD and music.
The server halves are in `bugs_core.md`. Nothing was mended.
Line numbers are from 01:00Z on 25 December; others edit these files, so go by the function name.

- **PROVEN** = a spec fails because of it, headless, with the real systems on the mocks. Not seen in Studio.
- **READ** = the code was followed twice and no guard was found, but nothing was run.

Specs (each case states what should be true, so it fails until the fault is mended; each file was run once):

| Spec | Result now | Proves |
|---|---|---|
| `core/tests/bug2_work.spec.luau` | 1 passed, 4 failed | 1 (two cases), 3 (two cases); the passing case is the control |
| `systems/mount/tests/bug2_mount.spec.luau` | 2 passed, 2 failed | 2, 4; the two passing cases are the controls |

`bug2_work` lies in `core/tests` because the hook refused `systems/work/tests`: another session holds work.

Five faults: four proven, one read.

## 1. A fight that begins during a round or with the evening open: neither makes way. PROVEN. Spoils the fight

- **Where:** `systems/work/src/client/Evening.luau:436` `Step`, `Rounds.luau:610` `Step`, and `Morning.luau:145` `Step` (same shape, not run). None asks who has her. `Mount:Take` (`systems/mount/src/client/init.luau:273`) simply overwrites the one word for who has her.
- **Story:** She asks a friend for a play fight. The question lives 25 seconds. While she waits she touches the lantern (evening) or starts a round at the mill. The friend says yes, and the server starts the fight: `Ring:Duel` (`systems/ring/src/server/init.luau:940`) asks only whether one of the two is in a fight already.
- **Proven:** the evening's `On` and the round's `On` are still true after the ring has taken her, and the round still holds its place.
- **Read, not run, what she gets with the evening open:**
  - Its glass (`Evening.luau:195`) takes every finger on the world, so pouring and dragging in the ring do nothing. The buttons of the ladder still work.
  - On a gamepad its bindings swallow the cross, A and the left stick.
  - Its own way out, the tray, is hidden by the fight.
  - It pulls the hour of the fight to dusk.
  - After the fight she can run, but the picture stays on the yard (camera 9 against her own 1) until she taps the moon.
- **Read, not run, what she gets with a round:** it plays on unseen for up to 50 seconds. If the fight ends first, she runs about under the round's camera.
- **Smallest fix:** in the three `Step`s, end when `Mount:Busy()` is no longer the own word. The hammer does it right: `Build:Step` closes itself through `yard.away()`.
- **Owner:** work.

## 2. A friend who is on foot already when I join stands inside her monster. PROVEN. Looks broken, stays

- **Where:** `systems/mount/src/client/init.luau`, `dress` (about 1577-1585): the second body is made only `elseif move`. `others_` (about 1470-1483) makes `others[user]` later and never makes the second body.
- **Story:** I join a server where a friend walks beside her monster. The news who rides what arrives before her character does. She is drawn inside it. It stays so until somebody's row in `global.Mount.riders` changes.
- **Control:** a friend who gets off while I look stands beside it as she should.
- **Smallest fix:** where `others_` makes the first `move`, dress that user again.
- **Owner:** mount.

## 3. The next round begins in the pose of the last one. PROVEN. Looks broken, every second round

- **Where:** `systems/work/src/client/Rounds.luau:186` `Start` and `:248` `Stop`: neither resets `pose`, `air`, `fall` or `walk`. `_feast` (282) sets `pose = "cheer"`.
- **Story:** She finishes a round and starts another. In the garden she cheers through the whole round instead of working. At the mill she cheers instead of sitting until the first leap. If she left the mill in the middle of a leap, she hangs in the air at the old point the next time.
- **Smallest fix:** clear the four in `Start`.
- **Owner:** work.

## 4. The wind of a gallop stays on the screen while something has her. PROVEN for a fight. Looks broken for as long as it lasts

- **Where:** `systems/mount/src/client/init.luau:1276-1299`: `step` returns before `feel:Step`. `Feel.luau` (about 497-510) alone turns the speed lines off, and writes only on a change.
- **Story:** She gallops into a fight. The speed lines of the gallop stay over the whole fight, unless a moment of the fight writes its own.
- **Read, not run:** the same return is used by the lap (hold), by a film that carries her, and by toys and rides that carry the hero. The trail stops there as well.
- **Control:** without a fight the lines go when she stands.
- **Smallest fix:** on `Take`, let Feel fade the lines to 0; or step it with speed 0 before the return.
- **Owner:** mount.

## 5. The film of the eye takes her without looking whether she is still free. READ. Rare, spoils a fight

- **Where:** `systems/story/src/client/init.luau` `look()` (about 270-291) asks `Mount:Busy()`. `Eye.luau:85` takes her 2.6 seconds later through `_take` (39) and does not ask again.
- **Story:** The ground hums, and in these 2.6 seconds a fight or a lap begins. The film overwrites the word of the fight, puts its camera (60 against 50) over it and hides ladder and ribbon. When it ends, `Mount:Give("film")` clears the place where the fight holds her, so she stands free in the ring while the fight goes on.
- **How often:** once per player at most, and only if a fight or a lap begins inside these seconds.
- **Same pattern:** `Pour.luau` `_go` (102-120) after its request "Pour", and `Rounds.luau:188-204` after "Join". There the gap is only as long as the answer takes.
- **Smallest fix:** ask `Mount:Busy()` again right before each `Take`, and wait or give up when somebody has her.
- **Owner:** story (and work for `Rounds`).

The common cause of 1 and 5: `Mount:Take` never refuses, and the one who is overwritten hears nothing unless it listens to the cue `Taken`.
One guard in `Mount:Take` would not be enough: the earlier owner must also put its glass, camera and HUD away.

## Who owns camera, speed, E, HUD, music

"Gives back" names where; "-" means it is meant to stay. Line numbers from the reading, some have moved by a few lines.

### Who has her (`Mount:Take` / `Mount:Give`, one word for all)

| Word | Takes | Gives back | Two at once? |
|---|---|---|---|
| ring | ring init 276, Stand 284, Veil 279 | 384, 382, 379 | overwrites evening, morning, round: **1** |
| hold | hold init 347, Stand 361, Veil 364 | 209, 208, 206 | asks first |
| home | home World/Build 87, Me 100, Wake 44 | 179, 61, 147 | shared on purpose; Build closes itself for a fight |
| evening / morning / round | work Evening 171, Morning 70, Rounds 204 | 225, 223, 273 | never notice that they lost her: **1** |
| film | story Eye 42, Minute/init 237 | 67, 1334, story init 209 | Eye does not ask again: **5** |
| pour | story Pour 117 | 164 | does not ask again after the request: **5** |
| photo | hud Screens/Photo 121 | 189 | sound |
| others | leap init 130; nests Hatch 322; plush Rides 39; tasks Bridge 150, Cork 116, LookOut 55, Slide 208; toon Climb 59, Float 89, Shot 79 | leap 183, 190; 390; 400; 190, 163, 234, 243; 167, 120, 223 | each pair found; not read further |

### Camera (`Stage.Camera:Take`, the highest number wins)

Nobody in `systems/` sets `CameraType` or binds a RenderStep.

| Owner | Number | Takes | Gives back |
|---|---|---|---|
| mount Eye | 1 | 166 | - |
| night | 4 | init 423 | 450, 545 |
| work Rounds | 7 | 207 | 258, not when a fight takes her: **1** |
| work Evening, Morning | 9 | 178, 74 | 218, 218, not when a fight takes her: **1** |
| home Inside, Wake | 9 | 663, 56 | 709, 141 |
| home Build | 10 | 90 | 173, also when a fight takes her |
| story Bloom, Print | 20 | 232, 141 | 270, 160 |
| ring Lens, hold Lap | 50 | Lens 37, Lap 135 | with the fight; 716 |
| story Eye, Minute, Pour | 60 | 47, 246, 122 | 64, 1313, 160 |
| not read, only found | | hud Photo 111, leap Flight 82, nests Hatch 330, opening First 48, Look 41, Shot 43, plush Rides 74, 101, 132, 245, tasks Bridge 165, Cork 137, LookOut 97, Slide 209, together Tower 234, Weekly 80, toon Climb 80, Float 94, Shot 85, toys Hand 204, band Lead 121, chain init 138, decor Build 163, eggs Hatch 418, flight init 864, 1192, 1809, hero_studio Room 121, Show 487, pets Feeding 64, 417, init 208, postcards Photo 93, ranch Wishes 253, init 134, seesaw Show 725, 772, starbirth Farewell 133, core Hero/Awaken 234 | not checked |

### Speed and body

| What | Takes | Gives back |
|---|---|---|
| WalkSpeed, JumpHeight | ranch init 178-182 | - |
| WalkSpeed | together Catch 85-91 | same place, from the kept value |
| Humanoid switched off (`EvaluateStateMachine`, `AutoRotate`) | mount init `tame` 769-782 | - (Mount moves her, so WalkSpeed has no effect there) |
| `root.Anchored` | flight init 233, opening First 78, 109, rides Rider 67, 194, Others 125 | mount init 781 sets it false; the others not read |
| Controls disabled, `PlatformStand` | nobody | - |
| Floor of the world, `Mount:World` (one place) | dreams init 149, home Inside 531, hills Cave 107, jelly Hall 211, Jar 122, plush Lining 183 | dreams 83, home 713, Cave (same line, nil), Hall 242, Lining 176, mount init 838. Whoever clears it clears it for all, see below |

### E, buttons and glass

| What | Takes | Gives back |
|---|---|---|
| The prompt on E / ButtonY (`Hud:Offer`) | one holder, hud World: the best offer wins by `order`; `UI.Touch` steps back meanwhile | each offer returns its own stop. Read and sound: ring Doors, walk, home (visitor, prank, box, step), work (use, join, show, off, party, dye, fetching, press), wild (bowl, blanket), story Hands, dreams Bed |
| Glass over the world (`UI.Glass`, the newest takes all) | hold init 95, home Build 114, Wake 75, nests Hatch 366, tasks Bridge 152, Cork 118, LookOut 75, work Evening 195, Morning 82, Rounds 216 | with its owner; the three of work stay under a fight: **1** |
| Gamepad (`ContextActionService`) | hills init 144, home Pad 37, 46, work Evening 400, 410 | Pad 137, 138; Evening 428, only in `Close`: **1**; hills not read |
| Mouse | mount Eye 80, 118 | same place |

### HUD

| What | Takes | Gives back |
|---|---|---|
| `Hud:Quiet` (named, so owners do not disturb each other) | ring 273, hold 338, dreams 209, night 344, home 512, nests Hatch 326, Photo 123, hud 1171, 382, 383, hero_studio Room 598, story Eye 45, Minute 308, Pour 120 | 371; 201; 200; 369; 520; 393; 191; 1176 and by state; 611; 70, 1326, 167 |
| `UI.Hud:Only` (hides only the older HUD) | home Build 89, Wake 55, work Evening 173, Morning 73, Rounds 229, band Lead 118, decor Build 162, hero_studio Show 436, rides Rider 70, together Tower 232, toys Hand 203, opening init 96, starbirth Farewell 79 | 181; 144; 221; 220; 259; 168; 201; 417; 148; 249; 300; opening not read; 549 |
| `UI.Hud:Mode` | flight init 1750, hero_studio Room 595, postcards Photo 92, seesaw Show 93, starbirth Farewell 497 | 1527; 617; 110; 685; 551 |
| Place "wake" (`Hud:Put`, the newer removes the older) | ring Bar 97, dreams init 215, night init 354, hold init 341, work Rounds 83, hud task door 385 | each only its own; a replaced one never comes back, see below |
| Place "tray" | home init 507, home Box 92, work Evening 129, Rounds 58, folk Beside 167, Blanket 235, hero_studio Moves 74 | the same |
| Place "ring" / "toast" / "dream" / "skip" | ring Bar 105, hold Choice 311 / hold Choice 43 / dreams, night 347 / story Skip 46 | with their owner |
| Speed lines (`Stage.Fx:Lines`) | mount Feel 509, Stage moments, flight, leap Flight, story Minute 909, 962 | Feel only while it is stepped: **4** |

### Music, sound and light

| What | Takes | Gives back |
|---|---|---|
| `Band:Ring`, `RingOver`, `RingPower` | ring Show 289, 938, 1247, 1264, init 119 | Show 1601, in `Destroy` |
| `Band:RingHold` | hold init 390 | 216 |
| `Band:Drop`, `Energy` | work Party 206 | 124, 239 |
| `Band:Energy`, loop "wind" | story Minute 244, 684, 836, 846, 910, 963 | with the minute (1290-1334) |
| `Band:Still` / `Guest` / `Hush` | hills 546 / band 104 / flight, together Weekly 78 | hills not read / 110, 259 / flight 1528, Weekly 98 |
| The ear (`Stage.Listen`) | mount init 268, 799, 815, 899, dreams 86, 155, 392 | each sets it anew |
| The hour (`Land:Ask`) | work Evening 450, Morning 156 | 228, 226, not when a fight takes her: **1** |
| The roof (`Land:Roof`, named) | home Inside 255, hills Cave, jelly Hall, plush Lining, story Minute 1721 | home 435; Cave, Hall and Lining in the same function; the minute with its end |

No loop was found that waits without a limit in the eight systems (searched for `while`, `repeat` and `WaitForChild` in all their client files).

## To look at, not claimed as faults

- **The floor under a dream entered from a house, a cave or a hall.** `Mount:World` has one place. Dreams' `close()` clears it, and the server puts her back where she was. Whether the room then takes its floor again depends on the order of two steps. I did not follow it to the end.
- **The door of a task** (`systems/hud/src/client/init.luau:376-394`) does not come back when the ribbon of a fight has replaced it in "wake". The task still ends by itself.
- **The letterbox** (`home World/Box.luau:85`): if another tray has replaced its tray, it does not know. The next tap only closes what is no longer there, and she has to tap twice.
- **The giant spring** (`work Press.luau:414` `_bounce`) does not ask `Mount:Busy()`, the hammock beside it (`Fetching.luau:240`) does. It could throw her up while the evening or the photo mode has her.
- **The lantern** (`work Evening.luau:91`) can be touched while a fight or a lap has her, if it stands in the picture.
- **`home Build:_ask`** (198-209) asks up to three times when an answer is lost. If the server placed the piece the first time, it might place a second one. The server's side was not checked.
- **`mount step`** reads `human.HipHeight` with a root but without checking for the Humanoid (1295, 1396). It needs a character whose Humanoid is gone while its root is there.
- **`home Wake.luau:67`** adds to `yard.me()`, which is nil when something else takes her in the first seconds.
- **`home Pranks.luau:522`**: a folk stays marked as cast if its tell vanishes before it began.

## Looked at and found sound

- The hammer open when a fight begins: it closes itself and gives camera, glass, HUD and word back.
- Ring: begin and finish, catching up after a late start, doors, ribbon, glass, nose, magic, fighters and stand are cleaned up. All sixteen meetings of sizes have a row, so none can be missing. Spells, Traits, Clashes and Seconds only draw and keep nothing.
- Hold: request, camera, hands and lights come back, also after a refusal.
- Work: party music comes back on end, distance and destroy. Medals, stripes, carts, bridges, gardens and offers are taken down with their owner. Requests set their `busy` back after a refusal.
- Story: broken minute, hand-over, the retry of `seen`, print, bloom, swing and hop.
- Home: entering, leaving and destroying a room, riding on things, ropes, edge, eye, lamps and tenants of the place.
- Wild: bowl, blanket, perch, and the body that swaps when it grows.
- Walk: giants, frames, tail and pads. Bag. Hud: prompts, pins, cards.
- Core: steps, router, touch, and net requests, which always answer.

## What was read

- **Completely:** `bugs_core.md`; ring client all but Clods, Field, Signs, Track; mount client and its shared Beside, Motion, Frames, Solids; hold client; bag client; walk client; dreams client init; home init and World/ Build, Me, Wake, Inside, Yard, Near, Folk, Pranks, Place, Pad, Box, Ropes; wild init, Perch, Blanket, Bowl, Body; work init, Evening, Morning, Rounds, Uses, Party, Press, Dye, Fetching; story Eye, Pour, Swing, Hop, Print, Bloom, Hands; hud init, Places, World, Pals, Answer; core ClientKernel, NetClient, Steps, Router, Touch; folk Beside.
- **In part:** story init, Minute/init, Bay; core Stage; hills Cave; jelly Hall, Jar; plush Lining; folk init, Blanket; night init; ring server init; tasks and dreams server init.
- **Not read:**
  - ring Clods, Field, Signs, Track.
  - home Bar, Brings, Invite, Pocket and World/ Beacons, Face, Gains, Gift, Grown, Keeps, Lawn, Left, Line, Moods, Natures, Nights, Portrait, Rows, Seams, Sign, Towers, Tuck.
  - wild Far, Thing, Track, Tuft.
  - work Cloud, Crew, Line, Paws, Picture, Pinwheel, Thoughts.
  - story Bits, Call, Chime, Face, Giant, Gust, Lambs, Lights, Lion, Pea, Plate, Pond, Pool, Puddle, Seam, Skip, Spark, Street, Trail, Treads, Tub, Washing, Whale, and the parts of the minute (Most, Flock, Steer, Thing, Rider, Mill, Flight).

Not done: nothing was seen in Studio, the whole test suite was not run, and the systems marked "not read" or "not checked" in the table were only searched, not followed.
