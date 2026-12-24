# Stage: light, camera, effects, sound and music

Get it as `ctx.Stage`. It owns time: freeze or slow the stage, and shows, effects and cameras follow. See it all without Studio:
`python tools/shot.py stage_effects --strip 6` (also `stage_moments`, `stage_camera`, `stage_looks`). Songs to listen
to: `build/listen/*.wav`; what still has to be judged by ear: `tools/listen.md`.

**Start with a moment.** It has the sound, effect, held picture, lens, light and buzz in the right order:

```lua
Stage.Moment("land.giant", feet, { size = 1.2 })                -- the place on the ground
Stage.Moment("legendary", middle, { colour = rarityColour }) -- the middle of the thing: light shines from behind it
```
`land.light` `land.heavy` `land.giant` `hazard` `bang` `fever` `floor` `bullseye` `crack` `hatch` `rare` `legendary` `evolve`
`birth` `record` `fullbeat`. Options: colour, size, pitch, volume, normal, ground. It returns a show (`:Skip()`).
The light breaks out 0.5 s after the start of `rare`, 1.0 `legendary`, 0.6 `evolve`: swap the model then.

## World

```lua
Stage.World("moon", 0.4)          -- light and sky, dust of the world, its song from the next bar line on
```

## Time and shows

```lua
Stage.Freeze(0.05)                -- held picture: 0.034 a hazard, 0.05 a landing, 0.085 a giant
local cancel = Stage.Slow(0.5, 0.6)
local show = Stage.Show({
	{ 0, function(skipped) egg:Open(skipped) end },             -- skipped: set the end state, leave out the effects
	{ 0.4, function(skipped) if not skipped then Stage.Moment("hatch", eggMiddle) end end },
	hide = true,                                               -- the HUD leaves and comes back as it was
})
show:Then(home)                   -- show:Skip() runs the rest at once, show:Stop() does not; show.Done is Live
```
`Stage.Time()` is the speed of the stage (0 while held). `ctx:OnStep` gives real time: use `dt * Stage.Time()`.

## Camera

```lua
-- The climb of design/DIRECTION.md: 22 studs behind, never steeper than 52 degrees, 60 percent of the way sideways.
ctx:OnStep(moveFlyer)             -- first the things, then Take: steps run in the order they were added
local chase = Stage.Camera:Take({ name = "Climb", priority = 20, blend = 0.5, step = function(dt)
	local ahead = Vector3.new(0, math.sin(STEEP), -math.cos(STEEP))
	local from = Vector3.new(side, at.Y, at.Z) - ahead * 22
	return CFrame.lookAlong(from, ahead) * CFrame.Angles(math.rad(9), 0, lean), 76 + 14 * speed, at
end })                            -- cframe, lens, and what must stay in sight (slides in front of walls)
chase:Release(0.8)                -- to the next lower one, or home to the player
Stage.Camera:Play({ name = "Top", priority = 30, blend = 0.7,          -- a prepared shot; .Done is Live
	{ time = 0, position = pathA, target = flyer, fov = 64 },           -- places may be functions, asked every frame
	{ time = 0.9, position = pathB, target = flyer, fov = 52 } })
Stage.Camera:Shake(0.4, where)    -- 0..1; Kick({ fov = 26, roll = 4, push = -1 })
```
Highest priority films; blends keep the speed of the picture. The step gets stage time. `core/tests/scenes/stage_camera.luau`
is a whole flight. Never write `workspace.CurrentCamera` yourself.

## Effects

```lua
Stage.Fx:Burst("stars", star.Position)                               -- options: colour size count glow normal ground
Stage.Fx:Burst("ring", hoop.Position, { normal = hoop.CFrame.LookVector })
local tail = Stage.Fx:Loop("comet", flyerPart); tail:Set(0.5); tail:Stop()
local ribbon = Stage.Fx:Trail(flyerPart, { width = 1.5, life = 0.7 })  -- Stop both when the thing goes
Stage.Fx:Wave(where, { size = 2 })
Stage.Fx:Fly({ from = pet, to = jarButton, count = 240, kind = "star", each = function(amount) shown += amount end })
Stage.Fx:Pop(ctx.UI.Say("PERFECT"), where, { colour = gold, size = 2 })     -- the text comes translated
Stage.Fx:Lines(1); Stage.Fx:Edge(gold, 0.5)                           -- both stay until you set 0
Stage.Fx:Flash(colour, 0.2, 0.4); Stage.Fx:Confetti()
```
Along with a thing that moves: `Burst(name, part, { ride = part, stream = wind })`, `Loop(name, part, { ride = true, stream, life, count })`,
`loop:Stream(wind)`; ribbons `Trail(part, { at = aside, solid = true })` (paint, not light). At 100 studs a second whatever does not ride is gone at once.
Burst: dust step land wave impact · stars ring chain fever coin comet rocket sparks · bubbles crumbs feathers smoke splash paint
snow embers petals hearts zzz shatter · crack hatch rare legendary evolve birth confetti. Loop: comet fever sparks bubbles smoke
snow embers petals hearts zzz rain fireflies, `trail.<loop>` (`content/Trails.luau`, recipes in `Tails.luau`). Kinds of Fly: star coin heart crumb. Size 1 is the player; a pet of 20 studs is about 4.
A new effect is a recipe in `Effects.luau`; `floor.<craft>` and `evolve.<craft>` are made in `Crafts.luau`, `fever.<craft>` in `Fevers.luau`.

## Big moments

One call has sound, effect, lens, held picture and buzz. `craft` is a world's id (left out: where the player is), `size` 1 = the player.

```lua
Stage.Moment("bang", feet, { kg = 4000 })            -- a sock at 20 kg, the picture jumps at 100 t
Stage.Moment("floor", flyer, { craft = "jelly", ride = part, stream = wind })
Stage.Moment("evolve", pet, { craft = her.world, size = 1.5, colour = her.glow })
Stage.Moment("hatch", egg, { rarity = "legendary", colour = glow })
Stage.Moment("fever", flyer, { craft = "clay" })
-- fullbeat record bullseye together (24 at once) birth (she goes to the stars) first page land.light land.heavy land.giant hazard
```

## The ground

```lua
local remove = Stage.Ground:Add(model)               -- it hops when a giant lands ("land.giant", bangs from 8 t on), and stands where it stood
Stage.Ground:Add(function(rise, tilt) end)           -- for a thing that moves by itself
Stage.Ground:Print(feet, 5, { craft = "moon" })      -- a footprint that heals, in nine crafts
```

All of it in one picture: `python tools/shot.py fx_gallery --strip 8 --size 568x320`. The ranch that hops: `fx_snowglobe`; the ten coats: `fx_coats`.

## Light

```lua
Stage.Light:Look(Stage.Light.deep("clay", 3), 1)                       -- zone 3 of the Deep Sky
local storm = Stage.Light:Push("storm", nil, 0.6); storm:Release(1)    -- also fever birth morning dark, or your numbers
```
The numbers of a look (`Looks.luau`) are written against each other; `Measure.luau` alone decides what the engine gets. The owner, 24 December 2026:
"the lighting in the studio its making everything look washed out". Measured on pictures of the ranch by day, before and after: light 0.78 and 0.61,
strength of colour 0.34 and 0.53, nearly white 18 % and 4 %. What keeps it so:

- Matt things mirror no sky (`mirror` to the third power), sun and shade together stay about one, the air is thin, white blooms late.
- Things from 5 studs on throw a shadow from level 2 on, those from 2.6 on at level 3 (`World/Kit`). A slow start does not leave the game on level 1:
  `Quality.luau` tries the next level again.
- Fever turns the whole sky gold (`Looks.Changes.fever`), its rim is thin and in the colour of the world; the horizon of Toon Meadows is blue, not white.
- What brings its own drawn shade (the heroes' clothes) is painted for this light: `Toon.fit` in `systems/hero_fx`.
- Judge colours in the engine, not in the headless pictures alone: a board of painted squares stands in `labs/pitch/board.luau`.

## Sound and buzz

```lua
Stage.Sound:Play("land", { at = part, pitch = 0.8, volume = 1 })       -- names: Stage.Sound:Names() and tools/listen.md
local midi, wait = Stage.Sound:Note(chain)                             -- a tick now, the tune's next step on the next eighth
local wind = Stage.Sound:Loop("wind", { volume = 0.2 }); wind:Set(0.8, 1.3); wind:Stop(0.5)
Stage.Sound:Voice("staticat", "happy", { kg = 300, at = head })        -- happy asks eats effort giggle snore proud surprised sad ...
Stage.Buzz("medium")
```
Everything with a note moves into the key of the song by itself. `line` and `kg` in the options of `Play` let a pet speak in her own voice
(cheer, jump, yawn, squeak ...); critters do that already. What the player does and what answers: `audio/ACTIONS.md`.

## Music

```lua
Stage.Band:Energy(0.1)            -- ranch 0.1, walking 0.4, climb 0.5 to 0.8, fever 1: parts come and go
Stage.Band:Hush({ roll = 0.3 })   -- only a drum roll, denser up to 1; { chord = true } one held chord; {} silence
Stage.Moment("bang", plank)       -- the breath ends: THIS moment is beat 0 of a bar. Course time 0 = this call
Stage.OnBeat(bob); Stage.OnBeat(clap, 2); Stage.ToBeat(4)     -- 120 a minute: a beat is 0.5 s; seconds to the next bar
Stage.Band:Hit("tom", { pitch = 1.4 }); Stage.Band:Duck(0.3, 1); Stage.Band:Resume()   -- on the next bar line, gently
```
After `bang` a thing that hangs at course time `t` is met on beat `t * 2`: put stars on multiples of 0.25 s. Slow motion does not
slow the band. A song is one book in `Songs/` with pages for home, roll, climb, fever, top, dive and landing; the band turns them by itself:
`Hush({ roll })` then `bang` is a climb, `Hush({ chord })` then `Band:Bang()` a dive, the sound `parachute` the landing. How to write one: header
of `Music.luau`. The air of a place (birds, wind, a projector, the echo) follows the song and the hour: `Rooms.luau`; nobody calls it.

## Limits it keeps

At most 40 emitters, 48 chunks of debris, 3 lamps, 8 trails, 12 effect voices, 8 for caught stars, 12 for
the air, 32 for the band (14, 10, 0, 8, 8, 5, 4, 16 on quality 1). Pools empty 8 s after
the last effect. Reduced motion: no shake, kick, lean, lines or confetti, weak flashes, and `Fly` arrives at once.

## What moments cost

Measured without Studio on a PC (`core/tests/StageCost.spec.luau` writes `build/effects/costs_moments.md` and fails over 160 particles on a
weak phone, 420 on the best). A phone needs three to six times as long for the script. Debris are parts, taken from a pool.

| Moment | Particles, weak / best | Debris | Emitters | Worst frame of script, ms |
|---|---|---|---|---|
| bang, 20 kg | 3 / 6 | 0 / 0 | 2 / 2 | 0.3 / 0.2 |
| bang, 4 t | 15 / 34 | 5 / 12 | 4 / 4 | 0.9 / 0.8 |
| bang, 100 t | 33 / 75 | 10 / 30 | 8 / 8 | 1.6 / 4.9 |
| fullbeat | 20 / 43 | 0 / 0 | 7 / 7 | 0.4 / 0.2 |
| record | 27 / 64 | 0 / 0 | 6 / 6 | 0.3 / 0.3 |
| bullseye | 17 / 39 | 0 / 0 | 5 / 5 | 0.2 / 0.2 |
| together | 62 / 148 | 0 / 0 | 7 / 7 | 0.4 / 0.4 |
| birth | 43 / 100 | 0 / 0 | 8 / 8 | 0.2 / 0.3 |
| first | 30 / 70 | 0 / 0 | 6 / 6 | 0.3 / 0.3 |
| page | 15 / 34 | 4 / 10 | 4 / 4 | 0.6 / 0.9 |
| land.light | 6 / 13 | 2 / 6 | 2 / 2 | 0.4 / 0.6 |
| land.heavy | 16 / 37 | 5 / 12 | 6 / 6 | 0.7 / 0.8 |
| land.giant | 16 / 37 | 5 / 12 | 6 / 6 | 0.6 / 0.8 |
| hazard | 7 / 18 | 2 / 5 | 2 / 2 | 0.4 / 0.5 |
| hatch, common | 6 / 14 | 4 / 9 | 2 / 2 | 1.1 / 0.8 |
| hatch, uncommon | 11 / 23 | 4 / 11 | 4 / 4 | 0.6 / 0.9 |
| hatch, rare | 20 / 44 | 6 / 14 | 6 / 6 | 0.8 / 0.9 |
| hatch, legendary | 33 / 77 | 7 / 18 | 7 / 7 | 0.6 / 1.8 |
| floor (the dearest of nine crafts) | 19 / 45 | 6 / 14 | 4 / 4 | 0.9 / 1.3 |
| evolve (the dearest of nine crafts) | 42 / 97 | 6 / 14 | 9 / 9 | 2.8 / 1.0 |
| fever (the dearest of nine crafts) | 23 / 51 | 5 / 12 | 5 / 5 | 0.6 / 0.7 |

A coat adds 11 to 29 parts and 2 to 8 lights and emitters to one pet (`core/client/Critters/Wear.luau`). A jolt of the ground moves 16, 40 or 80 things
by quality, for about a second; nothing while all is still. Footprints: at most 14, four parts each.
