# Wings, tails, capes and packs

What the hero wears on her back. Every piece is built in code from `packages/Wear`: no picture, no AI mesh, nothing to upload. Looks only: none of
them makes her faster or stronger. The clothes are in `systems/hero_wear` (its README tells how a set gets from the drawing to the hero), the kit in
`packages/Wear`, who wears what in `systems/hero`.

## One file, one piece
`src/shared/Wear/<wings|tail|cape|pack>/<id>.luau` returns `{ id, slot, name, set?, tier, channels, make = function(w) ... end }`. `make` puts shapes
with `w:Put` and hangs them on bones of their own with `w:Chain`. The name is English; Spanish and Portuguese stand in `src/shared/Text.luau` (the older
ones in `systems/hero_studio/src/shared/Text.luau`).

Triangles with ink: wings 7000, tail 2400, cape 2400, pack 2600, from afar three tenths of it. The whole hero stays below 34000 near and 8000 far.

## Rules that came from looking
- Players see her from behind, flying. A piece is judged there first, then standing, then from the front.
- Four things must read: at rest, in the beat, in a dive (it folds), in a landing (it follows late). `s.flat` is 0 standing and 1 flying, `s.sweep` grows
  in a dive, `s.beat` and `s.phase` are the strokes, `s.jolt` a push, `s.turn` a curve, `s.open` the moment she shows herself.
- Nothing moves alone: root first, tip late and further (`Move.beat(s.phase - 0.55)`), and nobody is ever quite still.
- A set piece is measured on the sheet (`python systems/hero_wear/tools/cells.py <set> grid 6 0`). What stands above her head goes 0.45 higher than
  drawn, because the head of the model is taller.
- Thin sheets: two forms that touch show no ink between them, so frames and borders are painted on the sheet. Cloth next to a spar is weighted to the wood.
- Colours come from `w.colours` and go through `Tint` where two of them must stay apart: every piece is also looked at in white with gold and in black with neon.
- From afar only large things have ink; a small one needs `far = true` to be there at all.

## Looking and checking
`sh systems/hero_wings/tools/see.sh <set or piece> sheet|wear|back|flight|poses|far` (`WIDE=2000`, `INK=gold|neon`; `<set>-hair-hat` leaves pieces out),
`python systems/hero_wear/tools/strip.py <set> drawing model flight poses` for one JPG of all, `lune run systems/hero_wear/tools/check <set>` for the rules
of the spec in seconds, `lune run systems/hero_wear/tools/count <set>` for triangles. The full spec is `systems/hero/tests/pieces_*`.

## The parts (written by tools/readme.py)

| part of `src/shared/Build` | what it makes |
|---|---|
| `Blaze` | a tongue of fire as one draws it: a fat S that ends in a point, with smaller points that split off at its sides |
| `Bow` | a satin bow as cloth, large enough to fly with or small enough for a glove: loops like fat drops with folds that run out of the knot, one broad band of light across them, a slim opening in which one sees the dark inside; ends cut like the tail of a swallow; a knot like a pillow |
| `Brush` | a fluffy tail with a painted end: fox, wolf, squirrel, a brush full of paint |
| `Butterfly` | the four wings of one, drawn on flat ground (Panel); a pattern is a short list of rules |
| `Cape` | cloth from the shoulders with folds that are really there, painted on both sides, moved by rows of bones |
| `Crystal` | a cut stone with flat faces, each in its own tone, so that it reads as glass without any glass |
| `Flame` | a drop of fire, round below and with a tip that leans |
| `Flock` | things that hang in the air on both sides of her and are her wings all the same: shards, cranes, leaves, clouds |
| `Gear` | a brass gear wheel as a toy maker cuts it: a thick disc, square teeth around it a little lower than the disc, a dome in the middle, everything seen from both sides |
| `Gem` | a cut stone as the set sheets draw it: flat faces, each in its own fixed light, one white spark, an even line of ink around it |
| `Haori` | the open coat of a moon guard as numbers, for everything that lies on it, under it or around it (set moonpatrol: the coat and the trousers in hero_wear, the sash and the sheath here), and the night meadow that is printed along its hem |
| `Laurel` | thick pointed leaves with a ridge down their middle, read off a sheet by their two edges |
| `Leaf` | a thin curved sheet: paper, cloth, the skin of a wing, a petal, a feather |
| `Moon` | the moon as it stands on that day, and how it is drawn on cloth: half a circle and half an ellipse, a sleeping face that stays readable in every phase, because the part without light is still seen |
| `Near` | how far a place is from a soft line, in plain numbers: asked for every corner and every point of a picture |
| `Panel` | a wing that is one stretched sheet in a frame: moth, butterfly, dragonfly, stained glass, kite, sail |
| `Plane` | the flat ground a wing is drawn on: `a` along it from the root, `b` across it and up, `out` to her back |
| `Plume` | a wing of broad rounded feathers, each a body of its own, one lying over the next |
| `Puff` | a flat outline blown up like a cushion: stars, hearts, moons, clouds, buttons, leaves |
| `Skinwing` | wings of an arm, long fingers and skin between them: dragon, bat, demon |
| `Star` | a plump golden star with five round points; it may have a small happy face |
| `Sweep` | rings along a path: tails, bodies, arms, horns, ropes |
| `Tail` | a tail of one piece on a chain of its own: cat, dragon, squirrel, comet, ribbon |
| `Tint` | colours that stay apart whatever the owner picks |

## The pieces (written by tools/readme.py)

| id | name | slot | set | tier | what it is |
|---|---|---|---|---|---|
| afterdark | After Dark | wings | free | 4 | A sign from a street that never sleeps, bent into two wings |
| aura | Almost There | wings | limitbreaker | 4 | No wings, the fire of somebody who has nearly found the end of what she can do |
| bluehour | Blue Hour | wings | free | 3 | A butterfly that shines like water after sunset |
| branchoffice | Branch Office | wings | laurel | 4 | Two twigs of laurel that got tired of being a wreath |
| butterside | Butter Side Out | wings | toasted | 3 | Two slices of golden toast as large as her back, a pat of butter melting on each; one has been tried already |
| cometjets | Comet Jets | wings | cometunit | 4 | Three thrusters a side on a joint, cream and plum, a cyan porthole at every end |
| cottonweather | Cotton Weather | wings | free | 3 | Three clouds a side, white above and violet below, a small sun behind the highest one and a flash of lightning under the lowest |
| deepglide | Deep Glide | wings | free | 3 | The wings of a manta ray, broad where they begin and pointed where they end, dark like deep water, with lights along the edge |
| dragonwings | Hoard Wings | wings | dragonlord | 5 | A dragon's wings, black arms with a cream claw, crimson skin |
| encorebars | Encore | wings | encore | 3 | Four bars of light on each side, as on a mixing desk |
| exitmaybe | Exit | wings | yellowrooms | 4 | Exit, Maybe |
| finderskeepers | Finders Keepers | wings | dontletgo | 5 | Five balloons that somebody let go of, on their strings, and all five strings are knotted to the back of her gown |
| firstfrost | First Frost | wings | free | 4 | A dragon of ice |
| fivelights | Wish Lights | wings | surge | 3 | No wings, six small candle flames, three on each side, going up and out from the shoulders |
| fivetails | Lantern Fox | wings | foxlantern | 4 | Seven fluffy tails (the drawing has seven), each with a flame at its end, spread like a fan |
| foureyes | Wide Awake | wings | free | 3 | On each wing sits an eye as large as her own, with a lid of a darker colour and a light in it |
| fullywound | Fully Wound | wings | windup | 4 | A golden key as wide as she is stands out of her back, and on each side it drives a wing of three brass wheels |
| goodwind | Good Wind | wings | free | 2 | Two kites a side on strings that are tied to her back, with tails of bows |
| greatbow | Tied by Two Kittens | wings | ribbonvow | 4 | One enormous satin bow on her back, tied by two kittens with ears like the points of a star |
| helpinghands | Helping Hands | wings | byhand | 4 | Two hands of white clay, each as long as she is up to the neck |
| highfive | High Five | wings | free | 3 | Two gloves as large as her head hang in the air beside her |
| kilnheart | Kiln Heart | wings | free | 4 | A dragon that has a stove inside |
| lanternwings | Paper Lights | wings | lanternmoth | 4 | Four moth wings built like lantern screens |
| lateagain | Late Again | wings | wobble | 4 | A cape of jelly in five lobes, poured in three layers, raspberry, orange and lemon, with a line of cream between them and fruit in it |
| lateoctober | Late October | wings | free | 3 | Eight maple leaves a side that a wind has laid into the shape of a wing |
| longwayup | Long Way Up | wings | pawcorps | 4 | What one needs to wash a giant |
| missingsocks | Missing Socks | wings | tumbledry | 5 | The round door of a dryer on her back, and behind its glass the washing goes round |
| monarch | Long Way South | wings | free | 2 | A butterfly like stained paper |
| moonlit | Lullaby | wings | free | 4 | A night butterfly |
| moonmobile | Moon Mobile | wings | moonwitch | 4 | A crescent as large as her head on each side, three stars on threads below it, like the mobile over a cradle |
| nearlybroken | Nearly Broken | wings | free | 4 | Seven shards of one crystal a side |
| nightshift | Night Shift | wings | free | 2 | The wings of a bat, small, pointed and a little torn, with thumbs |
| northernlights | Northern Lights | wings | free | 5 | A wing of light |
| ohcrumbs | Oh | wings | fallsup | 5 | Oh, Crumbs |
| outofthepicture | Out of the Picture | wings | nearlydone | 5 | On her back a small canvas, a painting by numbers, two thirds done |
| passedaround | Passed Around in Class | wings | stillwet | 4 | A paper dart as large as she is, folded out of a page of an exercise book, nose up on her back |
| patchsails | Patchwork Sails | wings | crosswind | 4 | Two sails of an old ship on wooden spars, one crimson patch on each, thin ropes |
| peacockfan | Peacock of Glass | wings | gemqueen | 4 | A fan of nine crystal feathers, pink and ice in turn, a cut stone at the end of each and a large one where they meet |
| pinwheels | Pinwheels | wings | paperwind | 3 | Two paper windmills as large as her head on cords from her back |
| pixelhearts | Likes | wings | streamcat | 3 | Three hearts of large pixels on each side, big, middle, small |
| plushbats | Plush Bats | wings | stitches | 3 | Two small bat wings of violet cloth, stuffed, mended with a piece of rose |
| quarterpast | Quarter Past | wings | free | 4 | Wings from a tower clock |
| robothands | Hands Off | wings | pilotzero | 4 | The robot has gone on holiday and left only its hands |
| rosewindow | Rose Window | wings | free | 4 | A butterfly of coloured glass in lead |
| seraph | Six Wings | wings | sixwings | 5 | Two up, two to the sides, two small ones down, white feathers with ends of sky |
| skimmer | Skimmer | wings | free | 3 | A dragonfly's four long wings of thin glass with a net of veins and a dark spot at each tip |
| sleepsthrough | Sleeps Through It | wings | readyornot | 4 | A flying squirrel sewn of patches holds on to her back and is asleep |
| sleepyking | Sleepy King | wings | shadowking | 5 | A cat made of night lies on her back, chin on her head, both paws over her shoulders, a crown that is too small for it |
| sleeves | Sleeves in the Wind | wings | setpoint | 4 | The sleeves of the jacket round her hips |
| slips | Overdue Slips | wings | nightschool | 4 | Three detention slips of thick paper stand in the air behind her, each with the red stamp of a grumpy little face, their lower corners burning with small mint flames |
| summerslice | Summer Slice | wings | free | 2 | Two slices of melon a side, one of them bitten |
| suncatchers | Sun Catchers | wings | firstcheese | 4 | Two blue solar panels on orange hinges |
| sundaybest | Sunday Best | wings | free | 4 | One pair of wings as they are in old paintings, three layers of feathers, longer than she is tall |
| sweetswirl | Flutter Pop | wings | free | 2 | A butterfly made of lollipops |
| thousandwishes | A Thousand Wishes | wings | free | 4 | Five paper cranes a side, the largest nearest to her |
| throwssomeshade | Throws Some Shade | wings | taketwo | 5 | A small projector on her back, two reels that turn, and on its back wall the film that is on |
| toosmall | Much Too Small | wings | hatched | 3 | Two tiny wings of yellow down |
| broomtail | Clean Exit | tail | free | 2 | A witch's broom stuck in her belt at the back |
| bunnypuff | Cotton | tail | free | 1 | A rabbit's tail, a ball of cotton wool that stays in the air a little longer than she does |
| cattail | Do Not Touch | tail | free | 1 | A cat's tail with rings, drawn like a question |
| comettail | Falling Star | tail | free | 4 | She has caught one and pulls it behind her |
| dragontail | Hoard Tail | tail | dragonlord | 4 | A thick black dragon's tail with five golden spikes, the last one sits on its end like a blade |
| foxbrush | Autumn Brush | tail | free | 2 | One fox's tail, as thick as she is and softer |
| giftbow | Gift Wrapped | tail | free | 2 | A bow as broad as her back, with two long ribbons |
| imptail | Little Trouble | tail | free | 2 | A thin tail with a heart at its end that points the wrong way round |
| koitail | Slow Water | tail | free | 4 | The tail of an ornamental fish, scales on its root and two long fins like veils |
| monkeytail | Swing By | tail | free | 1 | A long thin tail that ends in a curl, as if it held on to something |
| plug | Unplugged | tail | streamcat | 2 | A black cable for a tail, a round plug at its end |
| plushtail | Dinner Plate | tail | tinyterror | 3 | The thick tail of a monster made of fleece, with three round felt plates |
| squirreltail | Nut Fund | tail | free | 3 | A squirrel's tail that is larger than any squirrel |
| wolftail | Long Winter | tail | free | 2 | A wolf's tail, heavy and low, its under side pale, its fur in broad tufts |
| allbutone | All But One | cape | free | 4 | Six plates of clay, one over the other like the back of somebody who rolls, a thumb print or two in each |
| bestside | Her Best Side | cape | free | 4 | A golden frame on her back, and nobody in it |
| burninghem | Burning Hem | cape | comet | 4 | # selene |
| laststand | Last Stand | cape | free | 2 | # selene |
| mapcoat | Map in the Lining | cape | grandvoyage | 4 | # selene |
| nightlining | Night Lining | cape | free | 4 | # selene |
| raincape | Local Showers | cape | free | 4 | A rain cape, and that is meant word for word |
| sashend | Long Farewell | cape | moonpatrol | 3 | The wide pale sash that ties the coat and holds the sheath, with a flat knot at her left behind |
| slowrunner | Slow Runner | cape | free | 4 | A cape of caramel sauce |
| snowcapelet | First Snow | cape | free | 2 | A short cape round both shoulders with a thick white rim and little bobbles on it |
| stardust | Wishes | cape | free | 5 | # selene |
| surprise | Peekaboo | cape | free | 3 | # selene |
| thousandfeathers | Thousand Feathers | cape | free | 4 | A cape of feathers in rows, every row lighter than the one above, the last ones hang over the edge |
| wrongwayup | Wrong Way Up | cape | free | 4 | A bat of thick wool that has hung itself by its feet on a stick across her shoulders, the wings half round her like a cloak |
| flyingbook | Next Chapter | pack | moonwitch | 3 | A small open book with a silver cover that hovers beside her shoulder and turns its own pages |
| lostluggage | Lost Luggage | pack | yellowrooms | 3 | A satchel of dark leather with a flap, two straps with brass buckles, and a rolled mat on top for whoever does not find the way out before evening |
| lunarlunch | Lunar Lunch | pack | firstcheese | 3 | A white rocket pack as round as an egg, with an orange nozzle that looks like an eye |
| sheath | Nothing to Draw | pack | moonpatrol | 2 | A plain dark wooden sheath across her lower back, held by the sash |
| softplates | Felt Plates | pack | tinyterror | 2 | Three round plates of stuffed felt in a row down her back, as large as cushions |
| woodsword | Calm Blade | pack | lanternmoth | 2 | A wooden practice sword across the back of the belt, tied with two cords |
