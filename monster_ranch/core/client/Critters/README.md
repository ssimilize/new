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

## Replacing a body, adding animation

A body is one entry in `Bodies.luau`, which `python tools/bodies.py` writes. A pet animated by hand replaces a line with
an entry of her own: `mesh`, `light?`, `texture`, `bounds`, `bones`, and if there are any, `clips`:

```lua
clips = { walk = { seconds = 0.8, loop = true, bones = { head = { x, y, z, x, y, z, ... } }, shift = {} } }
```

A clip with the name of an act, or `idle`, `walk`, `run`, takes the place of the computed movement; springs, looking, blinks,
squash and jump timing stay. Turns are radians in her own axes: x nose up, y to her left, z leaning to her left.

## Budget

One step (`Critters.Pose`) for all: 20 full bodies, 12 light ones, the rest hidden, own pets first; posed 60, 30, 15 or 8 times
a second by size on the screen. 32 walking pets write about 105 bones a frame. Nothing here needs a connection of your own.
Pictures: `python tools/shot.py critters_moves` (also `_lines _sizes _coats _evolve _portraits`); painted coats need
`PET_PICTURES`, see `scripts/runtime/MockPictures.luau`.
