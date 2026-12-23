# Direction: the loop, second by second

What the player sees, hears and feels, written for everyone who builds a client half. Rules and numbers: `design/fathom/`.
Messages: `design/CORE_LOOP.md`. Who calls whom: `design/CLIENTS.md`. Tools: `design/LAYERS.md`. Places: `content/Sky.luau`, `content/Ranch.luau`. One beat is 0.5 seconds.

Three laws: **the player's touch answers in the same frame** (never wait for the server to show something); **the biggest thing on
the screen is always alive**; **after every high comes a breath** (silence before the drop makes the drop).

## The ranch (HUD mode `ranch`)

- Normal Roblox camera and walking. The tower fills the background from everywhere; giants behind the fence look over it like hills
  with eyes. Small pets live in the meadow, come running when the player lands, look at stars, at food, at each other.
- Every pet can be touched: she leans in, closes her eyes, purrs; a heart. Hold: feed. A wish is a bubble over a pet with one picture in it.
- On screen: Jump (big, bottom right) and Feed beside it, stars on top, up to four round buttons on the left (team, book, wishes, more).
  Nothing else. What the player should do next is the control that breathes.
- The jar is the money: it fills and empties for real, glows when it is worth feeding. The pile of grazed stars is walked into:
  it bursts and flies into the jar. The ruler is the goal: a flag at the height the team reaches now, a ghost flag where it
  would be after feeding the jar, the next world's picture above it, blinking when it is near.
- Morning (first visit of the day): warm low sun, wind socks point up, Big Mama yawns at the gate. No list of rewards, no pop-up.

## The jump (0 to 5 seconds, mode `show`)

Camera: low, on the grass, looking over the plank at the tower: pets come from the left, the player stands on the right end. It keeps the
whole falling body in the picture (far for giants), never closer than the player's own size.

| when | picture | sound |
|---|---|---|
| tap on Jump | the button squashes and flies away with the rest of the HUD; the player hops onto the plank; the camera is there in 0.4 s | whoosh, the music thins out to a roll |
| +0.3 s | the first jumper runs up, crouches (you can read the size of the leap in the crouch), leaps; its shadow runs ahead and tightens around the plank's end as a ring | steps by weight, a held breath |
| the landing | tap. Squash, plank bends and stays bent, 3 frames of held picture (5 for a giant), dust ring, the word in the sky (PERFECT in gold, GREAT, GOOD), everything small on the ranch hops | a drum in the pet's own pitch, wood creaks |
| each further jumper | leaves the ramp 0.15 s before the one before has landed; they pile up; the plank bends deeper and starts to glow; the camera steps back | the roll gets denser |
| the last landing | one frame of silence, then the plank snaps up. Lens kick from 70 to 96 degrees, speed lines, the ranch falls away, hats fly | bang; all music in |

No tap is Good. Every perfect in a row paints the word one step hotter; all perfect is a FULL BEAT: a golden ring runs around the whole horizon.

## The climb (12 to 25 seconds, mode `flight`)

- Camera: behind and below the flyer's back, 22 studs off, following the way (`way:Up`) but never looking steeper than 52 degrees up, so
  the worlds rush down past the player; the flyer sits in the lower third, items come from the upper third. It takes 60 percent of the
  flyer's own movement, leans with it (8 degrees), and leans 4 degrees into the curve. Field of view 76 plus up to 14 with speed.
- The flyer lies in the wind like a diver, arms back, turns the body into every movement; the scarf streams. Crew pets, as small as
  kittens under their feather scarves, hold on to the back and look where the flight goes.
- **Stars** hang in phrases on the sixteenths, rings on the eighths, and spin on the beat; within reach they jump to the hand; each one is the next tick on the scale.
- **Rings**: a hoop as big as a door; through its middle it closes around the trail and stays there: caught rings swing behind the flyer
  like beads on a string. The chain is therefore something you see, not a number (a small number helps).
- **Fever** (ten in a row): the sky turns gold from the flyer outward, stars come from everywhere, the band plays everything.
- **Hazards** are characters of their world, telegraphed for a full second. A hit: held picture 2 frames, wobble 0.6 s, half the beads fly off.
- **Tricks**: the pet leaps from the back in front of the flyer, grows for a moment to its real size (a giant fills the sky), does its thing.
- **Moments**: three per world, on the way itself: through sails, a whale, a teddy's arms. They never hurt.
- **A new floor**: it is in sight two seconds before; bang, and the world's name, music, light and interface have changed. The very
  first time: half speed for 0.6 s in the hole, the name in huge letters, all pets at home cheer.

## The top (3 to 6 seconds)

The flyer slows down, floats, turns to the view. The beads on the string line up under the feet and fire one by one like a rocket, a drum
roll, metres run up on a big counter. A record paints a line in the sky with the date and the pet who did it. Then it is quiet: wind, one
chord. The ladder of nests slides in from the thumb's side: each world passed, what still hides there (dark shapes), odds, weather. The best one
breathes; a ring around it runs out in 4 seconds. Tap: the nest jumps to the flyer, who takes the egg and tips over.

## The dive (8 to 16 seconds)

- Camera above the flyer looking down past it, never steeper than 68 degrees; far below, the ranch is a warm light that grows.
- At the tap the nest swings in front of the flyer and the egg floats into the arms, so it is there for the whole dive: its shell shows the odds as coloured bands.
- Eight glow rings lie in the floors and between them; each one makes the rare part of the band visibly wider. A weather cell beside the line
  (thunder, frost, rainbow...) hits the egg and leaves its pattern on the shell for good.
- Two seconds before the ground the scarf opens like a parachute; on the flower a ring closes. Tap: BULLSEYE, petals and light, and the egg cracks at once.

## Home (2 to 6 seconds)

- Stars pour out of the flyer into the jar one by one, faster and faster, the count runs, the last one rings.
- The egg: wobbles, looks at you through a crack. Three taps (each deeper), or it is already open. The light in the crack has the colour of
  the rarity, one second before you know. Rare: the picture darkens around it. Legendary: silence, the whole server's sky flashes.
- A new line sneezes, falls over, gets up, sees the player. Her sticker is slapped into the book. A twin runs into her sister and both
  shine. A coat runs over the body like water. A tap skips to the end of any of this.
- HUD back, Feed breathes, the ghost flag on the ruler shows what the jar would do.

## Feeding (1 to 5 seconds)

Hold: the camera comes closer, stars leave the jar in an arc on every sixteenth, she catches them with the mouth, a gulp travels down, the belly swells and
settles, kilograms roll, the flag climbs with a click for every world it passes. The pitch rises until you let go. At 100 kg, 1 t and 10 t:
she stops, shivers, curls into a ball of light (the music holds its breath), bursts open, and stands there in her next form while
the ground shakes; mega: a crown of light, and the ranch's ruler bends. Feeding never costs a tap more than holding.

## Screens

Rules: a screen is one picture with one job; it opens out of the thing or button that was touched; the ranch stays visible behind it; the
main action is at the bottom right, under the thumb; no screen has more than one level of tabs; text is the last means. Phone 568 x 320 first.

| Screen (system) | Opened by | What it looks like | Main action |
|---|---|---|---|
| `PetCard` (pets) | a short tap on a pet | hangs beside her body like a tag on a string: name, kilograms, a bar to the next form with the form as a shadow at its end, her trick as a big picture, stars of her rank, twins, coat dots. She strikes a pose meanwhile | hold to feed; small: rename, swap bowls, wear a coat |
| `Team` (pets) | round button "team" | the real seesaw drawn from the side: left the jumpers as portraits piled up in their order, right the player with the crew on the back; under it a strip of all pets; at the right edge the ruler that moves live | tap a pet, tap a place (or drag); "Best" fills it for height |
| `Book` (eggs) | round button "book", or the sticker flying in | a sticker album, one spread per world in that world's craft: four big stickers, empty ones as shadows; a stamp row for coats; the page glows when full | turn the page; tap a sticker: she comes running outside |
| `Tower` (worlds) | tap on the ruler or on "book" twice | the whole tower as one tall picture, scrolls; each floor with its nest, weather, star value, the own record line, friends' marks; Medals on the zones above the Moon | tap a floor: what lives there |
| nest ladder (flight, eggs) | by itself at the top | the same tower, only the floors passed, at the thumb's side | tap a nest |
| `Result` (flight) | by itself at home, small, at the edge, leaves by itself | three lines that count: height, stars, what was missing to the next floor | none; it never stops the player |
| `Wishes` (ranch) | round button "wishes" | three thought bubbles with the pets who think them, the reward in hearts and stars | tap: the camera flies to that pet |
| `More` (settings) | round button "more" | a fan of round buttons: wardrobe, shop, season, postcards, settings | |

Round buttons sit on the left edge under the stars, 48 px, at most four; a red dot never appears; something new makes its button wobble once.

## Size

20 kg is a kitten in your hands, 500 kg a horse, 10 t a house, 100 t a hill. Always show something small beside something big: birds, a fence, the
player. Big steps shake the camera by distance; small pets bounce; giants look down with one eye and are careful.

## Words

Few and short; every text is a literal in English with Spanish and Portuguese beside it. The game never begs, warns or counts down to a loss.
