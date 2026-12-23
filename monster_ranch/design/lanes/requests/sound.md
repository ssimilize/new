# Requests of lane sound

Every sound named here exists (`Stage.Sound:Play(name, { at, pitch, volume })`), is in the key of the song and set to its loudness. Only the call is missing,
and the file belongs to another lane. Line numbers of 23 Dec 2026.

## Calls that are missing

**Lane flight** (`systems/flight/src/client`)

| where | add |
|---|---|
| `Tricks/*.luau`: `s:Do("jump" / "cheer" / "yawn" / "sneeze")` | the crew is `quiet`, so nobody hears them. Best in `Act:Do` itself: after the act starts `stage.Sound:Voice(line, "effort" / "happy" / "yawn" / "sneeze", { kg = kg, volume = 0.8 })` |
| `init.luau:1577` result card | `tally` per line, `pitch = 1 + 0.12 * index`; `:1600` every star: `fanfare` |
| `init.luau:1002` the ring closes | `aim` at 4, 3, 2 and 1 beats before the ground, `pitch` 1, 1.12, 1.26, 1.5 |
| `init.luau:1088` tapped, but no bullseye | `near` |
| `init.luau:1018` the nest gives the egg | `clunk` when it swings in, `fall` at volume 0.5 when it drops away |
| `init.luau:568` a rule of the Deep Sky begins | `rule` |
| `init.luau:395` weather charges the egg | `weather` in place of "floor", and only one "charge" |
| `init.luau:1263` flight refused or lost | `rewind` |
| `Ladder.luau:130, :139` | `tick` per step; `aim` in the last two seconds of the ring |

**Lane pets**

| where | add |
|---|---|
| `Feeding.luau:319` each mouthful, eight a second | too much today: let `gulp` sound for every fourth note only; the climbing note is enough |
| `init.luau:585` new outfit or pose | `unwrap` |
| `Herd.luau:418, :452, :633` dance, wave, greeting | `Sound:Voice(line, "giggle" / "asks" / "happy", { kg = kg, at = head })` |

**Lane ranch**: `World/Pile.luau:197` `plink` when the pile grows, `:208` `plink` at volume 0.5; `World/Plot.luau:206` `gust`, `:209` `deflate`; wishes: `Sound:Voice(line, "asks", ...)`;
Big Mama: give `line` and `kg` with every squeak, purr and yawn.

**Lane eggs**: done 23 Dec: `roll`, `flick`, `spin`, `poof` and the newborn's "surprised". Her "happy" was there already: `cheer` from Critters says it with her voice.

**Seesaw, worlds, together, opening**

| where | add |
|---|---|
| `seesaw/.../Spots.luau:136`, `Show.luau:634`, `Ruler.luau:181` | `nope` in place of "squeak" |
| `seesaw/.../Ruler.luau:320` the flag climbs a world | `ratchet` in place of "floor"; `:274` new paint: `trick.float` at 0.5 |
| `worlds/.../init.luau:90` gates in a row | `blip`, `pitch = 1 + 0.1 * index` |
| `together/.../Plaza.luau:109` the clock | `alarm` in place of "ready" |
| `together/.../Gather.luau:380` the whole field jumps | `Stage.Moment("bang", plank)` in place of "whoosh"; `:94` and `Visit.luau:183` `poof` |
| `opening/.../First.luau:83` Big Mama sniffs in her sleep | `sniff`; in between `Sound:Voice(line, "snore", { kg = 12000 })` |

**World lanes**: `world_toon/.../Moments.luau` `:14` `honk` and `flap`, `:53` `sweep`, `:86` `flap` and `bounce`; `world_moon/.../Moments.luau` `:17` `moo`, `:47` `ding` and `sizzle`,
`:103` `creak`; `world_foil/.../Moments.luau` `:40` `creak`, `:147` `chuff` and `cheer`, `:267` `shatter` at 0.6, `:335` `clank`; `world_clay/.../Wheel.luau` `splat`.

## For the owner: twenty sounds that would gain most from a recording or an upload

Nothing here is needed: every one of them answers today with what the client carries. This is the order in which a real file would be heard most. Each: mono, 48 kHz,
no reverb, starts at once (less than 5 ms of silence), peak at -3 dB, .ogg or .wav; pitch as written, because the code transposes it into the key of the song.

| | sound | today | exactly what to record or buy |
|---|---|---|---|
| 1 | pet voice, small | a bent single wave | 6 syllables ("mi", "pa", "wu", "na", "yo", "eh"), a childlike creature voice held on C5 for 0.6 s each, no breath before |
| 2 | pet voice, giant | the same, lower | the same 6 syllables by a deep voice on C3, soft, chest tone, 1.2 s each |
| 3 | giggle | three short tones | 5 short laughs of a creature, 0.3 to 0.6 s, no words |
| 4 | snore and purr | noise with a tremble | one breath in and out of a big animal, 3 s, that loops; one purr, 2 s, that loops |
| 5 | bang (the plank snaps up) | an explosion, cut short | a thick wooden board released from a clamp: a hard crack with a deep "whomp", 0.8 s, 3 takes |
| 6 | land.giant | the same explosion | a sandbag of 100 kg on earth, close, with a long low tail, 1.5 s, 3 takes |
| 7 | creak and bend | a cartoon scrape | a wooden ship or an old door under load, slowly, 2 s, 4 takes |
| 8 | caught star | the click of a slider, tuned | one note C6 of a toy glockenspiel, hard mallet, 1.2 s; and the same on C5 |
| 9 | toy piano for toon | the same click | C3, C4, C5, C6 of a toy piano, 1.5 s each |
| 10 | music box for plush | a sine tone with a bell | C4, C5, C6 of a music box with 18 notes, 2 s each |
| 11 | fairground organ for foil | a saw-like wave | C3, C4, C5 held for 2 s, loop points at a zero crossing |
| 12 | flute for painted | a pipe-like wave | C4, C5, C6 of a wooden flute, breath in the attack, held for 2 s |
| 13 | humming choir for fluff | the "oof" held | four people hum C3, C4, C5, held for 3 s, loops |
| 14 | upright piano for film | two waves a little apart | C2, C3, C4, C5 of a bar piano a few cents out of tune, 2 s each |
| 15 | kick, snare, clap, hat | noises cut from an explosion and water | a small dry kit: kick with a click on top, snare with brushes, two hands, closed and open hat |
| 16 | shell cracks | splashing water, cut | a hen's egg close to the microphone: 5 cracks from small to open |
| 17 | egg opens | noise and three notes | the shell falls into two halves on wood, 0.7 s |
| 18 | legendary | noise, a blow and bells | a choir of children on one chord C major with a crash that swells backwards, 1 s up and 2.5 s down, no melody |
| 19 | parachute | noise | a big cloth snaps open in the wind, 0.6 s, 3 takes |
| 20 | birds, crickets, frog, owl | bent sine tones | one blackbird phrase, one tit, 2 s of a cricket, one tree frog, one owl, each dry and alone |

Uploads need the owner's word; so does the choice between recording, a bought library and generation. With files 1, 2, 5, 8 and 15 most of the "made from a slider" is gone.

## Where each request stands (lane glue, 23 Dec 2026)

- **Flight**: done, all nine rows (voices in `Act:Do`, sum, countdown, near, nest, rule, weather, rewind, ladder). The stars of the sum have one fanfare when all were caught, not one each: three stars a sum do not exist any more.
- **Pets**: done (gulp every fourth note, `unwrap`, voices of dance, wave and greeting).
- **Ranch**: done (pile, socks, wishes, Mama). **Eggs**: done. **Opening**: done (`First.luau`).
- **Seesaw**: done (`nope` three times, `ratchet`, `trick.float`). **Worlds**: done (`blip`, at most three a second).
- **Together**: done (`alarm`, `poof` twice, `bang` as a sound: the whole moment would stop the band of those who stay).
- **World lanes**: done (toon, moon, foil, clay, and the singing hippo of foil): `place:Say`, `worlds/tests/client_moments.spec.luau`.
- Twenty recordings: open: owner.
