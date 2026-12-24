# The Hero: the player's own character

The owner, 23 Dec 2026: "try createting a full character creator for the player character fully customizable with insane effects and look extremly high quality with animations and
effects players should be able to choose from 100s of customization options from hair to wings. this can be another feature players play for they can collect and earn skin and cosmetics
make the most insane as possible push the limits. make skin inspired by viral ideas like anime and popular media do the same for the games worlds this would be an easy way to adversize the
game with recognizable look players would click on".
And the same day about the pets: "some of the pets sessions seem to be getting lazy and modeling the pets to a way lower quality than they should". Quality comes before number, always.

This page is the design and the contract for every session that builds a part of it (lanes `hero`, later `hero-hair`, `hero-wear`, `hero-wings`, `hero-skins`, `hero-studio`).

## 1. In one breath

You are thrown into the sky by giant pets, and the camera looks at **you** the whole way. So you should be somebody: a small vinyl anime hero with your own hair, eyes, outfit, wings, tail,
aura, trail and entrance, put together from hundreds of parts, every one in your colours. Parcels hang in the sky with pieces you do not have yet. When your ten rings are full your
hero **awakens**: hair lifts and glows, wings unfold, the ground ring burns, and everybody on the server sees it. That second is the picture for the ad.

## 2. Rules that win over everything

1. **The bar is the approved thunder cat** (`build/shots/critters_puppet_wear`): crisp cartoon, clean ink line of even strength, flat colours with one hard painted shadow and one light,
   big eyes with several layers of light. No facets one can count, no muddy shade patches, no floating or poking parts, no gaps at joints. A part that is only "fine" is not in the game.
2. **Own designs only.** Inspired by means genre, trope and archetype, never a character, name, logo, costume or music of somebody. Section 11 lists what must not appear. The test: a fan
   says "like a ninja anime", never a name.
3. **Looks only.** No cosmetic changes weight, height, stars or luck. Nothing is bought by chance, nothing is lost, no duplicates, no pressure, no trading.
4. **Everything can be tried on** before one owns it, and every piece says how one gets it.
5. No uploads, downloads, paid generators. All of it is made in code, baked at run time.
6. English, Spanish and Portuguese for every text.

## 3. What the engine showed (measured in Studio, 23 Dec 2026)

- **A baked mesh keeps its bones.** `CreateDataModelContentAsync(Content.fromObject(mesh))`, then `CreateMeshPartAsync(content)`: `HasSkinnedMesh` is true, it bends with `Bone.Transform`, also after
  the EditableMesh is destroyed, and a `Clone()` bends on its own. 30, 60, 100 and 200 bones in one mesh bake. **At most 4 bones a vertex** (5 is an error).
  `mesh:AddBone({ Name, CFrame = place in mesh space, Virtual = false })`, `mesh:SetVertexBones(v, ids)`, `mesh:SetVertexBoneWeights(v, shares)`; then `Bone` instances nested under the MeshPart, CFrames relative to their parent.
- **A baked picture on `MeshPart.TextureContent` ignores its own transparency and the part's Color**, also in Neon. **Vertex paint multiplies the picture.** So a face picture is opaque and contains the skin colour.
- **A picture on Neon does not glow.** The engine lights it like SmoothPlastic, whatever the material says: painted at 0.56 she was grey, dark and blue in the real game. A **surface with a glow map** does: `CreateSurfaceAppearanceAsync({ ColorMap, EmissiveMask = white })` with
  `EmissiveStrength = 3` over paint at 0.56 looks as painted in shade and sun, at quality 1 and 21 (strength 4 needs 0.5, 8 needs 0.35). Under it vertex paint counts for nothing. In a live game its maps must be live `EditableImage`s, which have to stay as long as any clone shows them. See section 4, "As painted".
- Neon shines about twice as bright as its colour: hand-made glowing parts take `Craft.Glow.colour(colour)`; what must be read (star, letter, eye) has a solid body and only a thin rim of Neon.
- Limits: 20,000 triangles a mesh, about 8 editable meshes at a time on a client (the server has no limit), a bake costs about a frame. Server-baked meshes replicate, client-baked ones stay on that client.
- Not measured yet, first job of the foundation (the lead has the Studio, ask for it): do bones survive a **server** bake that replicates to clients; the time of `SetVertexBones` for 9,000 vertices.

## 4. How a hero is built

**One look** (a small table, saved as a short code) -> for every worn piece its **recipe** (code, about 2 KB, never packed meshes) -> shapes with a **binding** -> one fused, skinned, baked mesh for each finish.

- Shapes come from `packages/Shape` (read `Build`, `Surface`, `Form`, `Finish`). `shape:Finish()` gives vertices, normals, colours, uvs, face lists: bone weights are worked out from the finished vertex positions,
  then everything of the same finish is fused into one mesh and filled in chunks (`packages/Craft/Bake.luau`, `_fill`).
- Bindings: `bone` (stiff on one bone), `limb` (automatic weights along the body's limbs, soft over about 0.12 studs around a joint), `chain` (along a row of own bones: hair lock, cape, tail, wing, ribbon).
- At most 14 MeshParts a hero, one for each finish and home joint: clothes, head with its face picture, hair, wings, metal, what glows, all ink together. Not one part per piece.
- Budget (specs `hero/pieces_1` to `_8`, an eighth of all pieces each): your own hero **34,000 triangles and 120 bones**, everybody else **8,000**. Up from 16,000 and 5,000, on purpose: there is only one own hero, in front of the camera the whole flight, and roundness of an
  outline is made of triangles; and others have their ink line now (see 5b). Two heroes of the same look share their meshes and pictures.
- The ink line is an inverted hull of **even** thickness (0.014 on a star to 0.026 on clothes), skinned with the same weights as what it surrounds, none inside the face. All ink is one mesh.
- Shading is painted in hard steps from a light nearly straight above, as she stands; two tones and one light. The light of the world does not touch what is painted (5b, "As painted"), so a colour on the sheet is the colour in the game. Clothes, hair and wings are **painted pictures** (5b); the rest carries its colours on the corners.
- Colours are channels: main, second, accent, glow, each 0xRRGGBB, plus skin, hair base, hair tip. They are put in when the mesh is filled; a new colour is a new bake of 0.2 to 0.3 s behind a small pop of sparkles.
- **Fabrics** (`packages/Wear/Stuff`, 24 Dec): what a piece is made of, by the player's choice. Seventeen: stripes, dots, checks, stars, hearts, paws, rainbow, patchwork, comic ink, candy, silver, beetle, gold, ice, lava, holo, galaxy. A fabric is paint and nothing
  else: a pattern under the drawn shade, a shine over it, so it costs no part, no light and no second picture. Seams and lines of ink stay, and every fabric has two answers, one for the main colour and one for the others: a jacket stays that jacket. `look.fabric` is for all her clothes,
  `look.paints[slot].fabric` for one piece (wings too). Laid on `matt` and `satin` only: a buckle of gold stays one, light stays light. No rose gold and no skin colours: from ten studs away she must never look undressed (`Seat` draws the seat of every trouser of another fabric).
- Finishes a piece chooses itself: `Finishes.luau`.
- Others' heroes: the server bakes saved looks and they replicate (needs the measurement above); the owner's client bakes previews in the studio only. Recipes live in a folder the kit does not collect (`Wear`, not `Kit`).

## 5. The figure

A chibi vinyl anime hero, about 5.2 studs high, three heads tall, big hands and shoes. Numbers to begin with; change them once, early, when the picture says so, then they are frozen because hundreds of pieces are cut to them.

| Part | Studs |
|---|---|
| Head | 1.9 wide, 1.95 high, 1.95 deep, middle at y 4.13; sides nearly flat, a flat chin with soft corners, small nose, ears that stand out and that hair can cover |
| Torso | shoulders 1.25, waist 1.0, hips 1.15; y 1.75 to 3.05 |
| Arm | 1.45: upper 0.62, lower 0.6, hand 0.42 with thumb and three fingers; radius 0.2 to 0.24 |
| Leg | 1.65: upper 0.75, lower 0.7, foot 0.35 high and 0.8 long |

Pieces are made in the space of the limb (sleeve straight down from the shoulder, one side, mirrored). In the bind pose the arms stand 35 degrees out. Three builds (small, normal, tall and slim) and sliders for head size, eye size and wing size, inside limits that keep every piece fitting.
Joints have the names of `systems/flight/src/client/World/Doll.luau` (root waist neck left/right shoulder elbow wrist hip knee ankle), and the hero answers `Doll`'s calls (`Solve(root, angles)`, `.Joints .Parts .CFrames .Index .Foot .Height`), so the
flight, the seesaw, the opening, the ranch and `together` can put the hero where the doll stands today.

**Face.** One opaque picture, 512 for your own hero, 256 for others, painted in code: skin, blush, eyes with a gradient iris, dark upper edge, two lights and a glint, lashes, brows, nose, mouth, marks, make-up. At least ten looks as separate pictures that are swapped in one frame:
neutral, blink, happy, joy (closed arcs), determined, surprised, wink, sad, sleepy, dizzy, and **power** (iris bright, light running along the lids). The head's UVs are a front projection. Never may skin, hair or a hat cut through an eye.

**Hair.** A cap that fits the skull plus tapered flat locks (`tube` with `flat`), each with a base shadow, a light ring and a tip colour, 3 to 5 bones a lock group with springs. No bald spot from any side, also seen from above and below (the camera of the flight looks from below).

## 5b. The figure as it stands (frozen 23 Dec 2026)

Whoever builds a piece reads the header of `packages/Wear/init.luau` first; this is what it does not say.

- **Frozen**: `Figure` (measures, joints), the nets of head, ears and cap, `Head`, `Face`, `Hand`, `Hair`, `Lock`, `Kit`, the names of `Poses`. They may be added to, never changed.
- **The head** (the owner's word, 23 Dec 2026, after a try that was too round and one that was too square): the line of the drawings in `art/hero/sets`. The jaw is flat below with soft corners, the sides run nearly straight from the temple to the cheek (0.93 from the middle), the crown stays round, the ears stand out 0.25 and show their inside to the front. It is measured, not guessed: from the eyes to the chin the drawings are 1.13 wide at the eyes, 1.06 half way, 0.78 at four fifths (half widths in parts of eye to chin). A thing with a fixed place beside the head (headphones, horns, masks) is cut to 0.93; whatever grows from `Head.near`, `field` or `front` follows by itself.
- **Never undressed** (`Suit`): this is a game for children. Under everything every hero wears a grey blue T-shirt (0x4E7CA6) and navy shorts, painted on the skin and as cloth over it, near and far, in the studio, while clothes are being made and when a piece fails (`hero.failed`). No option leaves them out or colours them; `hero/suit.spec` measures them against every skin. Where a piece says `w:Cover`, their cloth goes away; a piece may count on them (a skirt over the shorts, an open jacket over the shirt).
- **Body**: what no piece covers is skin. Its ink follows her own skin corner by corner (a function as `line`): a larger form closed the gap between her legs with a black web. A piece with a narrow gap does the same.
  Skin and whatever lies close around both legs (tights) is bound with `bind = "skin"`: it parts below the crotch. `"body"` lets both legs pull at the middle, which is right for a skirt and stretched bare thighs into each other.
  `face.tooth = false` takes the small tooth out of the smile, `look.ears = false` the ears.
- **Hand**: a plump palm, three round fingers and a thumb, two bones each. `mover.hands[side]` = Vector3(front fingers, last finger, thumb), 0 open, 1 closed, so two fingers up is `(0, 1, 1)`. What she holds stands along the Y of `Hand.GRIP` (space of the arm).
  **At rest** (2) it is what all 22 sheets draw: a small closed mitten, two thirds as long, with one ink stroke for the thumb. Standing, running, carrying and sitting use it (`hand = 2`, also the default of a pose); fingers show only in poses that need them (wave, fly, catch, cheer). It is a form of its own; the one not shown waits inside the head. A hand that holds a hand thing stays closed around it with fingers. See it: `view "..." rest`.
- **Roundness** comes from the net, not from Thin: `Wear.NET = 0.84` of the cell a piece asks for, `Wear.THIN = 0.008` takes back only what is flat. A piece may set `net` (cells) and `rim` (cells of its ink, which is the outline against the sky) in `w.Skin.over`, and
  `rings`, `soft` (steps of the round end) on a blade (`Lock`). Measured on the storm fighter: net 1 = 26,000 triangles with corners one can count, 0.84 = 32,500, 0.72 = 38,600, 0.6 = 48,500; past 0.84 nobody sees the difference at 1136x640.
- **Painted clothes** (`Sheet`): stripes, folds, seams, shade are rules asked for every pixel of a picture, so they are crisp whatever the triangles. One picture each for clothes, hair, wings. `Cut.split`, `Cut.line` and the tones of a piece do it by themselves when its slot is painted.
  - What lies over something else when it is laid flat (a sleeve and the flank below it) gets a place of its own in the picture; before, one painted over the other and left pale flecks.
  - Size: **1024 for your own hero** (129 to 152 texels a stud: a seam of 0.012 studs is still two texels wide), **256 for everybody else** (24 to 30 a stud: stripes and stars stay readable at the distance others are seen from). `Hero.New({ sheet = })` overrides it; specs use 256.
  - Cost: 4 MB a picture at 1024, so 13 MB for your own hero with her face (4 MB with 512 on a screen lower than 600 points, a phone), 0.25 MB at 256, 1 MB for each other. Painting in Lune: 0.4 to 0.9 s a picture at 1024, in slices between frames (`rest`), 0.02 to 0.09 s at 256. Not measured on a phone. Cutting and sewing before that (`Wear.dress`): 0.6 to 0.7 s near, 0.3 s far, in slices too when it gets a `rest` (`Make` always gives one); the longest stretch without a pause is about 10 ms on a busy PC. At 3 ms a frame (`Make.warm`) a new outfit is ready after some 4 s, so warm it early.
- **Others** (`Worker:Far`): wide net, 5,300 to 6,800 triangles with a bold ink line around whatever is longer than 0.62 studs; none in the fringe and none between locks close to the head (it made blots). `far = true` on a small thing keeps it (the star on the chest), `far = false` leaves out its line (thin cloth).
- **Three steps of detail** (`Hero.New({ detail })`, `hero:As(detail)`): `own`; `far` = the version for others with two sheets of 256 and a face of 256, 0.75 MB; `crowd` = the same meshes without sheets: each corner of a triangle takes the colour its place has in the sheet, and Neon shows it as it is. Only her face is a picture, of 128: 0.06 MB. `systems/hero` (`Crowd`) gives `far` to the five who are largest on the screen (from 20 points a stud on, back below 14), everybody else is the crowd. A hero keeps her crowd meshes, so going back takes no time.
- **What a mesh was made of is let go** when it is baked (`Make`, `NUMBERS`): 8.2 MB of Lua tables for the own hero and 1.75 MB for every other one, measured on 24 December 2026; before that they stayed as long as she was worn.
- **Hair is two halves.** `hair/<id>` has `line` (hair line over the face), `cap`, `front`, `back`; no `make`. A look says `"hair/spark:front", "hair/starfall:back"`; one name alone brings both. The spec puts every front with up to three backs and shoots rays at the head from 24 sides: no skin where hair belongs. A back whose locks lie over the ears says `cap = { ears = false }`: then they are not made, and cannot look out when the hair swings.
- **Awake**: `look.awake = true` tells the pieces; hair and feathers get the finish `shine` (own light, the shade still drawn). Pale colours with lilac shade stand out against day and night, saturated gold turns to mud. White-gold spikes belong to somebody else (section 11): the storm fighter wakes in ice white that runs out into blue.
- **An awakening** keeps its night until she stands calm. One white frame, then she is the brightest thing: beams and rings behind her stay darker than she is. Camera `peak` leaves room for the name below her feet (`s:Title`).
- Draw it in four seconds: `lune run systems/hero/tools/view "storm+wings/x+hair/a:front+hair/b:back" [turn wide head face hands poses moves close awake] [name]`; a name with `far` in it shows the version for others. It finds the pieces of every `systems/hero*`.
- **As painted, in every light.** Lit, a raised arm went grey, because its light turned with it, and the blue of the sky lay over everything seen at a flat angle. So the light and the shade of a piece are only what the piece paints (`tones`, `shade`), and no lamp is needed.
  Everything painted is 0.56 of its colour under a surface that glows at strength 3 (`core/client/Hero/Live`); ink and small lights are plain Neon.
  - **Every colour is in a picture.** What is no island of a sheet (the inside of a lock, an ear, a buckle) gets a field of 6 x 6 texels for each of its colours (`Sheet:Flat`, at most 160 a sheet, the piece specs count them; hair has up to 132), and all its corners point into the middle of it: a triangle has one colour there, that of its first corner. A painted thing without
    a sheet of its own goes to the fields of `cloth`. The skin beside the face and the shade under the jaw are laid into the face's picture (`Front`).
  - **Her face is one live picture for as long as she lives** (another only when memory gives another size), 512 near and 256 far; a look of hers is written into it, only the rows that change. Clothes, hair and wings belong to the template, and heroes of one look share them.
  - **Pictures last as long as somebody wears them.** Take the new template, change the parts, destroy the old ones, then `Make.leave`: in that order nobody sees glass. Ten changes of clothes leave nothing behind (`client_hero.spec`).
  - **Night**: `Live.strength()` is the one place for how bright she is: 3 by day, 2 in the night of the Deep Sky, from `OutdoorAmbient` and `Brightness`. Every world by day gives 2.6 or more (spec).
  - **Without memory** for live pictures (`CreateEditableImage` gives nil, or the budget in `Live` is used up) a sheet is made at half the size, down to 128, her face with it; then baked and lit, painted nearly in full (`Fill.lit`). Pictures in a `ViewportFrame` (the studio) are made that way always: `Make.get` without `live`.
  - Look at it without Studio: `python tools/shot.py hero_glow` (near, far, without memory; day, night, behind the ear).
- **In other hands.** `Hero.Flyer({ look, own, ... })` has every function of the flight's own flyer, with her poses, face, hair and wings; `Hero.Walker({ character, look, own })` puts her in place of a character of Roblox, which goes on walking unseen.
  `systems/hero/src/client` does that for everybody on the ranch once `HeroStudio` is there. The lines for the flight stand in `design/lanes/requests/hero.md`.
- **Seen from behind and below.** That is the picture of the whole flight. `Flyer` holds her chest 18 degrees up (`RISE`), so jacket, trousers and wings show under the hair; toes are stretched, and a shoe needs a **sole with a picture** (the
  Strider has the paw of a kitten; a star in a ring looks like the mark of a known shoe). Around her is only a breath of white light; the ink line is her outline.
  **Trousers read as clothes from behind, in every colour.** Players choose the colours, and plain cream or peach on the seat looks like bare skin from there. Either the seat has a colour far from every skin (25 in CIE Lab, `Wear.Seat.near`), or it shows a belt line, a seam and two back pockets in ink, low enough to show under a jacket. `w:Put(shape, { name = "trousers" })` in a piece of the slot `bottom` does that by itself (`packages/Wear/Seat.luau`); a piece that draws its own says `seat = "own"`. The pieces specs paint every bottom in cream, peach, caramel and blush and look at it from behind and from below.
- **Poses** (`Poses.ROWS`, a row is all it takes; how they move: 5d): stand run hop ready brace, fly dive tuck fall open land, carry cheer float power gather wave star sit, clasp flare reach hug fist arrow stuck knock hide.
  `lune run systems/hero/tools/clear` measures every pose for hands that go into her own legs, trunk or head.
- **For scenes**: `hero.Shift` (a CFrame over her place), `hero:Show(0..1)`, `hero.More` (degrees over the pose), `hero.Laid` (who places her in the air lays her down).
- **Memory**: `Hero.Make` keeps the looks that are worn, and of those nobody wears the last one near and three far, for 20 seconds: they hold live pictures. Of the baked ones for the studio's pictures it keeps 3 and 6. A page that holds templates itself has to limit itself.

## 5c. How wings, tails and packs move (contract between `hero` and `hero-wings`, 23 Dec 2026)

Four kinds of chain are moved by the kit (`Sway`): `hair`, `cloth` and `tail` hang, come late and stream; `wing` beats as one stiff row. Everything that has a way of its own (a pinwheel turns, a cat breathes, a hand waves, an umbrella
opens) is a chain with **`kind = "own"`**: the piece itself says how each bone stands, `packages/Wear/Move.luau` tells it what happens to the hero. Nobody touches `Sway` for a new pair.

- `w:Chain({ kind = "own", above, points, from = { 0, 1, 0, 3 }, move = function(i, s) -> CFrame })`: bone i turned and shifted around its own point, in the axes of the body (+X her right, +Y up, +Z behind her); `from` = the bone it hangs on, 0 = the joint. No scale: a bone cannot shrink. What must vanish moves inside something.
- `s` is what the piece may know: `time`, `phase` (one stroke = one round), `open` 0..1, `flat` (1 = lies in the air), the raw pose numbers, `air`, `speed`, `turn`, `jolt`, `high` (where the sky is), `lift` (awakening), `own` (its memory), `side`. Never a random number: two screens show the same hero.
- **Every pair has five states and its own answer for each**: *rests* (folded, still alive: it breathes, burns, naps), *opens* (its own way: unfolds, fans out, pops up, slides out; at most 0.6 s), *glides* (`flat` 1, little beat), *beats* (`Move.beat(s.phase)`), *dives* (`sweep` over 30: close to her, never over the way). The way between
  them is a `Move.spring`, so nothing jumps when the pose changes. What is loose answers `s.jolt` and `s.turn`.
- **As modelled = as drawn = at rest.** The sheet is the standing hero; the flight shape is a second set of places and turns in the piece.
- **Built for the camera behind and below her.** She flies head first with her back up, so on the picture "up" is +Z (away from her back) with a little +Y; what streams along -Y points into the camera and looks like a ball. Wings spread along X and stand up along Z. On a phone she is 70 px high: a pair is read by its outline.
- Looks only. The stroke says nothing about height or speed; the pose does not change with the piece.
- To look at it: `lune run systems/hero_wings/tools/back <set or look> sheet|flight|phone|beat|rest|poses|back|far` (four to ten seconds, no browser).

## 5d. How she moves (24 Dec 2026)

A row of `Poses` is still all it takes; weight, delay and swing come by themselves and nobody draws them. What the rows get:

- **Nothing begins or ends at once.** Every joint is on a spring; a row says how quick and how much it swings over. `before` = a small move the other way first (she squats before she leaps, leans back before she runs). Hands
  come after arms, the head after the back. `mover:Press(much)` lets her weight come down: 0.3 a step, 1 a fall.
- **Her steps are as long as her way** (`mover.Speed`), she leans into a start, a stop and a turn (`Lean`), brakes with a skid, and lands by how far she fell.
- **Scenes** (`Wear.Acts`, `Poses.ACTS`): rows one after the other with faces and sounds (`mover.Said`). 37 of them: idle life (yawn, stretch, balance, a pebble, a look at the shoes), trying on (trytop, trylegs, tryfeet, tryhead,
  tryback, tryhair), feelings (giggle, startled, shrug, dizzy, applaud, victory). **Dances** (14) go in the beat of the music by a clock all players share: who joins is in the same beat. All of them our own; no dance somebody knows from elsewhere (section 11).
- **Held poses** (`Wear.Stances`, 18): what a picture wants (heart, heroland, archer, headstand, throne, leap, nap ...); two of them only when she has what they need (`WITH`: `showoff` for what she holds, `buddy` for her companion). **Ways** (`Wear.Styles`, 28): how she stands, walks and runs, flies.
- **Mind** (`core/client/Hero/Mind`): what she does when nobody steers. She looks at her nearest pet, at people, at her companion, at the camera, gets bored after a while and then plays with what she holds or with her companion, hears what happens (`mind:React(word)`).
- **Feels** (`systems/hero/src/client/Feels`): the list from things that happen in the game to what she does: an egg hatches, a heart comes, a record falls, a friend arrives.
- **Worn** (`core/client/Hero/Worn`): the effects of a look live in the game: aura while she stands, steps and trail while she goes, more of them in Fever, the entrance when she comes home, the awakening on the ranch. Who lies on the ground (`nap`) has no fire standing over her: her aura has only embers until she gets up (`Hero:_lies`).
- Everybody can see it: a tap on oneself on the ranch opens a strip with dances, poses and the awakening (`systems/hero_studio/src/client/Moves`); a tap on somebody else says hello or joins their dance.
- **On a postcard** she takes the pose together with her pets (`hero` in a row of `systems/postcards/src/shared/Config.POSES`) and looks into the camera.
- **My own avatar of Roblox is never seen**: from the first frame on it is hidden, also while she is still being made; after 12 seconds without a hero it is seen after all (`Walker`, `Hero.WAIT`). Of others it is seen until their hero is there.
- Look at a movement in two seconds: `lune run systems/hero/tools/puppet starshuffle heroland -- 12 160`, then `python systems/hero/tools/puppet.py`. Proof: `hero/acts`, `Wear`, `lune run systems/hero/tools/clear`.

## 5e. Things in her hand (24 Dec 2026)

The slot `hand` (right hand, one at a time). While she stands, walks and runs she holds it up before her; in a dance, a pose or the air it goes where her hand goes (`Poses: mover.Hold`, set by itself when the look has something in this slot). The hand that holds is a fist and never the mitten.

- A thing is one file in `systems/hero/src/shared/Wear/hand/`, built with `systems/hero/src/shared/Held` (read its header): upright around the middle of the fist, +Y up, -Z away from her, +X to her right. `held:Put` paints its light as she holds it, `held:Rod` makes sticks, `Held.face` a small face, `held:Level` keeps a bone upright whatever the arm does.
- **Every thing lives.** A thing that only lies in the hand is not finished: the balloon has opinions, the wind wheel turns with her speed, the umbrella turns inside out in a fall, the yo-yo goes down and up, the comet runs round her hand on its leash.
- At most 3400 triangles with ink near, 1000 far (`lune run systems/hero/tools/weigh hand`). `tests/held.spec` plays each one while she stands, walks, runs and flies and says how deep it goes into her head; `lean` in `Held.new` gives it room.
- Colours only from `w.colours`, so a pot of paint changes them as well. The pattern rule of `Cut.split` is asked at the place where the shape is when it is put: move the shape first, or pass `at` to `held:Put`.
- Look at every one from the front before it is kept. The first foam paw had one toe up and was a rude sign.

There are 30: a stick, a wand for bubbles, balloon, lantern, lollipop, wind wheel, umbrella, ice cream, fish, squeaking hammer, star wand, a storm in a jar, comet on a leash, yo-yo, foam paw, banner, Gulp's toothbrush, carrot sword, a pocket universe, a key with wings, a sparkler, a microphone that sings, a folding fan, a giant paintbrush, a camera with one eye, a wooden sword, a rubber duck, a magnet, somebody in a box, a banana telephone.

**She uses it.** `hero:Pose("use")` with `hero:Feel("use")`: a finger on the thing in the studio, its button in the strip on the ranch (`Hero:Move("hand/hammer")`, everybody sees it). In a move `Held.swell(s, seconds)` and `Held.round(s, seconds, turns)` say how much it answers.

## 5f. Companions (24 Dec 2026)

The slot `friend`: somebody small who floats over her left shoulder. One file in `systems/hero/src/shared/Wear/friend/`, built with `Held.friend` (same helper, same rules as 5e; modelled around its middle, face to -Z, 0.6 to 0.9 studs high).

- What all of them do comes from `Held.friend`: they lag behind when she runs and swing past their place when she stops, look at her now and then, turn once around for joy (star, ring, gift, love, cheer) and hide behind her head, shaking, when something bumps or frightens her. The piece itself only says what is its own: wings, tail, tongue, pages, propeller.
- Every one is a joke with a face. A sweet thing without an idea is not a companion.
- At most 2800 triangles with ink near. `tests/friend.spec` plays each one while she stands, runs, flies, falls, cheers and bumps, and says how deep it goes into her head.
- It is no pet and never looks like one of ours: pets have weight and belong to the ranch.

There are 16: toast, a second moon with a night cap, Gulp's little cousin, a paper bird, the ghost of a marshmallow, a cloud cat, a jellyfish lamp, a book that knows everything, a spark, a lost satellite, a pocket dragon, a whale in a teacup, a cactus with a balloon, a mirror ball, a snail with a propeller, a baby black hole.

## 6. What one can choose

Slots, with the number to reach for launch of the feature, all combinable, no "one thing per slot" where it makes sense (two pins, three marks):

| Group | Slots and numbers |
|---|---|
| Hair | fronts 40, backs 40, extras 24 (buns, tails, braids, ahoge, horns of hair, flames) |
| Face | eyes 28, pupils 20 (star, heart, cross, ring, flame, clock ...), brows 14, mouths 20, marks 30, make-up 12 |
| Head | ears 16, horns 20, halos and crowns 24, hats 45, glasses and masks 36 |
| Body | tops 48, bottoms 36, shoes 30, gloves 20, capes and scarves 40, packs 20 |
| Behind | **wings 60, tails 30** |
| Effects | **auras 40, trails 30, footsteps 20, entrances 16, awakenings 16** |
| Hands | hand things 30, all built, 5e; companions 16, all built, 5f |
| Motion | poses and emotes 50, styles of standing, walking and flying 12 each |

First wave: 300 to 400 pieces that all pass the bar. A hundred good ones beat four hundred thin ones.
The most wanted types, from research (`design/research/cosmetics-2026-12.md`). Wings: feathered, bat, butterfly, dragon, crystal shards, pure light, clockwork, dragonfly, flame and ice, cloth cape-wing. Auras: rising flame, lightning, galaxy, petals, shadow with eyes, gold with a
ground ring, water, glitch, runes, rainbow ribbons. Hair: long twin tails, spiky hero, high ponytail, bob with braid, wolf cut, long with colour gradient, double buns, straight cut with fringe, floating energy hair, big fluffy with ears.

## 7. Awakening: the second everybody waits for

At Fever (ten rings in a row) and on a button on the ranch. Your own takes 6 to 8 s on the ranch and 1.6 s in flight (it must not cost the flight); others see a short, cheap one.
0.0 sound drops, the edges of the picture darken. 0.5 the hero freezes, camera to the eyes, the eyes change. 1.0 a ring on the ground lights up, a low hum. 2.0 lights gather from outside. 3.0 hair lifts strand by strand and takes the glow colour, sparks rise. 4.0 one breath of slow motion.
4.5 white frame, ring wave, camera shake. 5.0 wings, halo, cape or a new outfit unfold; the name of the awakening is written across the picture. 6.0 the camera flies back, the pose. 7.0 a quiet aura stays (small, cheap).
Sixteen of them, each with its own idea (petals that turn into a dragon, a clock that stops, a comic page that tears open, ink that swallows the sky, a choir of kittens). One of ten is funny instead of grand.

Budgets: your hero at most 150 living particles, others 40; one light without shadow; two trails, one beam in rest; quality level and distance scale it down. Effects never cover the way of the flight.

## 8. The studio (creator screen)

A room on the ranch and a screen from the HUD: the hero stands large on a turning stand, in the light of the world of the day; camera flies to the part one is choosing; every tap changes the hero at once with a small pop and a reaction of the hero (looks at the new shoes, flutters the wings, laughs at the silly hat).
Pages: Face, Hair, Outfit, Wings and tail, Effects, Motion, Sets. In each: pictures of the pieces on **your** hero's head or body, filters (mine, new, near), colour field with four channels and ready palettes, finish, pattern, sliders. **Try on everything**, a card says how to get it and one tap pins it as a wish (its progress then shows on the HUD).
Dice with locks for the parts one wants to keep; eight outfits; undo; a short code to share a look; a photo page with poses, backgrounds of the nine worlds, frames, pets in the picture. One thumb, 568x320 first.

**As it stands (24 Dec 2026).** What one taps flies to her and the old piece into Gulp's mouth; she looks at it where it sits. A piece of four or five stars has a moment of its own the first time, also when it comes out of a parcel: dark, a cone of light, its name, its stars.
A finger that taps her tickles her, round and round makes her dizzy. One pot can be for all she wears or for this piece only (`look.paint[slot]`, in the code too). Photos on the motion page move.
And whatever it is, it can be of another fabric: a line of them hangs beside the scarves on her own clothes, and in the paint they lie as small cushions, for all or for this piece only.
**The show** (`client/Film`): sixteen seconds cut to the music, made for whoever records the screen: out of Gulp's mouth, the shoes, the face, the back, her dance, a leap, her name. **The photo studio** (`client/Shoot`): her poses and dances, sixteen faces, the skies
of the worlds she has reached, four frames (instant picture, magazine with its name behind her head and what is rarest on her, a card to collect), the wardrobe out of the picture if one likes; taken by the shutter of the postcards, kept only when Roblox has asked. Pictures with the pets are the postcards (`systems/postcards`).
First visit: a face, a hair, a colour, done in 40 seconds, then straight back to the seesaw. "My avatar" stays a choice: the Roblox avatar then wears wings, tail, auras, capes, halos, hats, trails, hand things, companions and awakenings.

## 9. Earning

- **Parcels** hang in the flight (one on every throw from floor 2 on, two in a dream world, one high and hard to reach). Inside is always the **next piece you do not have** from the set of that world, never chance, never a duplicate; at home the hero unpacks it on the ranch.
- **Sets** (a theme over 6 to 8 slots). Three pieces give a small effect, the whole set its signature: entrance, aura and a line in the book. The bonus is only a look.
- Hearts of the ranch, milestones of weight and height, daily wishes, the season: each has its own row of pieces. The best wings are earned, not sold. What returns from an old season returns unchanged.
- The shop (later, owner decides): fixed prices, looks only, everything tried on before, nothing that looks better than what can be earned.
- The book shows every piece as a shadow with its way; the number counts up; every tenth piece pays a pose.

## 10. Who builds what (contract)

- `core/client/Hero/` (lane hero): `Hero.New({ look, parent?, detail?, own? }) -> hero`; `hero:Place(cframe) :Pose(name, share?) :Step(dt) :Solve(root, angles) :Face(name, seconds?) :LookAt(target?) :Look(newLook) :Awaken(id?) :Destroy()`, `hero.Joints .Height .Foot`, `Hero.Portrait(look, crop) -> ViewportFrame, hero`.
- `packages/Wear/` (lane hero): skeleton, bindings, weights, fuse, finishes, patterns, fill. No Roblox objects in the rules, so tests and the picture tool run it headless. Used by server and client.
- `systems/hero/` : server (look code, ownership, checks, save, what others see), client (studio, book, parcel at home, mirror), shared (rows, rules, text).
- **A piece is a file, no shared code changes.** `systems/hero*/src/shared/Wear/<slot>/<id>.luau` returns `{ id, slot, name, set?, tier, channels, make = function(w, look) ... end }` (hair: `line, cap, front, back`, see 5b) where `w` gives the shapes, the figure's measures and the binding calls; effects return `{ start, step, stop }` with their budgets. A spec walks all files:
  loads, fits in all three builds, closed, triangles, four bones a vertex, no part through the face, not twice the same id, name in three languages.
- The flight, seesaw, opening, ranch, decor, eggs and together read the player's character in about 45 places (`Character`, `HumanoidRootPart`). The invisible Roblox character stays the body for walking and the camera; the hero follows it, so those places keep working. In the launch and the flight `Doll.new` gives way to the hero.

## 11. Do not copy

Not these, and nothing one could take for them: orange fighting suit with blue shirt or a character on the back; metal forehead plate with a leaf, orange jumpsuit; straw hat with a red band; green and black checked coat, bamboo in the mouth; sailor suit with two buns and long tails; robot in white, blue, red with a V on its forehead, plug suits;
round glasses with a scar and a school scarf; swords of light, brown robes; blue hood with a skeleton and one glowing eye; figures like brick toys; the textures and monsters of block games; question blocks, green pipes; toilets with heads; named "brainrot" animals; pink-haired mind reader; blue hedgehog hair; web pattern suits, bat ears with a yellow belt.
**The first twelve sets** (`design/research/viral-looks-2026-12.md`): star choir (idols who fight with song), storm fighter (own element, long scarf), cute-spooky mascot with one wrong detail, winged temple hero (white, gold, laurel), astronaut, glamour queen, moon witch with a floating book, masked comet hero with an own emblem,
explorer in yellow with a torch and a swim ring, wind-up toy, dragon lord, egg-shell child; and as the joke of the wave a toaster onesie with wings of toast.
Archetypes that are free for everybody: golden surge fighter, shadow king, wind ninja, sky pirate captain, lantern swordsman, star-ribbon heroine, comet mecha, neon idol, cyber hacker, kaiju onesie, cat-ear streamer, star academy student, comic hero, comet knight, vampire, dragon lord, fox spirit, astronaut, block hero, pixel hero, paper hero, slime hero, seraph,
explorer in yellow, absurd food and appliance onesies. Give each a twist from our own game (stars, kittens, seesaws, weights, eggs, socks, moon rabbits).
Ads show the real game. The owner's own Roblox avatar never appears in a picture for the outside.

## 12. Order of work

1. **One hero, proven.** Skeleton, weights, fuse, body, head with painted face and all looks, two hairs, one outfit, one pair of wings, one aura, one awakening. Preview scene with a turntable (front, three-quarter, side, back, below), ten poses, a flight, and the 256 px test. Rounds until it stands beside the thunder cat without looking like the poorer brother. **No second set before that.**
2. Contract frozen, spec that walks all pieces, template piece per slot with comments, the lead starts the other lanes.
3. The hero in the game: ranch, seesaw, flight, landing, together. Save. The studio. Parcels.
4. Pieces in waves, each wave with a contact sheet the maker and a second pair of eyes have looked at.
