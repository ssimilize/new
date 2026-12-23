# To be judged by ear

Nobody has heard any of this in Roblox yet, and whoever wrote it cannot hear. The numbers are measured on files rendered on this PC with the game's own
code; taste is not. Two ways to listen:

- **On this PC, without Roblox:** `build/listen/*.wav` (made by `audio/README.md`; the echo, the reverb and the limiter of the engine are imitated).
- **In a play session:** `Stage.Sound:Play("name")`, `Stage.Sound:Voice("staticat", "happy", { kg = 300 })`, `Stage.Band:World("jelly")` in the command
  bar of the client. Tick the row, or change it in `core/client/Stage/{Sounds,Voices,Rooms,Songs/*}.luau`.

Source: words are slices of the ten sound files every Roblox client carries (`Samples.luau`: bar = volume_slider.ogg, sine the same held,
vowel = oof.ogg, crack hiss splash = impact_water.mp3, boom rumble = impact_explosion_03.mp3, thump = action_jump_land.mp3,
hop = action_jump.mp3, scrape = action_get_up.mp3, water = action_swim.mp3, wind = action_falling.ogg; nose, horn, pipe, reed = single cycles of these).
`#number` = a public sound by Roblox; every such sound also has a slice, so it still answers when the number is gone. `a|b` = one of them, by chance.

**Ask of every sound:** does it fit a toy world? Is it too loud beside the music? Does it click at the start or the end? Is it still pleasant
the thirtieth time?

## First of all

- [ ] `flight.wav`: one launch, climb, fever, gate, dive and landing with everything a player does. Can you tell what happens with your eyes shut?
- [ ] `lift.wav`: nine worlds, one gate after the other. Does every gate feel like going up?
- [ ] `voices.wav`: all 36 lines, each at 20 kg, 340 kg, 5.8 t and 100 t. Which ones are cute, which ones are only strange?
- [ ] `voice_staticat.wav`: one pet says everything she can say.
- [ ] `air.wav`: every place without music, then the wind of a flight.
- [ ] The 28 public ids below: we know that they load, not what they sound like.
- [ ] `legendary` and `bang`: the two that must give goose bumps. Is the deep blow felt on a phone, or only heard on headphones?
- [ ] `tick` and then `Stage.Sound:Note(1..15)` while the band plays: are the notes on the beat, and in tune with the tune?
- [ ] Bluetooth headphones: how late are the notes after the hand?

## The interface

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | tap | bar, #15675032796 or #15675059323 or #16480568821 | a fingertip on a wooden toy | sharp? the three must be alike in loudness |
| [ ] | press / release | thump bar / bar | a soft button down, up | together they are one click |
| [ ] | back | bar | two notes down | |
| [ ] | open / close | #15675037413 bar / #17208405682 bar | a drawer: two notes up, two down | the public layer must not whoosh over the notes |
| [ ] | tab | bar hiss | a card flicked | |
| [ ] | toggle | bar | a small switch, up | |
| [ ] | error | #17208353912 vowel | a friendly "uh-uh" | never a scolding buzzer |
| [ ] | toast | #17208361335 bar | someone waves | |
| [ ] | count | bar | a counter runs; many a second | tiring? |
| [ ] | unlock | bar hiss | four notes up and glitter | |
| [ ] | page | #15675037413 hiss | a page of thick paper | |
| [ ] | sticker | thump crack bar | slapped into the book | the slap counts |
| [ ] | ready | bar | two tiny notes: a trick is full | heard in the flight without hurting |

## Stars and rings

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | tick | bar hiss | under every caught star, at once | hardly noticed alone |
| [ ] | star | bar | a light double ping | |
| [ ] | coin | bar, #17208319162 or #127645268874265 | a coin on wood | the id changes the character? |
| [ ] | pour | bar hiss | beads into a jar, many a second | |
| [ ] | jar | bar #16480570986 | the last star rings the glass | |
| [ ] | ring | hiss bar | through a hoop: air and a note | |
| [ ] | miss | sine or horn or bar | a boing, a wah-wah or a plop, never twice the same | funny the third time? not a punishment |
| [ ] | chain | bar | three notes up | |
| [ ] | fever / feverEnd | bar hiss #15675043410 / sine hiss | the gate of heaven opens / air goes out | |

## The jump

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | jump | hop #12222124 hiss | a spring in the legs | |
| [ ] | creak / bend | scrape reed / scrape reed | the plank under a giant groans | wood, or a door in a horror film? |
| [ ] | land / thud | thump hiss bar / boom thump hiss | small feet / a giant | thud under the held picture: one blow |
| [ ] | bang | boom crack #12222103 hiss bar | the plank snaps up | the crack first, then the air |
| [ ] | launch | #12222065 hiss sine | a rocket made by children | |
| [ ] | perfect / great / good | bar | four, two, one note | clearly a ladder |
| [ ] | fullbeat | bar hiss | the whole orchestra stands up | |

## The flight

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | whoosh | hiss, #15675024286 or #15675028888 or #15674975792 or #15675012262 | something passes close | all four alike in loudness |
| [ ] | fall | sine hiss | a cartoon fall | |
| [ ] | bump | thump hiss and her voice | "oh!" against a cushion | funny, not painful |
| [ ] | floor | boom hiss bar | through a ceiling into a new world | on the bar line with the new song |
| [ ] | rocket | boom hiss #12222095 bar | one bead fires; ten in a row | |
| [ ] | record | bar #12222253 | a fanfare of four notes | |
| [ ] | parachute | hiss thump crack | cloth fills | |
| [ ] | bullseye | boom bar hiss | into the flower | |
| [ ] | thunder | crack rumble | close, for a second | |

## Small answers (ready; the lanes call them as they come to it)

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | tally / fanfare | bar hiss / bar hiss | a line of the result slaps in / every star of the course | the fanfare smaller than `record` |
| [ ] | aim / near | bar sine / sine bar | the ring closes, four ticks up / almost, in two notes | aim helps the thumb? |
| [ ] | nope | bar | not now: a hollow knock, twice | friendly |
| [ ] | rule / blip / weather | sine hiss / bar sine / hiss sine bar | the sky has a rule now / many gates in a row / the egg drinks a cloud | |
| [ ] | rewind | sine hiss bar | taken back, nothing lost | |
| [ ] | sniff | hiss | a nose the size of a door | |
| [ ] | honk / flap | nose / hiss | geese / wings, or giant underpants | |
| [ ] | moo / sweep | horn / hiss sine | a cow passes / a windmill sail as big as a house | a cow, or a ship? |
| [ ] | ding / sizzle | sine / hiss | the oven is ready / hot moon | |
| [ ] | chuff / clank | hiss pipe / crack sine thump | a small steam engine / a claw of tin | |

## The tricks

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | trick.bolt | crack sine hiss | a zap | |
| [ ] | trick.updraft | hiss sine | wind from below | |
| [ ] | trick.copy | vowel bar | "mee-mee" | |
| [ ] | trick.comet | hiss boom bar | fire past the ear | |
| [ ] | trick.bubble | sine #17208204604 | two bubbles | |
| [ ] | trick.float | sine | three notes that let go of the ground | |
| [ ] | trick.blackhole | sine rumble | everything is sucked down | |
| [ ] | trick.slam | boom crack thump | the heaviest one | |
| [ ] | trick.lasso | hiss crack #15675062723 | twirl, twirl, snap | |
| [ ] | trick.cloud | sine hiss | a sigh | |
| [ ] | trick.bloom | bar hiss | flowers open, up and back | |
| [ ] | trick.echo | bar sine | one note three times | in time with the band |
| [ ] | duet | bar | two pets, two pairs of notes | |

## Eggs

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | wobble | bar thump | somebody knocks inside | |
| [ ] | crack | crack thump #9120826936 | a shell breaks | the id is long: does it end in time? |
| [ ] | charge | sine hiss crack | light gathers | |
| [ ] | hatch | crack hiss bar | out, and three notes | |
| [ ] | breath | sine hiss | the room holds its breath | |
| [ ] | rare | bar hiss | five notes up, the fourth one aches | |
| [ ] | legendary | boom bar hiss #12222253 | after a second of silence, everything | |

## Pets

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | eat / gulp / grow | crack thump and her voice / sine thump / sine thump, sometimes her voice | crunch / down it goes / the belly swells | hold Feed for ten seconds |
| [ ] | burp | vowel vowel sine | the end of a good meal; a giant's goes over the whole meadow | hold Feed for ten seconds |
| [ ] | evolve | boom crack bar hiss | bursts out of the light | |
| [ ] | step.light / step.heavy / step.giant | thump / thump boom / boom thump hiss | paws / a cow / an earthquake | walk beside her: too much after a minute? |
| [ ] | squeak / asks / proud | her voice | a word of joy / a question that goes up / a small fanfare | is it speech, or a ringtone? |
| [ ] | purr / snore | her voice | a warm motor / a big one asleep | a dozen asleep at once |
| [ ] | yawn / sneeze / cheer | her voice | | funny? |
| [ ] | giggle / surprised / effort / sad | her voice | hihihi / oh! / hnng / a second of pity, no longer | is `sad` too sad? |
| [ ] | heart | bar | two soft notes | |

## Things

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | clink / clunk / ratchet | see Sounds.luau / thump bar crack / crack bar | glasses / wood takes hold / one tooth further | |
| [ ] | slide / roll / spin / flick | sine hiss / bar thump / sine crack / crack sine | whee! / a cup rolls off / a lid like a coin / it flies off | |
| [ ] | poof / gust / deflate | hiss sine / hiss / hiss nose | smoke / wind in cloth / air goes out, squeaking at the end | |
| [ ] | unwrap / alarm / plink | hiss bar / sine / bar | a present / a clock with two bells / one star on the heap | the alarm must not hurt |
| [ ] | pop / bubble | sine crack #15675055424 / sine, sine or #17208204604 | | |
| [ ] | splash / splat | splash #12222054 / hiss thump #12222152 | water / jelly on a wall | |
| [ ] | rip | hiss | a seam goes, three stitches | |
| [ ] | shatter | crack hiss bar #12222005 | glass that does not hurt | |
| [ ] | bell | bar #16480570779 | the gate bell | |
| [ ] | wood / rustle / bounce | thump bar / hiss / sine #12222124 thump | knock / hay / rubber | |
| [ ] | birth | sine hiss bar | a pet leaves for the stars | two and a half seconds without music |
| [ ] | wind / rain / fire | wind / hiss / water, loops | | a seam in the loop? wind at pitch 0.7 to 1.4 |

## The voices

`voices.wav` (happy, 36 lines at four weights) and `voice_<line>.wav` (everything one line says).

- [ ] Do you know a line by its call after a day? No two have the same throat and tune, but that is counted, not heard.
- [ ] From squeak to hum: does the same pet stay the same pet when she grows from 20 kg to 100 t?
- [ ] On a phone: is a giant still there? Her deep tone is gone on a small speaker; a rough chest tone higher up stands in for it.
- [ ] Walk up to a giant: she whispers. Tender, or only soft?
- [ ] Do the vowel throats (budling, mochibun, mossbun, yetikit ...) still remind of "oof"?
- [ ] Two or three pets talk at once: a choir or a crowd?

## The air

`air.wav`: ranch at four hours, nine worlds, the top, three speeds of wind.

- [ ] Ranch in the morning (two birds, seldom a rooster), day (bees, a cuckoo), evening (crickets, frogs), night (an owl).
- [ ] Do the birds sound like birds? They are bent sine tones in the key of the song.
- [ ] jelly under water, clay in a canyon, plush in a drawer, foil a street away from the fair, painted wet trees, film a projector, fluff bells,
      moon a hum in the helmet, the top nearly nothing.
- [ ] The wind by speed: exciting, or tiring after ten flights? It hangs on the camera, so a cut must not blow.
- [ ] The reverb changes with the place: does the clay canyon make the drums muddy?

## The band

Each `build/listen/<song>.wav` is home, roll, climb, fever, top, dive, landing in a row; the picture beside it shows every bar. `takes_toon.wav` is the same
song in eight launches. Then ask: can you hum the tune afterwards?

| | song | key | should be | listen for |
|---|---|---|---|---|
| [ ] | toon | C | a skipping song on a toy marimba | |
| [ ] | jelly | D | bubbles that bounce up and slip back | the bass that slides: seasick? |
| [ ] | clay | E minor | a mule on the rim, clip, clop | |
| [ ] | plush | A | a music box in a teddy | sleepy in fever? |
| [ ] | foil | C minor | a merry-go-round that found the disco | the organ: sharp? |
| [ ] | painted | F | a flute between wet trees | |
| [ ] | film | G | the piano under a silent film | the detuned twin: charming or wrong? |
| [ ] | fluff | B | sheep hum on a cloud | |
| [ ] | moon | C | single bells, a long way apart | the echo is part of the tune |

- [ ] World change on the bar line: no gap, no double beat, and the key goes up.
- [ ] `Hush({ roll = 0.3 })`, 0.6, 1, then `Stage.Moment("bang", workspace.CurrentCamera.CFrame.Position)`: does the bang feel like the first beat?
- [ ] Fever is only 2 to 3 dB louder than the climb, and an octave wider: does it lift you?
- [ ] Ten minutes on the ranch: is it still welcome?
- [ ] Twelve sounds at once (a giant landing in fever): does the picture of sound stay clear?
- [ ] Leave the window and come back: the music is on the grid.
