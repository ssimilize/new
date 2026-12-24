# Hero

Everybody on the ranch is their own hero. The characters of Roblox go on walking, unseen; the heroes stand on their feet.
What one wears is chosen in `systems/hero_studio`; what a hero is, how she moves and what a piece must be stands in `design/HERO.md`.

## Where things are

| Part | Place |
|---|---|
| Body, sewing, paint, poses, scenes, sway, mood: numbers only, no Roblox objects | `packages/Wear` |
| The same as instances: one hero, the one who walks, the one who flies, live pictures, awakening | `core/client/Hero` |
| Who is a hero, what they wear, what others see of a dance | `src/client/init` (its header is the API) |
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
| `feed` | `count` | both palms into the fur of the one she rides |
| `no` | | that does not go: a shake of the head, and she shows empty hands |
| `call` | `size` 0..3 | down on her heels and two fingers; slap on the thigh and point; fists on the hips and a stamp; both arms to the sky |
| `power` | `id` of `content/Powers` | the twelve, each its own |
| `won` / `lost` | `n`? | six ways to have won, two to laugh at oneself; never the same twice in a row |
| `hold` | `critter`, `game`? | a kitten in her arms. `game`: `rub scratch rock lift still tickle hum look`, or `sneeze` (2.1 s) and `cheek`. Put the kitten at `walker.Hero:Cradle()` every frame |
| `job` | `id` = a place of `systems/work` | she shows that work with her own hands; her stroke falls at 0.35 s, when the place itself answers, then she looks: now you |
| `feel` | `id`, `n`? | the wheel: `wave laugh dance sit cheer thank sorry sleep` |
| any act or pose | `seconds`? | `packages/Wear`: `amazed`, `lookout`, `hug`, ... |

`at` as a function is asked every frame, so she keeps hold of what moves. `done` = fn, called once when it is over.
By herself she hears `Big.Sized` (pull, pour, feed), `Big.Refused` (no) and `Big.Held` (reach): nobody calls her for light.

## On a monster

Lane `body` says where: `walker:Carry({ place, pose, size, ride = { critter, size, speed, full, turn, vy, air, climbs, glides, swim } })` every frame. How she is there
is `core/client/Hero/Ride`: she lies on a kitten, rides a horse, stands on a house and at the bow of a hill; she has weight, looks into the bend,
is thrown up by a pop (six ways up, six down, never one of the last two) and laughs. Hands, knees and soles lie on the real skin: `Fur/<line>` is a
map of the distance to it around the seat of all four bodies, made by `tools/saddle`. **A line whose shape has changed needs it again:**
`lune run systems/hero/tools/saddle <line>`. A line without a map is ridden as before (`place` and `pose`).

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
| `saddle <line>` | measures the seat and the skin around it for the four bodies of a line and writes `core/client/Hero/Fur/<line>` |
| `puppet <scene> ...`, then `puppet.py` | the timing of a scene as a row of small figures, a hundred in two seconds |
| `clear` | hands and feet that go into her own body, in every pose and scene |
| `reach` | which angles bring a hand to a place |
| `weigh <slot>[/id]` | triangles near and far |
| `swaytest`, `face` | chains at rest; all looks of a face |

## Proofs

`pieces_1` to `pieces_8` measure every piece of every hero system, near and far; `held`, `friend` and `acts` play each thing, companion and scene;
`client_deeds` plays all that her hands do; `core/tests/HeroRide` rides a real monster through all four sizes; `suit` proves that she is dressed in every look; `client_hero`, `client_everybody`, `client_memory`, `client_awaken`, `client_awaken_gone` run the real client.

## Decided here

- The size of a thing changes at the wish, so a pour into her own monster has no time before the pop: her palms are in the fur in that frame, she
  is pressed down for 0.085 s, then she flies. The light arrives while she is in the air.
- A thrown rider keeps nothing in her hands: a deed ends when she is thrown.
- What the hands do is no state of the server. Of others one sees what their keys say: that they feed the one they ride (`Big.Sized` of `m_<user>_`).
  Whose hand pulled a thing small nobody is told, so a friend's rope of light is not seen yet.

## Not measured yet

Only Studio can say: the time of a step with twelve heroes, the memory of twelve far ones on a phone, the frame rate of an awakening.
