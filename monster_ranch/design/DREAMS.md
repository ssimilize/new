# Dream worlds: the tower wears costumes

The owner, 23 Dec 2026, about the character creator: "make skin inspired by viral ideas like anime and popular media do the same for the games worlds this would be an easy way to adversize
the game with recognizable look players would click on". And about quality, the same day: some things are made "to a way lower quality than they should". Quality before number.

## 1. The idea

The nine worlds stay what they are. Every day the sky dreams: **one of the first three floors** (so that a player of the first hour sees it) and **the player's highest open floor** wear a dream: another art, sky, stars, hazard, song, interface
colours, folk and moments, and two parcels with pieces of that dream's set (`design/HERO.md`, section 9). Above the Moon the zones walk through dreams too. Heights, stars, eggs and rules of the flight do not change: only the costume. The day is the same for everybody (seed = the day), the tower screen shows
today's and tomorrow's dream, and the banner says "Today: Blossom Shrine".

A child sees the first second of a dream and says "that is like ...". The ad shows it: one hero, wings open, in front of it.

## 2. Contract

- Rows in `content/Dreams.luau`, the same shape as `content/Worlds.luau` (`id, name, star, hazard, sky, colours, skin`) plus `craft` (the id of the world whose craft in `packages/Craft` it borrows, or its own craft file), `set` (the hero set) and `song` (borrows a world's song until lane `sound` writes one). They are added to `Worlds.ById`,
  **never to `Worlds.List`** (floors, eggs, books and pets count that list).
- One question for everybody: **`Laws.look(place, day?, highest?) -> row`** answers the row whose art stands at a place today. Today `Worlds.List[Laws.art(place)]` is asked in `core/client/World/Stack/init.luau` (`artOf`), `systems/flight/src/shared/Course.luau:226`, `systems/seesaw/src/client/Ruler.luau:266,349`,
  `systems/worlds/src/client/{init:53,107,110, Banner, Screens/Tower:86,150,514}`. Those switch to `Laws.look`; the server sends day and height once, the course of the flight is made from the same row on both sides.
- Per-world things are looked up by id and must exist for a dream or fall back: `Stage.World(id)`, `Stage/Looks`, `Stage/Sky/Painters/<id>.luau`, songs, interface skins (`core/client/UI/Skins.luau:136`), `Stage/Fx.luau:81`, `packages/Craft/Recipes.luau:100` (falls back to toon today: use `craft`).
- One pack a dream: `systems/world_<id>`, built like every other world (`systems/world_toon/README.md`, "How to build the next world"; limits in `design/CLIENTS.md` section 7).
- With no dream (switched off, failed to load) the floor simply wears its own art. A spec proves it.

## 3. The bar

The two best finished worlds beside it, and a stranger who names the genre from the sky alone and from a 256 px picture of the first second. Eight pictures judge a dream: foot, climb, ceiling, dive, three moments, and **the poster**: hero in the middle, 50 to 80 % of the height, the world behind, readable at 256 px.
Every dream has one thing one tells friends about, a hundred studs tall or absurdly small. No empty stretches: something with a face at least every second. Forms are round and clean, colours few and strong, no muddy shade, no facets one can count.

**Weight.** One picture never shows more than 80,000 triangles of a dream, 45,000 on average over a flight (`tests/crowd.spec.luau` of each pack,
one line: `systems/worlds/tests/DreamCrowd`). The heaviest picture is always the look down through the whole world at the start of the way home.
So whatever stands or floats more than once goes through `packages/Far`: far away a light copy, near the real thing; whatever only ever stands far
outside (from radius 330) or in the tower is made light in its recipe file; whatever stands a hundred times (a link of an arm) is built light by hand. A third
copy, `_dim`, has no ink lines at all: for what is further away than 260 studs and stands there by the dozen. What flies by itself through
the picture is moved with `Far.Move`, so that it changes its copy on the way.

**Outside out.** `Shape.lathe(..., { open = true })` does not look for its outside: a profile that runs upwards faces inwards and is not drawn
(for a day a giant sheep had no eyes and a school no walls). Every open lathe ends in `:Outward()`, except one that is seen from inside.

## 4. The dreams, in this order

| Dream | What one recognises | What is ours about it | Set |
|---|---|---|---|
| **Blossom Shrine** (`shrine`) | red gates in a row up the sky, cherry blossom storms, paper lanterns on water, wooden stairs, fox spirits, festival drums at night | the gates are rings, each one plays a drum and lights the next; the fox at the top is as long as a train and curls around the tower; petals turn into kittens' paws | storm fighter |
| **Kaiju Bay** (`kaiju`) | a tiny city by the sea, giant monsters, sirens, helicopters, searchlights | the monsters are **your own pets**, giant, in cardboard monster suits, playing with trains; houses hold on to their roofs and gasp; a baby sneezes a tower over, and it stands up again | kaiju onesie |
| **Neon Stage** (`neon`) | a night city of a stage show: towers of light, screens, light sticks in thousands, spotlights, a stage in the clouds | the choir are nine kittens on one microphone; every ring is a note and the crowd sings it back; miss one and the whole city goes "ooooh" | star choir |
| **Comic City** (`comic`) | halftone dots, thick panels, speech bubbles, action words, a masked hero's skyline | the flyer breaks through page after page; the bubbles comment on how one flies; behind the page the artist's hand rubs out an obstacle | masked comet |
| **Temple of the Winds** (`temple`) | marble steps in the clouds, gold, laurel, lightning, statues, winged horses | statues cheat at games when nobody looks and freeze when the camera turns; the god of thunder is a very small hamster | winged temple hero |
| **Lost Halls** (`halls`) | endless yellow rooms, buzzing lamps, tiled pools, doors in the sky | cute-spooky: the thing around the corner is a shy sock that wants to be friends; one door leads out over the clouds | explorer in yellow |
| **Sugar Kingdom** (`sugar`) | chocolate rivers, lollipop woods, iced towers | a pudding is king; he tries to be strict, but he wobbles and has to laugh, and his cherry lands on a sad cake | glamour queen |
| **Toy Room** (`toys`) | a child's room from the eyes of a toy: bed as a cliff, wooden trains, a lamp as the moon | a giant kitten grows longer and longer until she boops the flyer; a picture book falls open and she wants to hear the story too | wind-up toy |
| **Dragon Castles** (`castle`) | castles on rocks, banners, dragons, a full moon | the dragon wants to be terrible and toasts the marshmallows of the guards instead | dragon lord |
| **Robot Hangar** (`mecha`) | a giant robot in its dock, gates, rockets with trails of smoke | the robot is a chick; the rockets are eggs that hatch: "WAIT FOR US!"; its rocket fist wants a fist bump | comet unit |
| **Pirate Sky** (`pirate`) | ships that sail on clouds, a kraken, treasure | the crews are capybaras who cannot be hurried; they fight with pillows; the kraken wants a hug | crosswind |
| **Pixel Land** (`pixel`) | a jump-and-run of the eighties, everything in squares | the final boss is glad that somebody has come at last: "YOU CAME!"; a huge thumb presses the button | stream cat |
| **Block Meadow** (`meadow`) | a world of cubes in the morning | in a world of cubes the giant is a round sheep that hides its roundness, until it finds out that it can roll | stitches |
| **Star Academy** (`academy`) | a school of magic at night, books that fly, candles in the air | the professor is an owl who sleeps through his own lesson; the class turns him into a teapot | moon witch |
| **Midnight Sea** (`deep`) | the deep sea, glowing creatures, an anglerfish | he is afraid of the dark and has a bedside lamp for a lure; jellyfish are his night lights | lantern moth |

Who builds: `dreams-a` Blossom Shrine, Kaiju Bay · `dreams-b` Neon Stage, Comic City · the rest is free.

## 5. Do not copy

Genre, trope and archetype are free; a picture, name, logo, character, building, sound or costume of somebody is not (`design/HERO.md`, section 11, and `design/research/viral-looks-2026-12.md`). Known towers, stations, schools and streets of films and series are not built, no known song is quoted, no brand on a sign.
Signs carry our own words. The test: a fan names the genre, never the title.
