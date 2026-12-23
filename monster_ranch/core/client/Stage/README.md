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
Burst: dust step land wave impact · stars ring chain fever coin comet rocket sparks · bubbles crumbs feathers smoke splash paint
snow embers petals hearts zzz shatter · crack hatch rare legendary evolve birth confetti. Loop: comet fever sparks bubbles smoke
snow embers petals hearts zzz. Kinds of Fly: star coin heart crumb. Size 1 is the player; a pet of 20 studs is about 4.
A new effect is a recipe in `Effects.luau`.

## Light

```lua
Stage.Light:Look(Stage.Light.deep("clay", 3), 1)                       -- zone 3 of the Deep Sky
local storm = Stage.Light:Push("storm", nil, 0.6); storm:Release(1)    -- also fever birth morning dark, or your numbers
```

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
