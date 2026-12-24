# Lane sound: running note

Newest last. A session that takes this lane over reads the tail first.

- 2026-12-23T09:31:59Z doing: songs, voices, sounds: reading
- 2026-12-24T04:25:08Z doing: sound: 48 own sounds for tricks and finales, then hero shows and dream worlds

## What exists (24 Dec 2026)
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
- The Sound rows in the awakening films that are still uncommitted go in with lane hero-fx's own commit (its word, 24 Dec): it changed the same files.
- In the first ten minutes nothing is too loud or too sharp (measured, `score sounds`; nobody has heard it by ear). `error` and `burp` were lost on a phone and are mended. Still low there: `gulp`, `nope`, `miss` (6 to 7 dB less), and `purr` and `snore`, which are throats (`throats.py`).
- encore and sixwings fail hero-fx's own rule on triangles in `hero_fx/tests/awakening`; not a matter of sound, told.

## Waiting on the owner
Waiting on the owner: monster-ranch-hear-every-new-sound (`choices/u_owner`: votes and words; "change" with words is a task)
