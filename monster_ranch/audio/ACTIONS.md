# What a player does, and what answers

Every line of code that asks for a sound: `CALLS.md` (written by `python audio/studio/actions.py`; run it again after changes). This page is the same seen
from the chair. **In tune** = the notes move into the key of the song that plays. **Voice** = the pet says it herself (36 throats, lower with her weight).
"to add" = the sound is ready under that name; the line where to call it stands in `design/lanes/requests/sound.md`.

## On the ranch

| the player | hears | was, and what changed |
|---|---|---|
| stands there | the song of home, every 16 bars a song from a world of this visit; birds in the morning, bees at noon, crickets and frogs in the evening, an owl at night | silence behind the music |
| walks | wind only when fast | nothing |
| presses a button, a tab, opens, closes | press, tab, open, close, in tune | was always C |
| presses one that cannot | error; for things in the world: to add `nope` | "squeak" for four different refusals |
| pets her | purr: voice | one purr for all |
| holds Feed | a note per star that climbs with the jar, eats: voice, gulp, burp | too much: 4 gulps a beat. Asked: gulp every fourth |
| watches her grow, evolve | grow, sometimes "oh!"; charge, silence, evolve, two bars of the hook | |
| sees her sleep, yawn, sneeze, jump, cheer | snore, yawn, sneeze, effort, happy: voice | "oof" at another speed |
| comes home and is greeted | to add: `giggle`, `asks` (pets that wave and dance are silent) | nothing |
| empties the star pile | pop and rising notes; a pet drops a star: to add `plink` | |
| pokes Big Mama | purr, yawn, sneeze, squeak in a voice of about 12 t | |
| gets a gift | toast; to add `unwrap` | |
| puts down decor, plays with it | sounds of lane props: honk, slide, bounce, bell ... | |

## The launch

| the player | hears | was, and what changed |
|---|---|---|
| starts it | whoosh, the band turns into a soft roll | |
| sees each pet run and jump | bend, jump, her effort (voice), a tom that climbs, creak: lower and longer with every kilogram; the roll gets denser and climbs | creak and bend could not be heard on a phone (-40 LUFS): now a groan at 700 Hz |
| taps well | good, great, perfect: one, two, four notes, higher with every pet | were 6 dB too soft under the roll |
| hits all | fullbeat | |
| the last second | nothing at all | |
| the plank snaps up | bang, launch, and in the same instant bar one of the climb | |
| cannot pay for a launch | to add `nope` | squeak |

## The flight

| the player | hears | was, and what changed |
|---|---|---|
| catches a star | a tick at once and a note on the next eighth, a step higher each time, on the instrument of this world; from the fifth in two voices, from the tenth as a chord | always the same bell, always C; long chains silenced everything else: they have voices of their own now |
| flies through a ring | ring, in tune, higher with the chain | drowned in fever |
| misses | a boing, a wah-wah or a plop, never the same twice | a shrug nobody noticed |
| bumps into something | thump and an "oh!" (voice), nothing sad after it | |
| smashes, plucks | shatter, pop | |
| uses a trick | the sound of its kind, duet when two match, ready when it is full; the pet's own voice: to add (flight pets are quiet) | |
| reaches fever, loses it | fever, the hook with everything; feverEnd | fever was hardly louder than the climb: 2 to 3 dB now and one octave wider |
| breaks through a floor | floor, and the next song from bar one, in a higher key | |
| falls through gates in a row | to add `blip`, rising | nothing |
| meets a rule of the Deep Sky | to add `rule` | nothing |
| goes faster | wind that swells and brightens with the camera's speed | nobody had called the loop |
| climbs the ladder at the top | rocket rungs, then breath, held chords, a thin high wind, an echo as long as four seconds | |
| picks an egg | tower notes; keys: to add `tick`; the ring runs out: to add `aim` | |
| dives | whoosh, the dive of this world's song | |
| charges the egg in weather | to add `weather` | "floor", as at a gate |
| opens the parachute | parachute, and with it the landing page of the song | the song of the dive ran on |
| lands | aim (to add) for the ring that closes, bullseye or land; `near` for almost (to add) | |
| reads the result | to add `tally` per line, `fanfare` for every star | nothing |

## Eggs

| the player | hears | was, and what changed |
|---|---|---|
| puts it into the nest, touches it | wood, wobble, squeak: voice | |
| cracks it | crack, snap, charge that climbs with the shell | |
| opens it | hatch; rare: breath, five notes; legendary: one second without any sound, then everything | |
| sees the shell fall | pop; the cup rolls: to add `roll`; the lid spins: to add `spin`, `flick` | nothing |
| meets her | sticker, her first words: to add `Voice(line, "surprised")` | |

## Together, the opening, the worlds

| the player | hears | was, and what changed |
|---|---|---|
| waves, high fives, stickers | pop, perfect, wood | |
| launches with the whole field | whoosh; to add the moment `bang` | |
| hears the clock of the field | tick, ready; to add `alarm` | the same as a trick |
| watches Big Mama breathe on the first screen | to add `sniff` and the voice `snore` | nothing |
| passes a gag of a world | film, clay, foil: their own; toon and moon: to add `honk`, `sweep`, `flap`, `moo`, `ding`, `sizzle`, `chuff`, `clank` | nothing |

## Loudness

Shelves (LUFS of the loudest 0.4 s, `audio/studio/shelf.py`): what gives goose bumps -12, floors and landings -15, rewards -16 to -18, things that happen
every few seconds -20 to -22, stars and small things -24, the interface -27 to -33. A climb plays at -21.5, a fever at -19, home at -28, the air of a place at -38.
Big ones may take a voice from small ones; at most 12 effects, 8 caught notes, 4 pets and 32 voices of the band at once (8, 5, 2 and 16 on a weak phone).
