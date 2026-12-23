# The shared layers: what every system is built with

Five pieces, one builder each: the **snapshot tool** (how we see the game without Studio), the **interface kit**
(`core/client/UI`), the **stage** (`core/client/Stage`: camera, effects, sound, light), the **critters**
(`core/client/Critters`: pet bodies that move) and the **world kit** (`core/client/World`). Read `ARCHITECTURE.md`
first, then sections 1 and 2 here, then your own section. What the game is: `design/PITCH.md`.

## 1. What it has to feel like

A player is the small one among giants. A kitten becomes a mountain, and when the mountain jumps, the player flies
through nine worlds, each made in another art style. Three things carry the look of the whole game:

1. **Weight.** Small things are quick and light, big things are slow and shake the ground. Every step, landing and
   button has squash, stretch and follow-through. Nothing slides, pops in or stops dead.
2. **The beat.** Everything runs on one clock of 120 beats a minute (`Stage.Beat`). Flowers nod, lamps blink, islands
   bob, pets step, rings pulse on it; stars and rings of a flight hang on its eighths, so catching them plays the tune.
3. **Nine crafts.** Toon is ink and flat colour, Jelly is clear and wobbles, Clay has thumbprints and moves twelve
   poses a second, Plush is felt and stitches, Foil mirrors fairground lamps, Painted is wet brush strokes, Film is black
   and white with one gold thing, Fluff is fur and wool, the Moon is dust and hard light. The interface wears the
   same craft as the world the player is in. Colours: `content/Worlds.luau`. Never a grey default, never plain plastic.

Quality bar: a still frame of any screen or place could be the game's store picture, and a stranger can tell from it what
the game is about. Surprise beats completeness: one thing that makes a child laugh is worth ten correct ones.

## 2. Rules for all five

- You own your folder and your specs (`core/tests/<Layer>*.spec.luau`) and scenes (`core/tests/scenes/<layer>_*.luau`).
  Shared small libraries exist: `Live`, `Bin`, `Pool`, `Signal`, `Ease`, `Spring`, `Num`, `Rng`. Do not write a second one.
- `init.luau` returns the module; `Attach(kernel)` runs once before any system. Reach another layer through
  `kernel.Core.Stage` and so on **when you call it**, never at load, and work without it (it may be missing in a test).
- Run every frame only through `kernel.Steps:Add(fn, { name = "Critters.Pose", hz? })`. Multiply your `dt` by
  `Stage.Time()` (1, 0 during a freeze, 0.3 in slow motion) when you move something in the world.
- Everything you create goes in a `Bin` or a `Pool` with a maximum. `kernel.Prefs` (Motion, Quality, Effects, Music, Haptics,
  LeftHanded, Language) is read live: a change shows at once.
- Unknown engine classes: `scripts/runtime/RobloxMock.luau` has an OVERLAY table; add what you need there (re-read the file
  right before each edit and change only your lines, others do the same). Create anything newer than 2025 through a
  guarded helper, so an old client shows the plain version instead of an error.
- No uploads, no asset ids of our own except the pets' (section 6). What the engine can do without uploads, with
  sources: `design/engine-facts.md`. When it matters, check the page there again; do not trust memory.
- What is settled by those facts: no Glass where something transparent stands behind it (use SmoothPlastic with Transparency);
  no UIBlur, particle warp, erosion or coat materials (Studio beta); UIShadow, all UIGradient types, ParticleEmitter2D and
  `Atmosphere.StartDistance` are live; a client can hold only about 8 live EditableMeshes, so nothing of ours keeps one alive
  (section 7 bakes them on the server); outlines are part of the mesh, `Highlight` is only for the one thing the player points at;
  `rbxasset://` files are proven on PCs only, so each has a plain replacement.
- Phone budget for the whole game while flying: 33 ms a frame on a weak phone, of which your layer may use 3 ms of
  script; 1,500 parts in view, 40 particle emitters running, 12 lights. `Quality` 1 is that phone.
- Every public function has one line of documentation in the header of `init.luau`. Write `README.md` in your folder:
  how to use it, with one example per part, at most 120 lines. Other builders will read only that.
- You are done when your specs pass, your scenes render and you looked at the pictures yourself and fixed what
  was ugly, cut off or dull, and `python tools/check.py --jobs 3` is green.

## 3. Snapshot: seeing the game without Studio

`python tools/shot.py <scene> [--out folder] [--strip 4] [--gif] [--size 1136x640]` runs a scene file in Lune against the real
client code in the Roblox mock, writes JSON, draws it in headless Chrome with three.js and HTML, and prints the paths of the
PNGs. A scene is `core/tests/scenes/<name>.luau` or `systems/<id>/preview/<name>.scene.luau`:

```lua
return function(s)            -- s: the scene helper
	local critter = s.Core.Critters.New({ line = "staticat", form = 2 })
	critter:Place(CFrame.new(0, 0, 0))
	s:Camera(CFrame.lookAt(Vector3.new(6, 4, 8), Vector3.new(0, 2, 0)), 50)
	for index = 1, 6 do s:Step(0.1) s:Shot("walk " .. index) end  -- several shots make a strip
end
```

`s.Core.UI/Stage/Critters/World`, `s.Content`, `s.Packages`, `s.kernel`; `s:Play({ systems = {...} }, function(c, h, player) ... end)`
runs the real server and client of those systems instead (the ClientHarness), for pictures of real screens.

Must draw, close enough to judge composition, colour, layout and motion: every Part shape and SpecialMesh, meshes
generated at run time (the mock keeps their vertices, normals, UVs and vertex colours; a baked copy draws the same), the pets' uploaded meshes with skinning (section 6 says where
their files are), all materials with a fitting look (Neon glows, Glass hides transparent things behind it as in the engine, Foil and Metal
mirror the sky, Fabric, Grass, Snow, Plaster, ForceField), back faces not drawn unless `DoubleSided`, Highlights as outline and fill, Beams, Trails, ParticleEmitters (their particles at that moment),
BillboardGui, SurfaceGui, ViewportFrames, sky, sun, shadows, Atmosphere, Bloom, ColorCorrection, DepthOfField, and the whole GUI:
layouts, constraints, UIScale, gradients of all types, strokes, corners per side, UIShadow, rich text, rotation, clipping,
CanvasGroup transparency, Path2D, images made at run time, the built-in fonts.

One scene with four shots takes under 10 seconds. At most two pictures are drawn at the same time on this PC (a lock file with a
time limit), because five builders use the tool and memory is short; Chrome is always closed again, also after an error.

## 4. Interface kit: `ctx.UI`

**Idea: stickers.** Every control is a thick sticker with a rim, a face and a shadow, that lands on the screen with a small
bounce, tilts when pressed and never sits perfectly still when it wants to be touched. Shape and place never change between
worlds, the craft does: `UI.Skin()` (a Live world id) decides paper, rim, face, font of headlines, corner, press sound and one
signature detail each: Toon half-tone dots and thick ink; Jelly gloss, clear edges and a wobble after every press; Clay uneven
corners and a dent; Plush a dashed seam and a button with two holes; Foil a light sweep and confetti; Painted a brush edge
and a drip; Film perforations and a flicker; Fluff soft fringe and no line; Moon thin glowing line on dark glass.

- `UI.Make(class, props)`: builds an instance; `Children = { ... }`, `On = { Activated = fn }`; a property that is given a Live
  value follows it. Everything made inside a scope ends with it. `UI.Mount(parent, build) -> destroy`.
- Building blocks: `Text` (styles `huge title head body small`, localised, optional rolling number), `Button`
  (`main soft plain`, sizes, icon, badge, busy, off with a reason that shows when tapped), `Round` (round icon button), `Card`,
  `Panel` (title, close, optional tabs, scrolls), `Bar`, `Ring` (round meter), `Count` (rolling digits with springs), `Badge`, `Toggle`,
  `Slider`, `Tabs`, `Grid` and `List` (keyed: `Items`, `Key`, `Build`; new items land, gone items leave), `Stars` (small currency
  tag), `Portrait` (a pet in a frame that breathes; pooled), `Bubble` (speech bubble tied to a thing in the world), `Dialog`
  (`UI.Ask{...} -> chosen`), `Toast`, `Icon`.
- `UI.Icon(name)`: a drawn icon set, one style, readable at 24 px, recoloured by skin: star egg paw feather scale bowl jump feed book
  tower moon flag heart gift bag gear friends trophy camera music note lock check cross plus arrow(4) ring rocket bolt cloud bubble
  flame snow drop leaf hammer lasso magnet twin copy clock calendar crown home sound mute hand question. No emoji.
- `UI.Hud`: one place for everything on screen while playing. `UI.Hud:Add{ id, slot, order, modes, build }` with slots `topLeft top
  topRight left right bottomLeft bottom bottomRight` and modes `ranch`, `flight`, `show` (a cutscene: only a skip button), `off`.
  `UI.Hud:Mode(mode)` slides the old ones out and the new ones in. The two big thumb buttons sit bottom right (bottom left when
  `Prefs.LeftHanded`): Jump 96 px, Feed 76 px. In flight only: height in the middle on top, the chain, up to three trick
  buttons (76 px, filling up like a glass), stars caught.
- `UI.Say(english, ...)`: the text in the player's language; every `Text` does it by itself. Texts come from each system's
  `Text.luau` (`return { es = { ["Feed"] = "Alimentar" }, pt = { ... } }`) and the kit's own. A spec helper lists English texts
  that were shown without a line in both languages.
- The router's presenter: a panel grows out of the control that opened it, the world behind dims and goes soft (a push of `Stage.Light` with depth of field), closing goes back
  the same way in half the time. `Kernel.Notify` becomes a toast.
- Input: touch, mouse, keyboard and gamepad. Selection shows a moving sticker frame, B closes, the first control is selected
  when a pad is used. Safe areas and notches. At 568 × 320 nothing is cut, everything touchable is at least 44 px. Buttons
  answer on press-down (sound, squash, buzz) and act on release.
- Reduced motion: no flights, no wobble, fades of 0.12 s.

Scenes to deliver: the gallery (every block in every state) in all nine skins; the ranch HUD and the flight HUD at 568 × 320 and
1136 × 640; one busy panel with tabs and a grid; a strip of a button press and of a panel opening.

## 5. Stage: `ctx.Stage`

- `Stage.Time()`: Live number, the speed of the world. `Stage.Freeze(seconds)` holds the picture (2 to 5 frames on impacts), `Stage.Slow(factor,
  seconds)`.
- `Stage.Camera:Take{ name, priority, blend, step = function(dt) return cframe, fov end } -> handle`, `handle:Release(blend?)`: the highest
  priority films, changes blend; with nobody holding it the normal Roblox camera follows the player. `Camera:Shake(strength 0..1)` (trauma: adds
  up, fades, noise not random jumps), `Camera:Kick{ fov, roll, push }` (springs back); both also work on the normal camera. `Camera:Play(track) ->
  handle` for prepared shots: keys with time, position and target (each a CFrame, a part or a function), fov, curve; `handle.Done`.
- `Stage.Show{ { 0, fn }, { 0.4, fn }, ... } -> handle`: a timed show; `handle:Skip()` runs what is left at once in order, so skipping never loses a
  step; hides the HUD if asked; runs on `Stage.Time`.
- `Stage.Fx`: `Burst(name, where, options)`, `Loop(name, parent, options) -> handle`, `Trail(part, options) -> handle`, `Wave(where, options)` (shock ring and dust),
  `Fly{ from, to, count, kind, each }` (things stream from the world into a HUD element or a pet along curves, speeding up, one by one),
  `Pop(text, where, options)` (comic word or number in the world: "PERFECT!", "+120 kg"), `Flash(colour, seconds)`, `Lines(strength)` (speed lines at the
  screen edge), `Edge(colour, strength)`, `Confetti(options)`. `where` is a Vector3, CFrame, part or attachment. Options: colour, glow, size, count.
  Presets at least: dust step land stars ring chain fever comet sparks bubbles crumbs feathers smoke splash paint snow embers petals hearts zzz
  shatter evolve hatch rare legendary rocket birth coin confetti. One table of data; a preset is a recipe of several emitters and shapes, never one
  default emitter. Counts follow `Quality`; far things are cheaper; pooled.
- `Stage.Light:Look(look, seconds)`: sky, sun, fog, haze, colours and post effects of a place, blended without a jump. Nine looks made from
  `Worlds.sky` and tuned by eye, each with its own trick (Toon crisp and saturated, Film without colour and with grain and vignette, Foil
  dark with bloom, Fluff soft with depth, Moon black with stars and hard shadows), nine more for the Deep Sky (`Light.deep(look, zone)`:
  turned colours, darker). `Light:Push(name, change, seconds) -> handle` for fever, storm, birth, morning wind. The time of day of the ranch
  drifts slowly; it is never black night at home.
- Sounds are data in `Stage/Sounds.luau`: per name one or more recipes (asset id or built-in file, part of the file, pitch, filter, volume,
  a second layer), chosen from the public ids and files in `design/engine-facts.md` section 5. Nobody has heard them yet: keep every choice in
  that one table, and write `tools/listen.md` with what to check by ear in Studio. A sound that fails to load is silent, never an error.
- `Stage.Sound`: `Play(name, { at, pitch, volume, delay })` with about 60 names used all over the game (tap press back open close error coin star ring miss
  chain fever trick(12) jump land bang whoosh fall wind bullseye crack hatch rare legendary eat gulp grow evolve step(light heavy giant) purr snore
  cheer bubble splash rip pop thud bell ...), small random pitch, never the same twice in a row, at most 12 voices; `Note(step)`: the next note of the
  running scale, always in tune with the music.
- `Stage.Band`: the music, played by the game itself from short sounds on the clock of 120 beats a minute: bass, drums, chords and a tune per
  world, all in one key so worlds change in the middle of a bar without a break. There is no synthesiser in a live game, but one cycle of a
  built-in file played in a loop is a clean pitched voice, and `AudioPlayer:Play(atTime)` is exact to the sample: read
  `C:/Users/sim/Documents/six_sides/labs/obstacles/sound_samples_from_code/` (OBSTACLE.md, recipes.luau, exp04, exp07; read only) and use what is proven there. `Band:World(id)`, `Band:Energy(0..1)` (layers come and go: ranch
  calm, climb rising, fever everything, dive a drop), `Band:Hit(instrument)`; `Stage.Beat()` -> beats since the start as a number (its fraction
  is the place inside the beat), `Stage.OnBeat(fn)`.
- `Stage.Buzz("light"|"medium"|"heavy")`: haptics on phone and pad.
- `Stage.Quality`: measures frame time over 5 seconds, moves `Prefs.Quality` down quickly and up slowly while `Prefs.Auto` is true.

Scenes to deliver: a sheet of every effect at three moments; the nine looks and three deep ones over the same small still life; a camera
track as a strip.

## 6. Critters: `ctx.Critters`

Every pet in the game is made here. The bodies we have now are **stand-ins**: 36 lines × 3 forms from the old game, already
uploaded. New hand-made cartoon pets are being built by another team and will replace them line by line, so the body is
one replaceable part and everything else (movement, growth, coats, outfit) must not know which one it is.

- Data: a script `tools/bodies.py` reads the old game (read only: `../monster-ranch-idle/src/client/Visuals/MeshMonsterAssets.luau` and
  `MeshMonsters/<form>.luau`) and writes `core/client/Critters/Bodies.luau`: for the 108 forms named in `content/Lines.luau` (form id = the name in lower
  case without spaces) mesh, light mesh, texture, bounds, scale and bones (name, parent, rest CFrame), nothing else, under 250 kB.
  For pictures the snapshot tool finds the same bodies as files in `C:/Users/sim/Documents/monster ranch/monster-ranch-idle/art/rigs/<form>/mesh.json`
  (base64 arrays: positions, normals, uvs, tris, skin, plus bones) and `art/export/<form>.png` (read only, never copy them into git).
- `Critters.New{ line, form, kg, coat, rank, outfit, detail } -> critter`. `Place(cframe)`, `WalkTo(position, { speed? }) -> handle`, `Follow(target, distance)`, `Stop()`,
  `Do(name, options) -> handle` with `Done`; `Grow(kg, seconds)`, `Evolve(form, options)`, `LookAt(target?)`, `Mood(name)`, `Squash(amount)`, `Anchor("head"|"back"|"mouth"|
  "neck"|"feet") -> Attachment`, `Attach(instance, anchor)`, `Bounds()`, `Destroy()`. Height in studs comes from `Laws.bodyStuds(kg)`.
- Movement is computed, not played: idle (breathing, weight shift, ears and tail on springs, a look around), walk and run per body type (fox trots, bunny hops,
  golem stomps, blob squashes along, slug ripples, moth and bug flutter, sprite floats), jump (crouch, leap with stretch), fall (paws spread, ears up),
  land (squash, dust, ears late), eat (head follows the stream, belly bumps with every gulp), sleep, cheer, wave, pet (leans into the hand), shy, fly (rides on the
  player's back in the wind), trick, sit, roll, dance (on `Stage.Beat`). Blend between them; never snap. Speed of steps falls with the square root of height,
  so a giant walks like a giant: slow, the ground hops, dust, camera shake by distance.
- Forms: baby big-headed (scale the head bone), teen, adult, and **mega**: the adult's body plus a crown of light, a glowing pattern, floating stones or
  sparks in the line's glow colour and slower, prouder movement. Growing inside a form is always visible: the body swells on every gulp and settles.
- Coats (`content/Coats.luau`): ten looks laid over any body: tint and material, a glow, one live effect each (sparks jump over thunder, snow falls off frost,
  rainbow drifts, golden mirrors, shadow smokes, candy sprinkles, comet has a tail, aurora ribbons, ember glows in the cracks, prism is glass). Star rank
  1 to 9: a constellation drawn over the body in light.
- Outfit: scarf (every crew pet wears a feather scarf that streams in the wind; colour = the line's glow), hats and back pieces from parts at anchors.
- Crowds: at most 20 full and 12 light bodies near the camera, own team first; others are light copies or nothing. Poses run at 60, 30, 15 or 8 a second by size on
  screen. A body that is still loading shows a soft egg-shaped blob in its colours that is already breathing, never nothing.
- `Critters.Portrait(line, form, options)`: a body for a ViewportFrame, still or slowly turning.

Scenes to deliver: all 36 lines, baby to mega, in rows; one line from 20 kg to 100 t beside a player and a house; strips of walk, jump, land and
eat for one line of each body type; ten coats on one pet; ranks 1, 3, 6, 9.

## 7. World kit: `packages/Shape`, `packages/Craft`, `ctx.World`

Nothing in the worlds is a default block and nothing is uploaded: **shapes are made by code**, dressed in one of the nine
crafts, baked once per server, and cloned like any other part. Where everything stands is settled in `content/Sky.luau`
(tower, ranches, the way of a flight): read its header.

### 7.1 Shape: geometry as data (pure, runs in Lune, server and client)

`Shape.ball lathe tube slab box sheet` make a mesh (positions, normals per corner, colours, uvs, triangles); methods change it and return it:
`Move Scale Bend Twist Taper Lumps(amount, size, seed) Dents(...) Paint(fn) Shade{ top, bottom, hollow } Add(other, cframe) Scatter(other, count, seed,
where) Hull(thickness, colour) Bounds Stats`. Light is painted in: vertex colours carry a lighter top, darker belly, dark hollows and contact shade, so
one draw call looks modelled. Every shape also remembers a **plain version** made of a few ordinary parts, put together by itself
while it is built: that is what players see when baking is not allowed or fails.

### 7.2 Craft: nine ways to dress a shape

`Craft.toon(shape, options) -> pieces`, and `jelly clay plush foil painted film fluff moon`; `Craft[worldId]` works. A piece is `{ shape, material,
transparency, reflectance, light }`; most things are one piece. The same tree must look like nine different toys:
- **toon**: rounded, bulging forms, two flat tones with a hard edge between light and shade (painted in), a thick uneven ink line (flipped hull,
  thicker below), a few ink strokes inside. **jelly**: everything rounded, see-through shell (0.35), brighter core, white gloss spots as geometry,
  bubbles inside. **clay**: low lumps, thumb dents with a rim, pressed-on details, two colours not fully kneaded, moves in 12 poses a second.
- **plush**: puffed pillows, a seam groove with big stitches in a second colour, patches, buttons; Fabric. **foil**: foil balloons: two puffed sheets,
  a crimped seam all around, wrinkles towards it, a knot; Foil or Metal, rows of bulbs that run. **painted**: brush strokes as raised ribbons with
  ragged ends and slightly different hues, drips below, splashes; a little wet.
- **film**: 1930s rubber hose cartoon: black forms, white rims, pie-cut eyes and gloves, everything has a face and bounces to the beat; greys only, one
  gold thing. **fluff**: tufts all over in one mesh, dark at the root, light at the tip, no line. **moon**: craters, dust, hard edges, thin glowing
  lines, crystals.

### 7.3 Kit: recipes, baked once

A system declares its things in `systems/<id>/src/shared/Kit.luau` (or a folder `Kit/` with one module per world): `return { ["toon/tree"] = function(make) ... return
pieces end }`; `make` holds Shape, Craft, the world's colours and an Rng with a fixed seed. `core/server/Kit.luau` bakes all recipes when the server starts (at most 4 ms
of work per frame, five at a time, Toon and the ranch first, then upward) into `ReplicatedStorage.Kit`; the client bakes a missing one itself, one at a time; if
that fails it uses the plain version. `World.Kit:Get(name) -> instance`, `World.Kit:Put(name, cframe, { scale, colour, parent, shadow }) -> instance` (one MeshPart, or a Model for several
pieces; pooled), `World.Kit:Ready(names, seconds)`. Limits, held by a spec over all recipes: 2,500 triangles each (landmarks 6,000), one world 60,000, plain version
at most 12 parts, no degenerate triangle, outward winding.

### 7.4 Life: everything moves a little

`World.Life:Add(instance, { bob, sway, spin, flap, breathe, swing, hop, blink ... , period in beats, phase })`: hundreds of small movements in one step function with
`BulkMoveTo`, on `Stage.Beat`, only near the camera, 12 poses a second in clay. Nothing in a world stands perfectly still, nothing moves in the same phase.

### 7.5 Stack: the tower of worlds

`World.Stack` keeps the current and the next place built, everything else as silhouettes, and builds in slices of at most 1.5 ms a frame. A world is a pack of its own,
`systems/world_<id>` (functions of the Stack and rules for packs: `design/CLIENTS.md` section 7), with one module `src/client/Place.luau`:

```lua
return {
	Id = "toon",
	Build = function(place) end,             -- once: tower piece, floor, islands, inhabitants (place:Breathe() between slices)
	Step = function(place, beat, dt) end,    -- optional
	Burst = function(place, cframe, up) end, -- the flyer breaks through this floor here: the world's own bang
	Moments = { { name = "windmill", build = function(place, way) end, step = function(...) end } }, -- things on the way itself
	Items = { star = "toon/star", ring = "toon/ring", glow = ..., hazard = ..., nest = ..., cell = ... },
}
```

`place`: `Folder`, `Floor` and `Top` (studs), `Colours`, `Rng`, `Quality`, `Zone` (0, or the zone of the Deep Sky, which reuses the art in turned colours), `Kit`, `Life`,
`Stage`, `Critters`, `place:Around(radius, count, fn)`. Per world at most 320 parts in full, 12 as silhouette.

What a world is made of: a piece of the **tower** (radius up to 60; it changes material at every floor), a **floor** that is the ceiling of the world below
(radius 70 to 330, wavy rim; what you see of it for longest is its underside), **islands** near (90 to 175) and far (310 to 430), **inhabitants**, one
**landmark** you would tell a friend about, and three **moments** you fly through or past. During the climb the camera looks up at 50 degrees, so undersides, sides and
hanging things matter most (roots, threads, drips, lamps); on the dive the tops do. The way itself (190 to 290 studs from the middle) stays free except for
moments, which leave 22 studs around the way open.

| | tower | floor from below | landmark | bursting through |
|---|---|---|---|---|
| toon | beanstalk with a face in every knot | the meadow with the ranches (you start on it) | a windmill whose sails you fly through | |
| jelly | wobbling bubble tower with fish inside | a clear lagoon, light nets, jellyfish hang down | a whale of jelly that swallows you and lets you out on top | a skin that stretches, then bursts in drops |
| clay | totem of pots with grimaces | cracked plate with thumbprints, roots | a volcano that throws pots | shards and dust, a dent in your shape |
| plush | cushion tower with an endless knitted scarf | quilt with loose threads | a sleeping teddy as big as a hill, breathing | a seam rips, stuffing flies |
| foil | fairground tower, running bulbs | canopy with lamps and mirrors | ferris wheel of balloon dogs | confetti and a pop |
| painted | giant trunk in brush strokes, rivers of paint | canvas from behind, paint seeps through | a brush that paints the island in front of you | torn canvas, splashes in your colour |
| film | projector tower with a beam | cinema screen; it counts 3 2 1 | a moon with a face that you hit in the eye | the film rips, white flash |
| fluff | woolly peak with breath clouds | thick pack of cloud | a yeti that wants to play catch | a poof, flakes everywhere |
| moon | crystal spire and an old rocket | starry shell, craters | the whole world below you, small, with your ranch blinking | glass that rings |
