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
  `Quality.luau` tries the next level again. A PC never goes below 2 by itself (`Prefs.Least`), for at 1 there are no shadows at all.
- A film of `labs/play` stays on level 3, whatever the PC manages that day (workspace attributes `Quality`, `QualityStays`).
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

## One hears how big it is

Bodies are 0 kitten, 1 horse, 2 house, 3 hill (`content/Big`), stuffs those of `content/Stuffs`. All options but `body` may be left out. Three takes of
each, chosen by themselves. `Sizes.luau` has the details; **no person has heard these yet.** Ready to call:

| Name for `Stage.Sound:Play(name, options)` | Options | When |
|---|---|---|
| `size` | `body, was, stuff, line, at` | in the frame of the tap; up and down, with her own voice when `line` is there. The body stands after 0.07 + 0.035 x larger size s |
| `size.no` | `body` | not now |
| `lights` | `count, was` | how many there are now, how many there were: a fuller chord, or notes that leave |
| `light` | `count, at` | one arrives, the count-th: one step up the ladder; at 1, 3 and 8 it stays longer, that body is full |
| `step` | `body, stuff, at` | a foot touches the ground |
| `drop` | `body, stuff, force 0..1, at` | she lands |
| `clash` | `body` winner, `other` loser, `stuff` and `line` of the winner, `soft` and `loser` (a line) of the other | second 0 of the hit. A kitten wins: the house falls after 0.42 s, the hill after 0.62 s |
| `ring.pick` | `body` | thumb on a silhouette |
| `ring.star` | `count 1..3` | a star round a head |
| `ring.bow` `ring.sit` `ring.swap` | `body, stuff, line` | begin, out, the next one jumps in |
| `ring.win` `ring.lose` `hold.keep` | | over; the lights stay with you |
| `hold.back` | `body, stuff, line` | its lights go home into it |

```lua
Stage.Sound:Voice("staticat", "growl", { body = 2, stuff = "jelly", at = head })   -- "I am a house now". All 36, an octave a size, 0.7 to 1.3 s
-- also swell, shrink (`size` says them), dizzy; and every older word with body = instead of kg =
Stage.Moment("size", feet, { body = 3, was = 1, stuff = "ink", line = "staticat" })   -- sound, dust, lens, ground, buzz in one
-- moments: size drop clash lights ring.star ring.sit ring.win ring.lose
```

**The music of a fight** is the song of the land, one bar a beat of the ring. The bar line falls on the clash:

```lua
Stage.Band:Ring({ closes = seconds until the next clash, beat = 2.4, size = 3, heat = 0.2 })   -- at the start, and at each new beat
Stage.Band:RingPower()            -- the next bar shines
Stage.Band:RingOver("won")        -- or "lost": two bars that come home, then the land. Without a word: at once (she ran away)
Stage.Band:RingHold(true)         -- it sits in your hands: a music box; false when it is over
```
`size` = the largest body the foe can still have, `heat` = stars on both sides as a share. `Stage.OnBeat` and `Stage.Beat` run at the pace of the fight
meanwhile, and four beats are one beat of the ring. No `Hush`, `Drop` or `Bang` in a fight: they send its music away.

**The light, the heart, the giant** (`Golden.luau`):

| Name | Options | When |
|---|---|---|
| `light.pour` | `count, over, at` | so many go into something **together**: one call when they start, `over` = seconds until the first arrives. A run up the ladder and the chord that stays; three are a house, eight a hill. Not one `light` for each of eight that come within 0.3 s |
| `light.fly` | `count, at` | they leave a hand |
| `light.lies` | `at` | a drop in the grass glints: every 2 or 3 s, only the nearest one |
| `heart.fly` | `count, over, at` | a heart leaves its place, `count` = the how manieth; it lands after `over` (0.62 s as in `Hud:Love`) |
| `giant.look` `giant.stand` `giant.step` `giant.breath` | `at` | whoever lies under the home opens an eye, gets up (it stands after 2.05 s), walks, breathes |

**The powers in the ring** (`Duels.luau`). `power.<id>` is for the open land; in a fight the hit falls together with the power, so there it is:

| Name | Options | When |
|---|---|---|
| `ring.ready` | `power, at` | it goes with this beat |
| `ring.power` | `power, body, slid, at` | second 0 of the hit, beside `clash`. `slid`: aimed at foil. What comes later is in the sound: the comet lands at 0.21 s, the lasso closes at 0.17 s, the black hole swallows at 1.12 s, the bubble bursts at 1.14 s, the flower shuts at 1.2 s, the whirlwind sets down at 1.38 s |
| `ring.stuff` | `stuff, body, at` | what one is made of shows itself (`Magic:Shows`); quieter than a power |

**A finger on a body, a paw on a cloud** (`Touches.luau`):

| Name | Options | When |
|---|---|---|
| `poke` | `stuff, body, at` | a finger; nine stuffs, or none |
| `cloud.pat` | `stuff, at` | a hill bats a cloud made of the land's stuff |
| `cloud.take` `cloud.drop` | `at` | between her paws; let go |
| `cloud.drink` | `count 1..8, at` | one call a second while it drinks, `count` = the second; the eighth says "full". So it stops when she walks away |
| `cloud.wring` | `at` | 1.2 s: it gives at 0.95 s, the rain is out after 2.8 s |
| `cloud.front` | `at` | the wall of colour runs past somebody: start it 1.1 s before it is there |
| `cloud.meet` | `at` | two clouds meet: thunder of wool |
| `cloud.thanks` | `count 1..12` | a heart flies up to the maker, each a step higher |

**A weather is a law** (`Weathers.luau`): `law.golden` `law.shadow` `law.aurora` `law.thunder` `law.comet` `law.candy` `law.frost` `law.ember`
`law.rainbow` `law.prism`, no options, two seconds each. One bar says which weather it is before one looks up: in the frame in which the
front has passed her (instead of a whoosh), and when she comes into a land in which it is raining already. Not for a weather that only paints.

**Every day** (`Days.luau`):

| Name | Options | When |
|---|---|---|
| `crumb` | `stuff, body, at` | one flies into the bag; nothing beside it |
| `hop.off` | `body, at` | she gets down from a kitten, horse, house, hill (from a hill she is in the air at 0.55 s) |
| `hop.open` `hop.flap` `hop.down` | `kind, at` | in that jump: what she wears opens (`wings`, `cape`, `umbrella`, `leaf`), one beat of it, she lands. The wind comes by itself |
| `hop.on` `hop.catch` | `body, at` | she leaps up (sits at 0.45 s); it picks her up at a gallop (0.48 s) |
| `morning` `morning.tells` | `count 1..4, at` | she wakes at home (2.6 s, the sun at 1.4 s); what has happened says so, one after the other |
| `learnt` `learnt.again` | `count 2..4` | a trick is told: one tone a picture, 0.17 s apart, then aha; later the strip stands there |
| `cap.up` | `at` | sunrise, **to everybody in the land**: a nightcap flies up (it hangs after 2.2 s); far away softer and duller |
| `cap.wake` | `body, at` | whoever lay under it wakes (eyes open at 0.62 s) |
| `dizzy` | `body, at` | it cannot hold this size: wobble, hic at about 1 s, then `size` with `was` |
| `stitch` | `count, at` | one stitch at the hem, the count-th of a row; ten climb |
| `egg.knock` | `count 1..3, at` | once, twice, impatiently |
| `chain.bow` `chain.flags` `chain.paw` | `at` | the first link; the gate; the paw closes at 0.35 s |

**Powers, Hills, lands, home** (`Wilds.luau`):

| Name | Options | When |
|---|---|---|
| `power.<id>` | `body, at` | the button. All twelve. A kitten: one hit at 0 s; a horse: five along a line, one every 0.125 s; a house: a ring, 0 to 0.25 s; a hill: a breath of 0.4 s, then the land in seven steps of 0.25 s |
| `hill.gong` | `at` | a Hill wakes. **Always give `at`, to everybody in the land**: the distance makes it late, soft and dull |
| `hill.rise` `hill.laugh` | `stuff, at` (`body`) | the grass tears; it holds its belly |
| `hill.pull` | `count 1..12, at` | the ribbon tightens |
| `hill.hollow` `hill.sleep` | `at` | the cave opens; it lies down again |
| `call` | `land, count 1..3, answer` | the chord of a land, one friend after the other; `answer`: the ground hums it back |
| `shape.out` `shape.lit` | `body, first` | a silhouette goes out (0.1 s after its pop); glows again; `first = true`: for the first time in her life |
| `light.catch` | | the one light that is left jumps into the hand |
| `shloop` | `body, at` | the Baron's vacuum swallows something, the gulp falls after 0.45 s |
| `topple` | `body, note 0..9, at` | a brick falls: tink, tonk, TOCK, BOMM; `note` climbs a scale of five tones |
| `home.place` `home.pocket` | `body, at` | set down; into the pocket |

**Whose ears.** One call whenever the body changes, and once after `Stage.World`. Music and air of the ground follow it, and the hour of the sky:

```lua
Stage.Listen({ body = 0 })                    -- a kitten: slow, deep, close; 1 a horse, 2 a house, 3 a hill: wind and far bells
Stage.Listen({ body = 1, dream = "halls" })   -- the tune of the land, played wrong
Stage.AtHome(true)                            -- she is in a yard, hers or a friend's: the quiet pages of the song, no drum; false at the gate
Stage.Listen(nil)                             -- the old game: seesaw and flight
Stage.Band:Stir()                             -- something begins: the music comes back (it plays 16 s, then rests up to a minute)
Stage.Band:Still(120)                         -- after a Hill nothing begins for two minutes
Stage.Works:Set({ { place = "garden", at = part }, ... })   -- who works at home now: together they are one rhythm
```
**Where it stands.** Whatever is played with `at` comes from its side: left, right, behind (duller). Nothing to do for it. What the player does
herself is played without `at`.

## Music

```lua
Stage.Band:Energy(0.1)            -- ranch 0.1, walking 0.4, climb 0.5 to 0.8, fever 1: parts come and go
Stage.Band:Hush({ roll = 0.3 })   -- only a drum roll, denser up to 1; { chord = true } one held chord; {} silence
Stage.Moment("bang", plank)       -- the breath ends: THIS moment is beat 0 of a bar. Course time 0 = this call
Stage.LandBeat() // 8     -- a number everybody in the land shares (server: workspace:GetServerTimeNow() * 2); on the ground the
                          -- music keeps to its bar lines, so what pulses with it is heard with it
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
