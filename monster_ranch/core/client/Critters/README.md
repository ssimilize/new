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

Curls up, closes into a ball of light, cracks and bursts open. `onBurst` runs on the frame where the new form is seen.

## A fixed size

```lua
pet:Resize(1.2)        -- kitten on the flyer's back, whatever she weighs
pet:Resize(nil, 0.3)   -- grows to her real size for the trick
```

## Clothes, coats, ranks

```lua
pet:Dress({ scarf = true, hat = "party" })   -- scarf: true = the colour of her glow, or a Color3
pet:Coat("frost")   pet:Rank(6)
```

Hats: `party cap flower crown sailor propeller nightcap goggles`. Backs: `wings satchel balloon shell`. New ones are rows of shapes in `Wear.luau`.
Coats repaint her texture in the game (`Skins.luau`). If the place may not read the texture she keeps her colours, and the
light, sparks and pieces of the coat are still there; `Critters.World.skins.failed` says why.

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

A line without a folder keeps its old mesh: one entry in `Bodies.luau`, written by `python tools/bodies.py`.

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
| Most at once, quality 1 / 2 / 3 | 9 / 15 / 20 | 6 / 10 / 12 | the rest |

Posed every frame from 200 pixels, 30 times a second from 110, 20 from 50, else 10. At most 4 / 8 / 14 of them in one frame, plus those
over 260 pixels; nobody waits longer than a sixth of a second. `CrittersCrowd.spec` holds this with 20 own pets, 12 neighbours' and six giants.

## Budget

One step (`Critters.Pose`) for all: 20 full bodies, 12 light ones, the rest hidden, own pets first; posed 60, 30, 15 or 8 times
a second by size on the screen. 32 walking pets write about 105 bones a frame. Nothing here needs a connection of your own.
Pictures: `python tools/shot.py critters_moves` (also `_lines _sizes _coats _evolve _portraits`, `critters_puppet_life _own _evolve _faces _wear`); painted coats need
`PET_PICTURES`, see `scripts/runtime/MockPictures.luau`.
