# Story

The first minute, nine footprints, the hearts of the lands, Baron Most.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section story. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`. Every place, time and number: `src/shared/Config.luau`.

## What the player sees

- **Minute one** (`client/Minute`): she rides a friend as tall as a hill and steers from the third second; what is in the way flies aside. A thief
  with a vacuum cleaner on his back sucks the hill small in three pops. A kitten sneezes in her hands. One light, and she has a horse.
  The way of the ride is `shared/Ride`, pure and tested; who does nothing gets there as well, who knows it already holds Skip.
- **The bridge**: somebody large sits on it. A written fight that cannot be lost, then it comes along, whatever the ring or the hands answer.
- **Nobody is told where to go.** When she stands for ten seconds the gold light on her shoulder flies a little way ahead and comes back
  (`client/Spark`). Where to is `shared/Pull`: the awake hill first, then the next thing of the evening, then whatever is near.
- **Hearts are flowers**: ten beds in ten colours on the back of the sleeping dog (`client/Bloom`), so one counts them from anywhere.
- **What the Baron did to a land**, one story each, and her own: the same mill is still small for the player beside her.
  - *Toon* (`server/Toon`, `client/Washing`): the biggest underpants of the world. Three ropes and one wind, then the lights back to the mill.
    Afterwards it strikes every third hour.
  - *Fluff* (`server/Fluff`, `client/Lambs`): twelve sheep as small as snowflakes in the fur of the cat. They have to be counted, and that is
    how everybody falls asleep. They jump again every evening at seven.
- **The first footprint** (`client/Print`): with eight hearts the lake is as smooth as glass, and somebody is in it who is not on the shore.
- **The eye** (`client/Eye`): the hill opens one eye, looks at her, and goes one step west.

## Decided here

- The story gives nothing itself. It counts what other systems tell it, and `Seen` is only for films.
- A land's story is a module with `Do`, `Step` and `Gone`, and one action `Do { id }` that goes to the land she stands in.
- A wrong body gets no answer: no red, no text. The prompt simply asks for the right one and changes her with the same tap.
- Nothing can be lost. Lambs she carries away are in the fur again; whoever gives up as the wind has its lights back.
- A film that takes her hands away lasts 6 seconds at most; that is only the eye.

## Checks

`story`, `toon`, `fluff`, `ride`, `pull` are rules alone; `film_*` is the first minute, `phone_*` the rest, both on the real client with a phone's screen.
Pictures: `preview/*.scene.luau`. The whole evening: `lune run scripts/evening -- --brief`.
