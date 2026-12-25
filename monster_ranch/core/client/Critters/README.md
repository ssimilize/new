# Critters

Every pet body in the game: `kernel.Core.Critters`. You say what she does; breathing, blinking, feet, springs, sound and dust
come by themselves. The full list of functions is the header of `init.luau`.

```lua
local Critters = kernel.Core.Critters
local pet = Critters.New({ line = "staticat", kg = 340, coat = "golden", rank = 3, own = true })
pet:Place(CFrame.new(0, 0, 0)) -- where her feet stand; she looks along -Z
pet:Destroy()
```

`kg` gives form and height (`Laws.bodyStuds`). `form` 1 baby, 2 teen, 3 adult, 4 mega sets the form by hand. Put
`own = true` on the player's own pets: they get full bodies first. Until a mesh has loaded she is a breathing egg.

## Going somewhere

```lua
pet:WalkTo(position, { speed = "run", face = player }):Then(function(walk) if not walk.Cut then sit() end end)
pet:Follow(character.HumanoidRootPart, 6)
pet:Stop()
```

Give her no speed and she picks one from her size. To carry her yourself (a plank, a back), call `Place` every frame.
Handles have `Done`, `Cut`, `Then(fn)`, `Wait()` and `Stop()`.

## The leap

```lua
local leap = pet:Do("jump", { seconds = 1.6, to = plank, height = 14, crouch = 0.4, show = true })
leap:Then(function() seesaw:Hit(pet.kg) end)
```

She touches `to` exactly `seconds` from now, on the frame, at any frame rate; the crouch is part of that time. `to` may be
a position or a CFrame. `show = true` is for the player's own leap only: lens, held picture and buzz of the stage.
Without `show` she lands with dust and a thud. For a flight: `Do("fly")`, `Do("fall")`, then `Do("land", { force = 1 })`.

## Acts

```lua
pet:Do("cheer", { seconds = 2 })
local nap = pet:Do("sleep")   nap:Stop()
```

`jump fall land fly eat sleep doze lie sit yawn stretch cheer wave pet shy proud shake sneeze tumble bump shove peek shiver
curl hop trick roll dance`. `doze` sleeps with one eye open. Without `seconds`, lasting acts run until `Stop`.
`pet:Mood("sleepy")` colours everything she does; `pet:LookAt(thing)` turns eyes and head, `nil` lets her look by herself.

## Feeding and growing

```lua
Critters.Treat(berry.Position)          -- pets near it look
pet:Do("eat", { seconds = 1.2 })
pet:Gulp(1)                             -- a mouthful travels from mouth to belly
pet:Grow(newKg, 0.8)                    -- swells a little too far and settles; call it as often as you like
```

## Evolution

```lua
pet:Evolve(3, { kg = 5200, seconds = 6, show = true, onBurst = function() counter:Set("Tigerbolt") end })
```

`pet:Pop(2)` changes the form in one frame and without a show. Is the new body not made yet, she keeps the old one, at whatever height you
tell her, until it is: never an egg in between. It says whether she has changed already.

Curls up, closes into a ball of light, cracks and bursts open. `onBurst` runs on the frame where the new form is seen.

## Any size

```lua
Critters.New({ line = "staticat", form = 3, size = 26 })   -- the height in studs, whatever the form
pet:Resize(96, 0.4)    -- a hill; the same mesh, nothing is loaded
pet:Resize(nil, 0.3)   -- back to what she weighs
```

Form and height are two things: a baby may be 96 studs high and a mega 2. Every height from 2 to 150 is one and the same mesh in
memory (`CrittersWild.spec`); strides, bounce, voice and dust go with the height by themselves.

## Carrying her, and the ground

```lua
pet:Drive(speed, turn)          -- every frame, beside pet:Place(cframe): her legs run to the way you make her go; nil ends it
local walk, run = pet:Speeds()  -- studs a second at the height she has now
Critters.Floor(function(x, z) return Ground.Height(x, z) end)   -- once: whoever walks stays on it and leans into the slope
```

`Place` alone leaves her legs still. Where `Floor` answers nil she walks at the height of her goal.

## Clothes, coats, ranks

```lua
pet:Dress({ scarf = true, hat = "party" })   -- scarf: true = the colour of her glow, or a Color3
pet:Coat("frost")   pet:Rank(6)
```

Hats: `party cap flower crown sailor propeller nightcap goggles`. Backs: `wings satchel balloon shell`. New ones are rows of shapes in `Wear.luau`.
A coat is a second picture for the body she has, no body of its own: `Kept` holds each picture once more in a small form (brightness for
every point, colour for every four; 96 KB for a light body), `Skins` lays the colours of the coat over it, 1 ms a frame, and all who have the
same shape share the result (0.33 MB). Face and glowing cloud stay as they are. What nobody wears goes after half a minute.
If a picture cannot be painted she keeps her colours, with the light and sparks of the coat; `Critters.World.skins.failed` says why.

### A weather that changes everybody

```lua
Critters.Ahead("golden", 20)   -- about ten seconds before: painted for every body in sight and for who comes into sight meanwhile
pet:Coat("golden", true)       -- she wears it in the same frame, with a shake and a glitter (without a sound: the weather is heard)
pet:Coat(nil, true)            -- her own colours, at once
```

Lamp, beams, pieces and companion of a coat are for the 3, 8 or 14 nearest (by quality), one thin glitter for the next, only the colours for
the rest (`GLOW` in `init.luau`). What it costs depends on how many shapes there are (line, form, stuff), not on how many monsters: twelve
shapes in a new look are 4 MB and about a third of a second of work, spread out.

## What she is made of

```lua
local cat = Critters.New({ line = "staticat", form = 3, stuff = "jelly" })   -- an id of content/Stuffs; nil = as she was built
cat:Stuff("foil")                       -- she keeps the body she has until the new one is made (a second or two)
cat:Bathe("moon", 1):Then(fn)           -- the same in front of everybody: a liquid rises through her, below it she is new
Critters.Preload("staticat", 3, "jelly")
cat:Poke(hero.Position, 1)              -- a finger: jelly trembles, foil sails off, clay keeps the dent for a while; with its sound
```

`Stuffs/` makes the body on this client out of the plain one: `Form` finds out what is skin, face and seam, `Recipes` has one row for each
stuff (shape, picture, small pieces, material), `Manner` one row for how it moves. A stuffed body is a template of its own in `Meshes`, shared
by all who wear it and worn instead of the plain one, so nobody is in memory twice. One is made at a time, the largest on the screen first; what
nobody waits for any more is not made. A line that the workshop built of that very stuff (Staticat is ink, Jellow jelly ..) keeps its hand-made
body and only moves that way. Order: her picture, the stuff, the colours of the coat, the coat's light and sparks, Big's gold.

## Holding things

```lua
local letGo = pet:Attach(basket, "back", CFrame.new(0, 0.5, 0))   -- head back mouth neck feet eyes
light.Parent = pet:Anchor("head")
```

## Pictures

```lua
local frame, pet = Critters.Portrait("castlet", 3, { coat = nil, turn = false, act = "cheer" })
frame.Parent = card
```

A ViewportFrame with all of her in it, crown, hat and stars too: centred, about 80 percent of the frame's smaller side,
always from the front three quarters and a little above. Beams, particles and lights do not show in ViewportFrames, so
the light of a coat does not either. Destroy the frame and she is gone. She stays large if the card changes shape.

## Her own moves, and who flies

```lua
pet:Tricks()                    -- { "zapped", "ride", ... }: moves only her line has in this form
pet:Own("ride"):Then(fn)        -- without a name the next one; a line without any does her usual trick
Critters.Watch(flyer, function() return flyer.Position end)   -- pets near look up at her; nil ends it
```

By herself she shows one when she is well, has room around her and is large enough on the screen, at most one pet every nine seconds.

## Bodies from the workshop

A line with a folder in `content/pets/` has the hand-made bodies of the pet workshop, moved by the workshop's own solver. For whoever
uses `Critters` nothing changes. To bring in a line, or one that was changed:

```sh
python tools/pets.py staticat       # shapes, bones, moves and the shared runtime, all in one; then run the specs Critters* and bodies
```

| File | What it does |
|---|---|
| `Puppet` | one body: turns acts, leaps, weight and looks into the workshop's channels, poses the bones |
| `Stunts` | the game's acts in the workshop's words |
| `Stories` | how a line evolves in its own way; a line without a story closes into the ball of light (`Show`) |
| `Sparks`, `Kit/Fx` | the drawn effects of its moves, made on the device, one at a time, gone after 8 seconds |
| `Shapes`, `Unpack` | packed shapes and pictures into baked meshes, 3 ms a frame |
| `Dice` | the workshop's `Random`, thrown with `Packages.Rng` |
| `Kit/**` | generated from the workshop: change it there |

The shapes stay on the server (`systems/bodies`) and are sent when a client is about to see them: the light copy first, then the full
one; her next form while she still eats. Bodies nobody wears go after a minute, except the last ten.

A line without a folder keeps its old mesh: one entry in `Bodies.luau`, written by `python tools/bodies.py`. All 36 lines have a folder, so the
file only serves the specs: `scripts/project` leaves it out of the place.

### What it weighs (Staticat, measured 23 Dec 2026; 36 lines are 36 times that)

| | One line | 36 lines |
|---|---|---|
| On disk and in the place file | 1.54 MB | 55 MB (budget for the whole place: 80) |
| Sent to everybody at the door (bones) | 38 KB | 1.4 MB |
| Sent for a form when she is seen | light 56 to 132 KB, full 140 to 266 KB, egg 67 KB | only what is seen: about 2.5 MB if all 36 stand there |
| Triangles, near / far | 12,300 to 22,700 / 3,700 to 8,400 | |
| Memory of one body, estimated | near 1.1 to 2 MB of mesh + up to 5.6 MB of picture; far 0.3 to 0.8 + up to 1.4 | the crowd below: at most about 165 MB on quality 3, 85 MB on quality 1, if every pet is another form |

The memory is computed from 0.09 KB a triangle (measured) and pictures without compression; `labs/critters` shows the real one. What an upload would change: `design/pets-upload.md`.

A part's picture has at most 512 dots near and 256 far (`tools/pets.py`, `MOST`): four of them share one of 1024 or 512.

### On the ground

The solver keeps belly, chest, rump, chin, elbows and tails on the ground under her (`keel` in the rig), whatever she stands on.
`Puppet:_floor` tells it when there is none: in a flight, a fall and the air of a jump what hangs may hang. Who has only
stood or walked for a second does without the check, which is up to a third of the solver's work. The bowl and the food of
`pet:Own("eat")` stand where her mouth arrives (`solver.meal`). `CrittersGround.spec` holds both; the scene is `critters_puppet_ground`.

### Distances

| | Full body | Light body | Hidden |
|---|---|---|---|
| By size on the screen | from 72 pixels (back to light under 50) | below | beyond 420 studs, large ones further |
| A pet of 3 studs on a PC / on a phone of 568x320 | to 32 / 10 studs | beyond | |
| Most at once in the open world, quality 1 / 2 / 3 | 4 / 8 / 12 | 14 / 22 / 26 | the rest |
| In the old game | 9 / 15 / 20 | 6 / 10 / 12 | the rest |

Posed every frame from 200 pixels, 30 times a second from 110, 20 from 50, else 10. At most 4 / 8 / 14 of them in one frame, plus those
over 260 pixels; nobody waits longer than a sixth of a second. `CrittersCrowd.spec` holds this with 20 own pets, 12 neighbours' and six giants.

### What is loaded when (`Limits.luau`)

1. A new pet starts with the **light** copy of her form. Only who is larger than 50 pixels in the next step asks for the full one,
   and wears the light one until it is there. A herd in the distance never loads a full body.
2. The full bodies go to the largest on the screen, own pets counting four times. Who falls under 50 pixels goes back to light, who is
   further than 420 studs (a big one: 140 times her height) shows nothing.
3. All bodies of the workshop together may weigh 50 / 110 / 160 MB by quality (`Critters.Stats().mb`, computed from triangles and
   pictures). Above it nobody new gets a full body: she stays light until somebody has gone.
4. What nobody wears stays for a while: the last 4 / 8 / 10 bodies, the others 20 / 40 / 60 seconds. Above the limit of 3 everything
   unworn goes after five seconds.
5. Same line and form = one template, however many stand there and however large. So **families cost, numbers do not**: about
   7 MB for a full form, 2 MB for a light one. A weak phone has room for 4 full forms and 10 light ones at once: at most about
   five families in one place. Another stuff of the same form is a template of its own.

6. **The rule of the crowd** (weakest quality, more than 24 bodies in sight): full bodies only for your own, for `role = "close"`
   (who is fought, held, looked at), for a woken `"hill"` within 200 studs and for the `"ridden"` ones of the three nearest players.
   A `"tail"` (runs behind somebody else) is not drawn, all others wear the light body, up to 100 of them, and move 15 times a
   second. Say it in `Critters.New{ role = ... }` or later with `critter:Role(...)`; without a role she is one of the many.
7. **The order in which bodies are made** (`Meshes:_rank`): who has been told to change size and waits for it; her own in the size she
   is; the one she is about to meet (`Critters.Foe`: its size small, then whole, then small copies of the other three, then those whole);
   her other sizes; all others, the largest on the screen first. Who comes later pauses in the middle of the work. A monster that is not
   in the stuff it was born in is sewn on this device and takes longest. `Critters.Stats().made` says of the last sixty when they were
   asked for, how long they waited and how long they took.
8. Until her first body is there she sleeps curled up in her family's colour (`Wear.egg`), then uncurls with a small pop.

## Budget

One step (`Critters.Pose`) for all; the most bodies at once see above, the rest hidden, own pets first; posed 60, 30, 15 or 8 times
a second by size on the screen. 32 walking pets write about 105 bones a frame. Nothing here needs a connection of your own.
Pictures: `python tools/shot.py critters_moves` (also `_lines _sizes _coats _evolve _portraits`, `critters_puppet_life _own _evolve _faces _wear`); painted coats need
`PET_PICTURES`, see `scripts/runtime/MockPictures.luau`.
