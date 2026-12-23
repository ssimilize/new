# Band

Every pet is an instrument. On the plaza stands a stage in front of a sunflower that sings along; up to eight pets play the songs of
the nine worlds on it, one thumb conducts, friends add theirs, and what was recorded is played at home, where everybody dances.

- **Eight places are the eight parts of a song** (tune, second, choir, sparkle, chords, bass, drum, rattles). A pet has a part she likes
  best, plays any other just as gladly, and always sounds like herself: a rock beats the tom, an owl plays the flute, a toad the tuba.
- **Conducting.** Slide up and down: from a lullaby to a storm. Tap on the beat: everybody hops; eight in a row and the stage blooms.
  A tap beside the beat is a funny wobble, nothing is lost.
- **Recording.** Eight bars from the next bar line on. The conductor's ranch plays them at once; whoever had a pet on the stage may keep
  them too. Neighbours hear a ranch when they come close.
- **Songs** are learned by reaching their world.

## Files

| File | |
|---|---|
| `src/shared/Config.luau` | every number; `LINES`: which part, instrument and drum each of the 36 lines has; `NAMES` for the interface |
| `src/shared/Rules.luau` | who sits where and who makes room, a recording as 64 letters, how close to the beat |
| `src/shared/Spots.luau` | the stage on the plaza, its places, how tall a musician is |
| `src/shared/Kit.luau` | stage, sunflower, stick, notes, eight things to play |
| `src/shared/Cast.luau` | players and pets for scenes and specs; the game never loads it |
| `src/server/init.luau` | seats, song, stick, recordings |
| `src/client/Player.luau` | the guest of `Stage.Band` (`Band:Guest`): the same songs, only the parts that are taken, each as its pet sounds |
| `src/client/Show.luau`, `Notes.luau` | who stands on the stage, bounces with her own notes, notes that hop out |
| `src/client/Lead.luau` | conducting and recording |
| `src/client/init.luau` | what is to be heard where; dancing at home |
| `src/client/Hud.luau`, `Screens/Stage.luau` | the button near the stage, the conductor's tools, the screen with three ears |

## State

- `profile.Band`: `tape = false | { song, seats = { [part] = { line, kg } }, way }`, `on`, `bands`.
- `global.Band`: `seats[part] = { user, name, line, kg }`, `song`, `stick = false | { user, name }`, `energy` 0 to 10.
- `global.Ranch.plots.p<n>.band`: the recording of that ranch while it is switched on.

## Decisions

- **Sound is made on each phone alone.** The song, the seats and the energy are shared, the beat is each phone's own: nobody hears
  somebody else's loudspeaker, so nothing has to be in time across the network, and everything is exactly on the beat for everybody.
- **A full stage makes room by itself**: whoever has the most pets on it gives one place to a friend who has fewer. Nobody loses their
  only one, and nobody can wish somebody else away.
- **The stick is free again** after 25 seconds without a move. While somebody holds it, they choose the song.
- **No stars, no hearts, no rank.** It is worth the fun, so there is nothing to cheat for.
- **A big moment wins.** A hush, a drop or a bang of the song (a launch, an evolution) sends the band away; it comes back three seconds later.
- A recording holds the seats the server knows; only the 64 letters of the thumb come from a phone, and only after eight real bars.

## See and test it

```sh
lune run scripts/test -- band/
python tools/shot.py band/band_stage --strip 4 --size 1136x640
python tools/shot.py band/band_screens --strip 2 --size 568x320 --scale 2
```

Only ears can judge how the mixtures sound: eight times 36 voices on nine songs were never listened to. The loudness of every instrument
is measured by lane `sound`; a low instrument on the tune, or a high one on the bass, plays the notes as written.
