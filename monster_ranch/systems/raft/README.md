# Raft: Uncle Bob

A giant swims on his back through the Jelly Lagoon, hat over his eyes, and one lives on his belly for a while. The design is `design/wild/MORE.md` 4.

- **His way** (`shared/Course`, `Swim`): counted from rows of `global.Raft.legs`, the same on server and client. Nothing about where he is gets sent.
- **The ground on him** (`shared/Body`): one shape for feet and mesh. `Body.floor` limits every slope, so there is no step anywhere on him.
- **Near by** (`client/Near`, `Angler`, `Shore`, `Scenes`): loaded within 500 studs, gone a minute after 700. From afar only his four large pieces.
- **Server**: `init` steers and laughs, `Tail` fishes, `Shore` keeps the islets.

## Decided here

- He comes when `content/Opening` says so (row `raft`); the server asks twice a second, so nobody has to start it again on the day. Until then there is no way, no ground, no leaf and no islet, and the client draws nothing. Specs and pictures open the row for themselves.
- He goes there and back along a horseshoe and never crosses Medusa's bell; there and back takes about twelve minutes.
- Who is heavy draws him off his lane to her side, up to 16 studs, and less the nearer something is there. She cannot turn him across any more: he is 140 studs long, stood wedged between the islets for minutes and his body reached up to nine studs over their edge (measured; whether anybody sitting there was ever taken along was never tried).
- The tail goes in by itself after a second of standing still at his rim. A hop pulls it out. Missing costs nothing, the next one comes.
- Kitten: button, letter, fish. Horse: boot, teapot. House: the whale if none came in the last four minutes, else an armchair. Hill: the moon.
- What is caught lies round his navel until the game day is over, four at most.
- Everybody's steps on an islet count together. Whoever did one of them is paid when it is done.
- Stars, 130 for a minute of play, in full once a day of the land: an islet 43, a catch 65 (three times), the whale 130 for all on board, a laugh 22 (twice). Then a tenth.
- Nothing here comes to the whole server, only to whoever is there, so nothing is booked with `Hills:Claim`.
- The leaf at his toes belongs to nobody: whoever is beside it may size it. Its Big kind is the letter `b`.

## What it costs

Counted from the models (`build/raft_count.py`, not measured in the engine): he and his water 15,900 triangles in 23 pieces. On the worst day, with the islets in sight and the scenes of the two nearest, 31,700 in 43 pieces; with four of the largest catches round his navel 39,100. While the whale hangs on a line, for some seconds, it can be 42,700.

## Checks

`tests/course` (pure), `tests/crowd` (server, 1, 2 and 20 players, a leaver, a cheat), `tests/ride` (a minute aboard in four sizes), `tests/phone` (568x320).
`sh labs/raft/w.sh <spec> [seconds]` prints one of them in short. Pictures: `python tools/shot.py raft/bob`, `raft/night`, `raft/isles`.
