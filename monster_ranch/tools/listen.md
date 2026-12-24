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
| [ ] | error | #17208353912 vowel bar | a friendly "uh-uh" | never a scolding buzzer |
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

## Every pet's own trick (one joke each; `{ baby = true }` where a baby ends in another way)

`python audio/studio/jokes.py --wav` puts each into `build/listen/jokes/`.

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | trick.staticat | nose crack reed hiss | a balloon is rubbed, eek eek eek, bang, current; a baby only smokes | the squeak: funny or sharp? |
| [ ] | trick.budling | hiss thump sine | ah, ah, choo, and seeds sail away |  |
| [ ] | trick.inklet | wind horn | two strokes of a brush, then a Paris accordion for the moustache |  |
| [ ] | trick.cometkit | wind pipe boom sine | round and round, faster, bump, and dizzy |  |
| [ ] | trick.bubblin | horn sine crack hiss vowel | gum stretches in jerks and bursts; over a baby's whole face |  |
| [ ] | trick.jellow | hiss nose sine bar | three strokes of a bicycle pump; at a baby all of it goes out again |  |
| [ ] | trick.tempestray | reed bar crack rumble hiss sine | the cord of a lamp, click, a thunderstorm; on a baby it rains | thunder, or only noise? |
| [ ] | trick.gulperling | hiss sine vowel | spaghetti, the burp of the black hole, and a small one after it | funny, or only rude? |
| [ ] | trick.pebblet | rumble bar horn | bowling: roll and pins; a baby rolls into the gutter |  |
| [ ] | trick.mudpuff | wind sine reed bar nose hiss | the line flies, the reel turns, wah-waah: a boot; a baby loves it |  |
| [ ] | trick.castlet | hiss thump sine reed | sand, a pat on the bucket, a very small herald; at a baby it falls over |  |
| [ ] | trick.scarabit | reed sine thump hiss horn | a drum dance, a kick, the sun flies; a baby is rolled flat first |  |
| [ ] | trick.mochibun | hiss sine thump | snoring under a music box; a baby falls out of bed | heard at all beside the music? |
| [ ] | trick.pengling | reed wind vowel | aaaaaa into a fan |  |
| [ ] | trick.drizzlet | water sine vowel | a watering can, plip plip plip, each higher; a baby waters her own head |  |
| [ ] | trick.tinselkit | sine crack hiss bar | a music box, then the jack jumps out |  |
| [ ] | trick.nullkit | hiss pipe wind sine thump | scratch, scratch, a deep box, plop, there she is |  |
| [ ] | trick.lodebug | horn wind sine thump | a magnet hums, KLONK, the pan rings on | a pan, or a bell? |
| [ ] | trick.brassling | bar horn pipe | tick, tock, the tape runs down, a late cuckoo |  |
| [ ] | trick.lanternling | sine hiss wind | gulp, a kettle, FOOOSH |  |
| [ ] | trick.mossbun | vowel sine pipe | she presses, pop, a harp runs up |  |
| [ ] | trick.silklet | sine pipe reed bar | needles and a spinning wheel, then pulled tight; at a baby all knots | too busy? |
| [ ] | trick.prismite | sine | one white note goes in, many come out |  |
| [ ] | trick.aurowl | bar reed pipe hiss nose | beep, the light of a copier, hoo-hoo twice; at a baby paper jam |  |
| [ ] | trick.batterfly | sine nose reed | hel-LO, hel-lo, hel-lo | does one hear hello? |
| [ ] | trick.boolet | reed vowel sine nose | a door, a ghost, and her own teeth chatter |  |
| [ ] | trick.wyrmlet | sine crack thump horn | something falls, CLANG, and she unfolds | the clang: not too hard? |
| [ ] | trick.eclipsette | horn crack sine | two snaps and a bass that is far too cool |  |
| [ ] | trick.cindlet | hiss horn nose | three puffs, each higher, then up; a baby lets go of it |  |
| [ ] | trick.yetikit | hiss thump boom horn | a snowball grows, WUMP, brrrr |  |
| [ ] | trick.frostfly | pipe hiss sine crack | a merry tune freezes in the middle; tink, tonk, tink |  |
| [ ] | trick.floelet | sine | ting, tang, TONNNG, the lens comes nearer; blink, blink |  |
| [ ] | trick.gravitoad | sine reed | tongue out and in three times, rib-bit | a toad? |
| [ ] | trick.twinklet | hiss sine | a salt shaker full of stars, a sneeze, a glockenspiel falls down the stairs | is the shaker too sharp? |
| [ ] | trick.orbiton | horn hiss wind sine thump | a hula guitar, and off it flies; at a baby it spins on the floor like a coin |  |
| [ ] | trick.dawnling | hiss vowel | snip snip snip, a choir of paper; at a baby it tears |  |

## The twelve finales

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | finale.popcorn | crack hiss sine | it sizzles, one pops, two pop, all pop | does it pop like corn? |
| [ ] | finale.strike | rumble crack sine bar vowel | a ball as large as a moon, ten clouds fall, ohhh |  |
| [ ] | finale.bath | water nose splash sine | the tub fills, the duck speaks twice, splash |  |
| [ ] | finale.disco | reed hiss sine horn thump | four bars of 1977, piu piu | in time with the band? it does not try to be |
| [ ] | finale.cheese | sine bar crack nose | small feet, three two one, click, cheeese | is it a word? |
| [ ] | finale.burp | hiss sine rumble vowel reed | munch, gulp, and it comes back up as large as a galaxy | funny, or only rude? |
| [ ] | finale.boing | sine hiss reed thump | an anvil falls on a pillow; the pillow thinks about it; BOINGGG |  |
| [ ] | finale.catch | sine reed hiss horn | the reel screams, and out it comes with a fanfare |  |
| [ ] | finale.storm | vowel wind hiss crack rumble | a cool cloud hums, ah, AH, thunder | the loudest of the twelve: too much? |
| [ ] | finale.tornado | wind pipe bar horn | wind in circles with a boot in it, then flowers |  |
| [ ] | finale.candy | reed pipe vowel hiss crack | a machine, the organ of the fair, mmmh, krsch |  |
| [ ] | finale.sun | sine crack horn | the sun sings behind a wall, pop, now for everybody |  |

## The hero's awakenings (a rise of one second, then the hit)

`lune run audio/studio/score awakes && python audio/studio/jokes.py awakes --wav` puts each into `build/listen/awakes/`.

| | sound | source | should sound like | listen for |
|---|---|---|---|---|
| [ ] | rise.surge | hiss sine | Make a Wish: all kittens draw breath | |
| [ ] | awake.surge | hiss sine nose | FOOM, a birthday tune on bells, and a party horn | |
| [ ] | rise.shadowking | reed vowel | The King Wakes: the largest purr there is | |
| [ ] | awake.shadowking | sine horn vowel | a low bell, a slow king's step, and a crown that is too large | |
| [ ] | rise.cometunit | horn sine | All Systems Purr: it powers up, three lamps | |
| [ ] | awake.cometunit | bar rumble sine reed horn | three steps of a giant, CLANG, and a beep that says good morning | |
| [ ] | rise.sixwings | hiss vowel | Choir Practice: they draw breath, and two chords | |
| [ ] | awake.sixwings | vowel horn sine hiss | the third chord, and the sun is up | |
| [ ] | rise.paperwind | hiss pipe | Thousand Folds: paper that trembles | |
| [ ] | awake.paperwind | wind tom vowel pipe | one stroke of a wing as wide as a street, and a flute goes up with it | |
| [ ] | rise.dragonlord | hiss vowel | The Other Sock: a breath as deep as a cave | |
| [ ] | awake.dragonlord | hiss vowel nose | a wall of fire; and he is so happy that he squeaks | |
| [ ] | rise.foxlantern | sine wind | Road of Gates: the wood of a theatre | |
| [ ] | awake.foxlantern | sine bar reed vowel | two drums, a lute, and five tails | |
| [ ] | rise.encore | vowel hiss | One More Song: the whole hall, and then the dark | |
| [ ] | awake.encore | sine horn reed hiss | four strokes, and nobody stands still | |
| [ ] | rise.tinyterror | sine bar | Giant for a Moment: steps, nearer and nearer | |
| [ ] | awake.tinyterror | reed hiss nose | it roars, and the roar ends in a squeak, for it is a toy | |
| [ ] | rise.streamcat | nose vowel | Raid: they hum in the dark | |
| [ ] | awake.streamcat | nose sine horn tom | all cats of the world say it at once | |
| [ ] | rise.moonwitch | bar sine | Moon on a String: it shakes, and one hears the stars in it | |
| [ ] | awake.moonwitch | pipe sine vowel | it carries her up like a cradle, all its stars fall out, and it cannot stop giggling | |
| [ ] | rise.lanternmoth | sine | One Cut: nothing but one thin high note | |
| [ ] | awake.lanternmoth | hiss sine reed | shing; the night falls apart like paper, and behind it hangs a gong | |
| [ ] | rise.hatched | crack hiss | Knock Knock: crack. crack crack crack! | |
| [ ] | awake.hatched | crack hiss nose horn sine | the shell bursts, it is morning: BAWK! | |
| [ ] | rise.crosswind | wind sine | You Dropped This: the sea lifts its back | |
| [ ] | awake.crosswind | splash sine reed | a wave, the bell of the ship, and a shanty | |
| [ ] | rise.windup | bar nose | Wound Up: a spring that can hold no more | |
| [ ] | awake.windup | sine reed horn hiss | a merry-go-round goes off, one round of its waltz, and runs down | |
| [ ] | rise.toasted | bar reed | Golden Brown: the toaster rattles, and is still | |
| [ ] | awake.toasted | sine horn hiss | BOING through the roof, and the radio plays the good morning song | |
| [ ] | rise.firstcheese | sine vowel | One Small Bite: a theremin far out finds its note | |
| [ ] | awake.firstcheese | sine vowel nose | a waltz of the stars, a choir, and somebody as big as a planet snores | |
| [ ] | rise.yellowrooms | sine bar | This Way Out: the music of a lift, from a very small loudspeaker | |
| [ ] | awake.yellowrooms | sine horn reed hiss | ding, and the lift's little tune is a whole band | |
| [ ] | rise.comet | bar horn | Page One: a drum roll in an old cartoon | |
| [ ] | awake.comet | horn sine pipe hiss | the hero's fanfare, ta-ta-ta-taa, and a flute runs up the stairs | |
| [ ] | rise.laurel | vowel | After Closing Time: a temple choir sings the "ah, ah" of her sneeze | |
| [ ] | awake.laurel | vowel sine horn hiss | the choir stands solemnly in gold, and tips over into a party | |
| [ ] | rise.stitches | sine | Needs a Hug: a music box that has lost a tooth is wound up | |
| [ ] | awake.stitches | reed sine vowel | now it has all its notes, and something large and warm hums | |
| [ ] | rise.gemqueen | sine | Who Else: glass that hums higher and higher | |
| [ ] | awake.gemqueen | crack hiss sine vowel nose | it breaks, nine feathers open one after the other, and the duck is offended | |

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
| [ ] | burp | vowel vowel nose sine | the end of a good meal; a giant's goes over the whole meadow | hold Feed for ten seconds |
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
| [ ] | pick / lock / click | hiss sine / bar crack / crack hiss | a thing leaves the ground / a small padlock / a camera | |
| [ ] | unwrap / alarm / plink | hiss bar / sine / bar | a present / a clock with two bells / one star on the heap | the alarm must not hurt |
| [ ] | pop / bubble | sine crack #15675055424 / sine, sine or #17208204604 | | |
| [ ] | splash / splat | splash #12222054 / hiss thump #12222152 | water / jelly on a wall | |
| [ ] | rip | hiss | a seam goes, three stitches | |
| [ ] | shatter | crack hiss bar #12222005 | glass that does not hurt | |
| [ ] | bell | bar #16480570779 | the gate bell | |
| [ ] | wood / rustle / bounce | thump bar / hiss / sine #12222124 thump | knock / hay / rubber | |
| [ ] | birth | sine hiss bar | a pet leaves for the stars | two and a half seconds without music |
| [ ] | wind / rain / fire | wind / hiss / water, loops | | a seam in the loop? wind at pitch 0.7 to 1.4 |

## The open world

`build/score/sizes.*`, `growls`, `wilds` and `ring_<land>`; measured, never heard. Every one of them in four bodies where it says so.

| | name | with | should be | listen for |
|---|---|---|---|---|
| [ ] | size | body 0 to 3, was | a cork, then she is larger / a dry pf, smaller | four octaves, one family |
| [ ] | size.no | body | no light left: a rubber band that says no | it must not scold |
| [ ] | lights / light | count, was | a chord, fuller with every Big | tiring after the fiftieth? |
| [ ] | step / drop | body, stuff | nine stuffs under four feet; a kitten taps, a Hill is felt in the belly | is jelly jelly, is foil foil? |
| [ ] | clash | body, other | the ring: who wins is heard | does the kitten that tickles a Hill make you laugh? |
| [ ] | ring.pick / ring.swap / ring.bow | body | a choice laid down / one goes, one comes / before the fight | |
| [ ] | ring.star / ring.sit / ring.win / ring.lose | count | a star / down, not hurt / a fanfare of toys / "again?" | losing must not be sad |
| [ ] | hold.back / hold.keep | body | the Hold holds / she stays | |
| [ ] | power.bolt / power.updraft / power.copy / power.comet | body | snap and hum / a breath and up / the same twice / a whistle and a warm whump | |
| [ ] | power.bubble / power.float / power.blackhole / power.slam | body | bloops upwards / a chord without a beginning / backwards, then a burp / one blow, then the shelf rattles | |
| [ ] | power.lasso / power.cloud / power.bloom / power.echo | body | whirl, crack, creak / a low pad and drops / a harp, plops / ping, and the answer | the whirl: a fan? |
| [ ] | hill.gong | at | a mountain wakes; from far away late, soft and dull | the most important sound of the open world: goose bumps? |
| [ ] | hill.rise / hill.laugh / hill.pull | stuff, body, count | roots tear / ho ho ho / a ribbon tightens | |
| [ ] | hill.hollow / hill.sleep | at | a door as large as a church / down again, one breath, the birds come back | |
| [ ] | call | land, count, answer | three friends sing the chord of a land | can you tell the nine lands apart? |
| [ ] | shape.out / shape.lit | body, first | a silhouette goes out / glows again / glows for the first time | |
| [ ] | light.catch | | the last light jumps into the hand | |
| [ ] | shloop | body | the Baron's vacuum swallows a thing | |
| [ ] | light | count 1..12 | one light arrives; the ladder climbs; at 1, 3 and 8 it stays longer, a body is full | |
| [ ] | light.pour / light.fly | count, over | all of them in one: a run up the ladder and the chord that stays / a hand opens | eight: golden, or a slot machine? |
| [ ] | light.lies | at | a drop in the grass glints | after the tenth: still nice? |
| [ ] | heart.fly | count, over | two beats, a kiss that whistles, it lands | |
| [ ] | ring.power / ring.ready | power, slid | the twelve powers in the ring, with the hit / the beat before | name all twelve with closed eyes |
| [ ] | giant.look / giant.stand / giant.step / giant.breath | at | whoever lies under the home | the cups in the cupboard |
| [ ] | ring.stuff | stuff | what the stuff of a body does in the ring, nine of them | told apart from the powers? |
| [ ] | poke | stuff, body | a pen's cap, a wobble, a dent, a squeak, a crackle, a smack, a reel, nothing, a bell | |
| [ ] | cloud.pat / cloud.take / cloud.drop / cloud.drink / cloud.wring / cloud.front / cloud.meet / cloud.thanks | stuff, count | wool as large as a field; a glass filled from below, hic; wrung out; a wall runs past; thunder of wool; a heart goes up | |
| [ ] | law.golden / law.shadow / law.aurora / law.thunder / law.comet / law.candy / law.frost / law.ember / law.rainbow / law.prism | | one bar each | with closed eyes: which weather? |
| [ ] | crumb | stuff | nine tiny ones, three takes are a chord | after thirty of them? |
| [ ] | hop.off / hop.open / hop.flap / hop.down / hop.on / hop.catch | body, kind | off a kitten, a horse, a house, a hill; wings, cape, umbrella, leaf; on again; picked up at a gallop | |
| [ ] | morning / morning.tells / learnt / learnt.again | count | the sun is there; what happened; aha | |
| [ ] | cap.up / cap.wake / dizzy / stitch / egg.knock | studs, body, count | a yawn that becomes a whistle; awake; wobble and hic; a needle; knock knock, hello? | the whistle at every sunrise: still welcome? |
| [ ] | chain.bow / chain.flags / chain.paw | | a ribbon, small flags, a paw out of the sky | |
| [ ] | (air) | body | meadow, wool, lagoon for a kitten, a horse, a house, a hill, day and night (`score ears`) | |
| [ ] | topple | body, note 0..9 | bricks fall in a row: tink, tonk, TOCK, BOMM | |
| [ ] | home.place / home.pocket / work | body, place, count | set down / made small, into the pocket / one stroke of a workplace | |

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
