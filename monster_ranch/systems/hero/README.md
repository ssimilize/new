# Hero

Everybody on the ranch is their own hero. The characters of Roblox go on walking, unseen; the heroes stand on their feet.
What one wears is chosen in `systems/hero_studio`; what a hero is, how she moves and what a piece must be stands in `design/HERO.md`.

## Where things are

| Part | Place |
|---|---|
| Body, sewing, paint, poses, scenes, sway, mood: numbers only, no Roblox objects | `packages/Wear` |
| The same as instances: one hero, the one who walks, the one who flies, live pictures, awakening | `core/client/Hero` |
| Who is a hero, what they wear, what others see of a dance | `src/client/init` (its header is the API) |
| Who of the others has painted clothes, who is the crowd | `src/client/Crowd` |
| How her monster goes, read off it for the ride | `src/client/Saddle` |
| What she has in her hands for a job | `src/client/Tools`, `src/shared/Kit/tools` |
| What happens in the game and what she does about it: one table, `CUES` | `src/client/Feels` |
| Things for her hand and companions, one file each (HERO.md 5e, 5f) | `src/shared/Wear/hand`, `src/shared/Wear/friend` |
| The helper both are built with | `src/shared/Held` |
| The first set, by which all others are judged | the other folders of `src/shared/Wear` |

Hair, wings, clothes and effects have systems of their own: `hero_hair`, `hero_wings`, `hero_wear`, `hero_fx`.

## Hero:Do: the one door for everybody

`ctx:Get("Hero"):Do(name, how?, userId?) -> boolean`. Without `userId` it is me; `false` means nobody of that id is here, or there is no such
word: nothing else happens, so a caller needs no guard but `if Hero then`. On a monster her arms, back and head do it and her legs go on riding;
on the ground all of her does it. It begins in the frame it is asked for. `Hero:Do("stop")` ends it.

| Word | how | What one sees |
|---|---|---|
| `reach` | `at` = Vector3 or fn, `size` of the thing, `want` 0..1 | she has the thing by its light: two fingers, or both hands for a house and a hill. Until `stop` |
| `pull` | `at`, `count` = lights | hand over hand on a rope of light: a flick for 1, both hands for 3, all of her for 8; then she catches it and lifts it up |
| `pour` | `at`, `count` | the arms open and it flows |
| `give` | `to` = user, `count` | light from hand to hand: one throws it at the other one's chest, who looks, and has it when it arrives. By itself when Big's loans say so (`Big:Lend`) |
| `haul` | `at` | the same with all her weight and without an end, for whoever pulls together with others, until `stop`. Its rope is the caller's: it ends at `walker.Hero:Grip()` |
| `feed` | `count` | both palms into the fur of the one she rides |
| `no` | | that does not go: a shake of the head, and she shows empty hands |
| `call` | `size` 0..3 | down on her heels and two fingers; slap on the thigh and point; fists on the hips and a stamp; both arms to the sky. Its peak: kitten at once, the others after 0.13 s. |
| `power` | `id` of `content/Powers` | the twelve, each its own. In the open world `Powers.Cast` does it by itself, for everybody one sees; in a fight the ring says it. Its peak: bolt 0.24 s, updraft 0.2, copy 0.24, comet 0.26, bubble 0.22, float 0.16, blackhole 0.24, slam 0.24, lasso 0.5, cloud at once, bloom 0.3, echo 0.14. |
| `shove` | | nose to nose: both hands and all she weighs |
| `won` / `lost` | `n`? | six ways to have won, two to laugh at oneself; never the same twice in a row. For a minute after it one sees it on her, from behind and with the monster hidden too: chest out, wings spread and a bop to a tune of her own, or a round back, a hanging head and wings let down, with the faces to it (`hero:Spirit`; the numbers are `Wear.Mood.Bear`). It steps aside while her whole body does something else. `Ring.Ended` does it when nobody has shown it yet |
| `hold` | `critter`, `game`? | a kitten in her arms. `game`: `rub scratch rock lift still tickle hum look`, or `sneeze` (2.1 s) and `cheek`. Put the kitten at `walker.Hero:Cradle()` every frame. `face` (every deed takes it): hers instead of the one that comes with it, for a sad moment |
| `job` | `id` = a place of `systems/work` | she shows that work with her own hands and its tool (`client/Tools`, `shared/Kit/tools`); her stroke falls at 0.35 s, when the place itself answers, then she looks: now you. **By itself** as soon as somebody shows a monster its place (`client/Shows` hears `Work:Crew().hail` for mine and `global.Work.crews` for others) |
| `feel` | `id`, `n`? | the wheel: `wave laugh dance sit cheer help thank hide`. On this screen only; **the button of the wheel calls `Hero:Feel(id)`**: everybody sees it, and one that stays (dance, sit) ends at the second tap. Order and icons: `src/shared/Feelings.LIST` |
| `fond` | | on her own feet: she calls her own monster with her hand, once in 45 s a kitten or a horse touches her nose with its nose (it bows, move `nose` of `Critters/Stunts`), and she strokes it, each size in its own way, and it purrs, until `stop`. By itself for as long as a finger rests on it (`client/Fond`, `Packages/Wear/Fond`; its fur: `Hero/Fur.side`, measured by `tools/flank`). Everybody sees it |
| `nudgeleft` `nudgeright` `nudgelowleft` `nudgelowright` | | it pushes her from that side (low: a kitten): she stumbles, laughs and pats it. **By itself** when `Mount` lets it push her after twenty seconds (`client/Nudged`) |
| `sing` | `n` 1..3 | a song in three heights, on the beat, until `stop`: from the belly, hand on the heart, on her toes with an arm in the air. **By itself** on a cushion of the missing note, as high as her monster is small (`client/Sings`) |
| `warm` `stuck` | | hands to a fire (**by itself** before the fire of a camp, `client/Sings`); a foot that does not come out of the clay. Both until `stop` |
| `totter` | | arms out like somebody on a rope, more and more, until `stop`. **By itself** on a monster that holds a size it has not lived for (`Big.Dizzy`, `client/Sings`); then she breathes out |
| `dunk` | | under in a bath with her monster, up, and she shakes herself. She does it by herself when Mount dips her |
| `notice` | `at` a place or a function, `seconds`? `much`? 0..1 | she looks there, eyes first, then head, then chest; asleep on her monster she wakes for it (from 0.5 on) |
| any act or pose | `seconds`? | `packages/Wear`: `amazed`, `lookout`, `hug`, ... |

**A film with a figure of its own** (story): `Hero:Lend(true)` when it begins, `Hero:Lend(false)` in the frame in which its own figure goes. Meanwhile neither
my hero nor the character of Roblox is seen, whatever else calls `Show` (an entrance that ends, the walker itself), and she goes on moving, so that she
stands where she belongs when she is back. Nobody else hides her or the character: there is one of me in every frame (`tests/client_one`).

**The eight signs** are this wheel (NUMBERS 21.18). `help` = the paw as high as it goes: in a fight of mine everybody may walk in from then on
(`Ring:Help`), and Ring lets it go up by itself when a fight lasts too long; key 6 at any time, and in a fight a tap on yourself. `hide` = hands over
her ears: with somebody near, the wheel first shows their faces, a tap on one hides the two from each other (`Hud:Hide`), and nobody is told.
Who is hidden sees no sign, no greeting and no entrance of the other one. **Decided here:** of the eight in HERO.md `sorry` and `sleep` went: a bow says the
one, and to doze is one of the two ways to sit.

**The wheel** (`src/client/Wheel`): a finger resting on her, on foot a tap on her, G, or the right stick pressed opens the eight feelings in a ring around her; a choice, a tap beside it,
six seconds or her first step close it, and while she walks it does not open. Nothing stands on the glass, no finger is taken from the camera, and it stays shut in a fight, a film, a dream and on a page.
On each disc she herself does it, small as a thumb (`Little`: the real scene of `Packages/Wear`, drawn from sixteen flat shapes in her own hair and skin).
The ring frames the two: three tenths of the picture's height from the middle between them, open at the top, no disc on a face. Under a thumb it opens
round the thumb and the camera lets the two step aside (`Mount:Aside`, asked of lane body #2651; until it is there the ring frames them there, too).
The ninth disc, the last of the ring, opens the strip of her own dances and poses, when there is a studio.

**Friendly at rest.** Whatever eyes and brows she has, in a look without anger the inner end of a brow never hangs (`Face.brow`, `lean` in
`Features/Brows`); anger, power, a pout and effort keep all their bite. All of them: `lune run systems/hero_hair/tools/faces cross <out> 14`.
At home and beside a friend her quiet face is a smile, and she looks at whoever comes or moves (`src/client/Glad`).

**Others**: two who meet wave to each other, on foot from 13 studs, from the backs of their monsters from as far as the larger one is high (24, 48, 140). Whoever leaves takes
everything along; others' clothes are sewn every other second at most, the last ones they have put on.
Two who stand before each other on foot, 2 to 5 studs apart, clap their hands together (`five`, `client/Fives`), once in 75 seconds. **Decided here:** HERO.md 7.3 says they
greet with a hug; players are 8 to 15 and nobody has asked the other one, so it is a hand in the air. The hug stays with her own monster and with the sign `thank`.

**The world around her** (`src/client/Around`): rain, frost, a cold night in Fluff and a late hour choose the small scenes she plays by herself (hands over her
head, a shiver, a yawn); a weather that comes she notices once (`drops`, `cold`, `awe` and a look up); after a swim on a kitten or a horse she shakes herself
(`wet`), out of a dream she stretches (`woke`). The words are rows of `Mind.REACT`.

**A film with a hero of its own** (story, a trailer) need not pose her on a monster: `hero:Rides({ critter, size, speed, full, turn, vy, air, swim }, dt)` before
`hero:Step(dt)` seats, throws and catches her as in the game; another `size` in that table is a pop. It returns her place, or nil for a monster without a map of its fur.

**Only her hands** (a kitten seen with her own eyes): `Hero:Mine():Hands()` gives the colours of her hand (skin or glove) and of her sleeve, as `Color3`; nil until
she is made. `packages/Wear/Wrist` asks what she wears for them, `lune run systems/hero/tools/wrist gloves` prints them for every piece.

**In a fight nobody calls her** (`src/client/Ringside`): while `Ring:Show()` is there she stands ready beside it and watches the other one. `Big.Tapped`
is a `call` of that size when the show lets me (`show:May`), a `shove` in a tie; the stars of the show are a cheer or an ouch, `show.over` is `won` or
`lost` in the same frame. Twelve powers: `Powers.Cast`.

`at` as a function is asked every frame, so she keeps hold of what moves. `done` = fn, called once when it is over.
By herself she hears `Big.Sized` (pull, pour, feed) and `Big.Refused` (no): nobody calls her for light. `Big.Held` (the finger lies on a thing) makes her reach for it; whoever has a finger
of their own says `Hero:Held(key, at?, tall?, want?)`, and `Hero:Held(false)` when it lets go, and what she is doing with light already goes on.

## On a monster

Lane `body` says where: `walker:Carry({ place, pose = "sit" | "stand", size })` every frame, no more. `src/client/Saddle` reads off the monster
under her how it goes (speed, bend, jump, climbing, gliding on foil, clay squeezed flat, how deep it swims, faster than it can run: on its own paint) and puts
`ride = { critter, size, speed, full, turn, vy, air, climbs, glides, flat, swim }` into that carry; whoever gives a `ride` of their own is believed. The hero steps before `Mount` does: a monster is drawn where it was put
a frame ago, and that is the back she sits on (`tests/client_ride` measures it at a gallop). How she is there
is `core/client/Hero/Ride`: she lies on a kitten, rides a horse, stands on a house and at the bow of a hill; she has weight, looks into the bend,
is thrown up by a pop (six ways up, six down, never one of the last two) and laughs. What throws her monster a third faster than it can jump
(a trampoline, a whale) throws her out of the saddle and back into it as well. Hands, knees and soles lie on the real skin: `Fur/<line>` is a
map of the distance to it around the seat of all four bodies, made by `tools/saddle`. **A line whose shape has changed needs it again:**
`lune run systems/hero/tools/saddle <line>`. A line without a map is ridden as before (`place` and `pose`).

When it becomes a hill she awakens with it: the 1.6 s version of what she wears as awakening, without film or camera, and she stays so until it is
no hill any more. Whoever is too far away to see her sees a star over her (`core/client/Hero/Star`).

## Her hands from near
For every picture in which one looks down at one's own hands (holding, a treat at home, sewing in the shop). One pair for the
whole game: `packages/Wear/Hands` (numbers), `core/client/Hero/Hands` (parts), one door:

    local hands = ctx:Get("Hero"):Hands()        her skin or gloves, her sleeves and their hem; they follow her clothes
    ctx:Get("Hero"):Hands(true)                  only makes them, a second before they are needed (a fight has begun); -> true as soon as they are there
    hands:Pose(1, "stroke", { pace = 0..1, press = 0..1, on = hands.Eggs(critter) })      1 right, -1 left
    hands:Touch(1, place, 0.64)                  the pads of two fingers lie there; +Y presses on it, -Z is where they point
    hands:Pose(-1, "cup")   hands:Palm(-1, place)        the middle of the palm is there; +Y up out of it
    hands:Between(1, palm, touch, share, 1, 0.64)        on its way from carrying to stroking
    hands:Step(dt)                               every frame, last     hands:Hide(side?)     hands:Destroy()

| Pose | What it is for |
|---|---|
| cup | somebody small sits in it; it breathes |
| stroke | two fingers and what follows them; every finger closes until it lies on the fur (`on`) |
| scratch, tickle | claws that work; every finger for itself. `pace` = how much |
| offer, pinch | a treat on the flat hand; a needle, a crumb, a thread between thumb and finger |
| clap | `hands:Clap(place, t, k, loud)` places both and says when they meet |
| point, grab, open, hail, rest | a tap; a rope; hello; two fingers up; nothing |

A shape in which the fingers point to +Y and touch towards -Z (as `toon/hold_touch` had it) becomes this space with
`* CFrame.fromMatrix(Vector3.zero, -Vector3.xAxis, -Vector3.zAxis, -Vector3.yAxis)`.
Pictures in seconds: `lune run systems/hero/tools/hands poses | hold | film <pose>` (skin glove deep bare). Rules:
`packages/Wear/Hands.spec`, `tests/client_hands.spec`.

## On her own feet

Lane `body` says when and where (`Mount:Foot`, `Mount.Afoot`; `walker.Legs = { air, vy, glides, swim }` and her root in every frame), how it looks is
`core/client/Hero/Feet` with the rows of `packages/Wear/Feet`:

- **Off**: a kitten, she stands up out of the grass and is whole again; a horse, a leg over and down beside it; a house, down its fur on her seat for as long
  as there is fur under her; a hill, she runs off its brow. **On**: body throws her in a line (`Carry` with `pose = "hop"`), `Ride:Leap` makes a dive, a
  vault or a grab of it, and the monster ducks under her.
- **Down from a hill** opens what she has on her back: wings, else a cape (she holds it out with both hands), else the umbrella in her hand, else a leaf
  that she catches (`client/Tools`). She lies in a bend on wings and swings out of it below a leaf; after 1.5 s straight ahead she turns once round for joy; who comes
  down fast goes on over her shoulder. `core/client/Hero/Gust` is the air around it: two ribbons from the tips, a ring at every beat, sparks. Sounds: `hop.open`,
  `hop.flap`, `hop.down`, `hop.off`, `hop.on`, `hop.catch` (`Feels.SAID`); body plays none of them.
- **Footsteps** (slot `steps`) lie under the paws of the one she rides, as large as it is (`Paws`: a hero as an effect sees her, in a smaller space). No piece knows of it.
- **Her eyes are quicker** (`client/Finds`, `Feels.looks`): she sees the wild one that peeps, waves or hides its face before the player does, and
  points at one in the look of a great weather. The same for a hill that wakes, the light that leads, a friend who shows something.
- **The way she stands** (`look.idle`) is laid over the seat of a horse after 1.2 s of rest, and is all of her on a house and a hill (`Rides.own`).
- **Entrance** (`client/Enters`): when she joins, comes home (within 70 studs of her ranch after 260), out of a dream, and the first time each day that she gets on.
  It waits up to 90 s until she can be seen and stands still, never comes twice in 40 s, and ends when she rides on. The server passes it on (action `Enter`, event
  `Entered`, 30 s apart). Two who meet on foot see each other's once.
- **The finger** (`client/Wheel`): a tap on her while she rides is `Mount:Foot(true)`; a finger that rests on her for 0.35 s, G or the right stick is the wheel; on
  foot a tap on her is the wheel. A tap on an animal, her own too, never opens it: it means what one does with that animal (a player by eye got the wheel at a
  mushroom, a cat and an elephant). A thumb's width around her still counts as her, but only where no thing is under the finger.

## A new thing for her hand, a new companion

1. One file in `Wear/hand` or `Wear/friend`, with `Held.new` or `Held.friend`. It needs an idea and a life of its own: what it does while she
   stands, runs and falls, and what it does when she uses it.
2. `lune run systems/hero/tools/weigh hand/<id>` (at most 3400 triangles with ink, 2800 for a companion).
3. `lune run systems/hero/tools/view "storm+hand/<id>" held` or `"storm+friend/<id>" friend`: four sides, in seconds. Look at it from the front.
   Signs and letters are painted as seen from behind: turn them round in x.
4. `lune run scripts/test -- hero/held hero/friend`, then the numbers and names of the studio (`systems/hero_studio/README.md`, "A new piece").

## Tools (all without Studio)

| | |
|---|---|
| `view "<look>" [set] [name]` | a look from all sides; `film <name> "pose:sec ..." pictures yaw` for a movement; `ROWS=<file>` tries poses before they are in the kit |
| `bond film <line> "<script>"` | hero and monster together: riding, jumping, popping, pulling light; `bond seats all <0..3>` everybody in the saddle; `bond hold <line> "hold 1 holdrub 1"` a kitten in her arms. The script is in its header |
| `bond film <line> "size:1 0.3 off:1 1 walk:14 1 on:1 1"` | off and on again with body's numbers; `brow:96 4` is the jump from a hill. `TRACE=1` prints where she is instead of drawing, in 10 s |
| `saddle <line>` | measures the seat and the skin around it for the four bodies of a line and writes `core/client/Hero/Fur/<line>` |
| `bond two five 3.6 6 90 two_five` | two heroes before each other, 3.6 studs apart, who do the same thing |
| `bond fond <line> <size> "nosehorse 1.35 fondhorse 3"` | she beside her monster on her own feet: two noses, a stroke; `FROM=0` before its face |
| `flank [line ...]` | where its fur is for somebody beside it, from her hands to her forehead; writes `core/client/Hero/Fur/flank`. A new line, or one with a new body, has to be measured, else nobody can stroke it |
| `puppet <scene> ...`, then `puppet.py` | the timing of a scene as a row of small figures, a hundred in two seconds |
| `clear` | hands and feet that go into her own body, in every pose and scene |
| `reach` | which angles bring a hand to a place |
| `weigh <slot>[/id]` | triangles near and far |
| `heap [heroes] [pixels]` | what a hero keeps in the Lua memory |
| `swaytest`, `face` | chains at rest; all looks of a face |

## Proofs

`pieces_1` to `pieces_8` measure every piece of every hero system, near and far; `held`, `friend` and `acts` play each thing, companion and scene;
`client_ride` boots the whole open world and rides, pops, flies and does every word of the door in it; `client_deeds` plays all that her hands do; `core/tests/HeroRide` rides a real monster through all four sizes; `client_feet` hops off, walks, gets on and
counts her entrances with the real Mount, `core/tests/HeroFeet` has the rules of it without a world; `suit` proves that she is dressed in every look; `client_hero`, `client_everybody`, `client_memory`, `client_awaken`, `client_awaken_gone` run the real client.

## Decided here

- The size of a thing changes at the wish, so a pour into her own monster has no time before the pop: her palms are in the fur in that frame, she
  is pressed down for 0.085 s, then she flies. The light arrives while she is in the air.
- A thrown rider keeps nothing in her hands: a deed ends when she is thrown.
- What the hands do is no state of the server. Of others one sees what their keys say: that they feed the one they ride (`Big.Sized` of `m_<user>_`).
  Whose hand pulled a thing small only Big can guess (`Big:Giver(key, at)`: me when I asked for it, else who stands nearest): that hero pulls.
- Whoever stands before a monster of 26 studs has no wish to wait: from a house she slides, she never sails, however high it is.
- An entrance is never played twice for the same reason: whoever gets off and on ten times a day sees it once.
- The leaf costs nothing and nobody has to put it on. Nobody falls from a hill without something to hold on to.

## Not measured yet

Only Studio can say: the time of a step with twelve heroes, the memory of twelve far ones on a phone, the frame rate of an awakening.
