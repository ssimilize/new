# Work

A monster does what it was shown, also while you are away.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section work. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`. Numbers: `src/shared/Config.luau`, rules: `src/shared/Rules.luau`.

## What the player sees

- **Shown, not assigned:** ride a monster to a place, touch the picture over it: both do it once, it nods and goes on. Nobody opens a list.
- **Twelve places** (`Places.luau`: look, stroke, moving part). A kitten works on it, a horse beside it, a house behind it, a hill over it: 1, 2, 5, 12 an hour, and
  half again as much when the place fits its family's trick.
- **Everything is seen:** each place has a heap of five. Who needs flour runs to the heap of the mill and carries it on the head, a large one has it thrown. Full:
  it lies down beside the heap. What it needs is missing: it sits and looks. All that strike are one rhythm on the beat of the song (`Stage.Works`).
- **Chains:** garden + mill to oven to treats (with both twice as many), fetching to press to blocks, fetching to tub to dyes. Dynamo, rain and copier work through
  their neighbours: where a place stands is the plan.
- **Collecting is walking up to a heap:** everything that is ready comes along, from all places at once. Bales stay while a press or tub needs them.

## Decided here

- Whoever walks in the team pauses at its place and goes on while the player is away.
- New places are bought on the hammer shelf: 150 stars for each that stands already.
- The same speed there and away until the store is full. Nothing spoils, nobody is hungry, and coming late costs nothing.

## Checks

`lune run scripts/test -- work`; pictures: `python tools/shot.py work/places --strip 2 --size 1136x640`.
