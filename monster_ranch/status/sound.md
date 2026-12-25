# Lane sound: running note

Newest last. A session that takes this lane over reads the tail first.

- 2026-12-23T09:31:59Z doing: songs, voices, sounds: reading
- 2026-12-24T04:25:08Z doing: sound: 48 own sounds for tricks and finales, then hero shows and dream worlds

## The open world (24 Dec 2026, this is the present state)
1. **The owner has heard sixteen sounds (25 Dec, 00:47Z) and keeps them all:** 8 s of the songs of toon plush jelly clay foil painted film fluff, the growls of staticat jellow pebblet in four sizes, a Hill that wakes, a fight in Toon, the nights of Toon Plush Jelly. Do not rework these without a reason from the owner. **No human ear has heard the rest.** It is measured: loudness, length, spectrum, what a phone speaker loses, how far two sounds are apart.
2. Bodies are heard: `size`, `step`, `drop` (four sizes x nine stuffs), `clash`, `lights`, `ring.*`, `hold.*` in `Stage/Sizes.luau`; the light itself (`light`, `light.pour|fly|lies`), `heart.fly` and the giant under the home in `Golden.luau`; growls of all 36 families in four octaves in `Voices.luau`.
3. Powers (twelve, four bodies), Hills (`hill.gong`: far away late, soft, dull), `call` (chords of the nine lands), minute one (`shape.out`, `shape.lit`, `light.catch`, `shloop`), `topple`, `home.*`, `work` in `Stage/Wilds.luau`. In the ring the twelve powers have sounds of their own: `ring.power`, `ring.ready` in `Duels.luau`; a film with them: `labs/heard`.
   Every day (`Days.luau`: crumbs, off and on, the jump, morning, trick learnt, nightcap, dizzy, stitch, egg, bow, flags, paw), pokes and clouds (`Touches.luau`), ten laws of the weather in one bar each (`Weathers.luau`, `law.<coat>`). Loudness set and measured (24 Dec).
4. Fight music `Stage/Ring.luau` (`Band:Ring`): the bar line falls on every clash at 2.4 / 2.2 / 2.0 / 1.8 s, also when the net tells it 20 to 90 ms late. Toon, Plush, Jelly and Moon are measured.
5. `Stage.Listen({ body, dream })`: the song of the land on the ground (`Land.luau`, 16 s, then 24 to 60 s of rest), the air for these ears and at night (`Rooms.luau`; Toon, Plush, Jelly have one for each of the four bodies), in dreams the tune played wrong. `Stage.LandBeat()` is one clock for everybody in the land; the music on the ground drifts to its bar lines.
6. `Stage.Works:Set`: all workplaces are one rhythm. Direction: whatever has `at` comes from left, right or behind (`Audio.luau`); **never run in the real engine**, only its class list and documents were checked.
7. Chords of toon, painted, film, fluff and moon are decided here (`CHORDS`): the land pages name none. When a page gets one, change that table.
8. Check: `score sizes|growls|wilds|ring|ground|ears|works|ten` and `jokes.py`; loudness in `SizesShelf.luau` is written by `jokes.py --shelf`. Specs: `StageSizes`, `StageMusic`.
9. Page for the owner: `score ten`, then `python audio/studio/open.py` -> `build/listen/open`. The lead sends it.
10. Callers: hills, home, mount, ring, hold and chain play the sounds, story those of minute one, ring the fight music, jelly the clock of the land; `Stage.Listen` see `grep`: without it nobody hears the music of the ground.

## Where it stands (25 Dec, 05:35Z)
- Songs of Toon, Plush, Jelly on the ground: before, two phrases in turn, 7 or 8 times each in ten minutes; now eight; one comes back after about five, and never before 3.5; in a yard six, never before 2.6 (`labs/tenminutes`). The night was 1.5 to 2.7 dB softer than the day and brighter; now every one of the eight phrases is softer than the same one by day: Toon 4.2 to 7.6 dB (mean 6.3), Plush 6.1 to 6.8 (6.4), Jelly 4.0 to 6.9 (5.6); on a phone the mean is 4.9 to 6.3, the least 2.8 (Jelly, second phrase). Four of eight are still brighter than by day: the music box itself. The owner has kept the nights: leave them. Fights: eight beginnings, the great lift only when it is hot or in every fourth bar.
- `Stage.AtHome(true/false)`: the quiet pages of the song in a yard, 3.1 to 4.1 dB softer than outside, by night 5 to 6 more. Lane home calls it (`systems/home/src/client/init.luau`).
- StageMusic 26 of 26. It was red because new sounds were missing on `tools/listen.md`, and out of time on an overloaded PC (90 s when it gets its turn).
- StageSizes 16 of 16 (25 Dec, 01:57Z), with eight different beginnings of a fight.
- 263 sounds of `wilds` have their loudness (each within 1.5 dB), none shrill, none lost on a phone. Four have a voice at its limit: poke/3/paint, ring.power/float, ring.stuff/ink, ring.stuff/paint.
- Film with sound: `build/heard/powers.mp4` (27 s, twelve powers and the light; needs no Studio). Page for the owner's ears: `build/listen/hear` (`audio/studio/hear.py`, 16 sounds, 2 min 15 s, one question): sent and answered. Later pages in the same way.
- What a machine cannot judge: whether a tune is pretty, stays in the head, or gets on one's nerves; whether the night feels like night.
- Rendered to listen to: `build/listen/ground_<land>.wav` and `ring_<land>.wav` for the three lands (`build/` is not in git; score and render make them again, one land at a time: five at once take 9 GB).

## The old game: what exists (24 Dec 2026)
- 48 own sounds: `trick.<line>` (36) and `finale.<name>` (12) in `core/client/Stage/Jokes.luau`; the flight's Tricks and Duets play them. Helpers in `Phrase.luau`.
- Awakenings: `rise.<id>` one second before BORN, `awake.<id>` at BORN, in `Awakes.luau`; the films in `systems/hero_fx/src/shared/Wear/awakening` play them.
- Dream songs: `Songs/{shrine,kaiju,neon,comic,temple,halls,castle,toys,sugar}.luau`, each with its room and calls in `Rooms.luau`. The band finds a dream's own song by its id; `song =` in `content/Dreams.luau` only counts while there is none.
- `pick`, `lock`, `click`: small sounds that were called for and did not exist. `audio/CALLS.md` lists every call.

## How to go on
- A new awakening from lane hero-fx: two recipes in Awakes.luau, `score awakes`, `jokes.py awakes --shelf`, two rows in `tools/listen.md`, the film's Sound rows, StageMusic. At most 8 voices, in key.
- A new dream: a song (key 3 to 6), its room, its id in score.luau DREAMS, judge.py SONGS, level.py WANTED; `level.py <id>` sets the loudness.
- After any change: `python audio/studio/page.py`, then publish with the command in its header (the votes stay).

## Open
- The page in Pagebox is v1 (73 sounds). `build/listen/page` holds more by now (sugar, and the awakenings of the cheese moon, yellow rooms, comic page, museum, patchwork). Publish it with the command in page.py's header after the owner's Send, not before: he has it open.
- In the first ten minutes nothing is too loud or too sharp (measured, `score sounds`; nobody has heard it by ear). `error` and `burp` were lost on a phone and are mended. Still low there: `gulp`, `nope`, `miss` (6 to 7 dB less), and `purr` and `snore`, which are throats (`throats.py`).
- encore and sixwings fail hero-fx's own rule on triangles in `hero_fx/tests/awakening`; not a matter of sound, told.

## Waiting on the owner
Waiting on the owner: monster-ranch-hear-every-new-sound (`choices/u_owner`: votes and words; "change" with words is a task)
- 2026-12-24T15:13:18Z doing: sound: size, steps, clash, lights, growls, fight music are in Stage (README 'One hears how big it is'); next: powers in four bodies, gong, lands
