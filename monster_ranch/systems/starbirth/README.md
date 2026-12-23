# Star Birth

A pet that weighs a hundred tonnes leaves for the stars, thrown by her friends, and comes back as a newborn who grows four times as
fast. The rules of the design: `design/fathom/systems.json`. Schemas: `src/shared/Contract.luau`. The server half is built; the client
half comes next.

## What the player sees

The giant stands on the light end. The others run up the ramp, the heaviest last, the player taps their landings as always. She is
flung into the night and becomes a constellation that stays over the ranch for good, for everybody to see. A star egg falls back:
the same pet, 20 kg again. Before the button is pressed it shows the dip and the way back.

## Rules

| Rule | Numbers |
|---|---|
| Ready | she jumps in the team, weighs `Laws.starReadyKg(rank)` = 100 t x 16^rank, and the other jumpers together weigh as much as she does |
| Who lifts her | the other jumpers of the own team, the lightest first; as heavy as each other: in the team's order. No crew, no guest |
| Price | her weight. Because the others weigh as much, that is half of the team's weight at most |
| Gain | rank + 1: every star she eats counts 4 times as much per rank. Back at her old weight after a quarter of the stars |
| Stays | name, family, coats, hearts, her place in the team, all open worlds and bought places |
| Constellation | belongs to the line that flew: one star for each birth of hers. `slot` (1, 2, 3 ...) is given with the first one and never changes |
| Taps | colour the show, nothing else. No taps 5 s after the last landing (`Config.GRACE`): she is born without them, all Good |
| Leaving, a crash before the end | nothing has happened, she is as heavy as before |

## The course of a birth

| # | Client | Message | Server |
|---|---|---|---|
| 1 | Button; the show begins at once from `session.Flight.next`, `Rules.jumpers` and `Seesaw.Rules.timetable` | `Starbirth.Begin { id, line }` | checks, `Seesaw:Launch { by = "birth", flight = false }`, `Begun` to all |
| 2 | Taps the landings | `Seesaw.Taps { id, taps }` with the `id` of the Show, at the last landing | grades; in the same step weight, rank, constellation, a save, `Born` to all |
| 3 | Flung away, constellation, star egg, newborn | | |

- `Begin` with the same `id` again gives the same Show; once it is over the Show has `born` (the Born payload) or `off` (why) in it. So
  a lost answer or a lost event costs one more question.
- `Born` can come up to 5 s after the last landing (silent phone). Taps sent too early are Good, and `Born` comes at once: a neighbour's
  phone finishes its own show before it plays the end.
- Three things can end it without a birth: the player leaves (`Off "left"`), the server stops, or her bowl was swapped for a lighter one or
  one of another rank while she stood there (`Off "bowl"`).

### Payloads

```lua
type Show = {
	user: number, plot: number?,          -- whose birth; plot 1 to 8, nil without a ranch
	id: number, seed: number, by: "birth",-- a Launch of the seesaw, as Seesaw:Launch on the client takes it
	jumpers: { { line: string, fall: number, kg: number } }, crew: {},
	ruler: number,                        -- 50 m x others / her: 50 and more
	last: number,                         -- seconds from the button to the last landing
	line: string, kg: number, rank: number, -- she, as she stands on the light end: the old rank
	name: string | false, coat: string | false, gift: number,
	born: Born?, off: string?,            -- only in a repeated answer
}
type Born = {
	user: number, id: number, line: string, name: string | false,
	rank: number,                         -- the new one
	kg: number,                           -- what she weighed
	stars: number, slot: number,          -- of her constellation, the new star counted
	births: number,                       -- all births of this ranch
	grades: { number }, beat: number, full: boolean,
}
-- Off = { user: number, id: number, why: "left" | "bowl" }
```

`Begin` answers `{ refused = id }` when it cannot be: `unknown` (she does not live here), `not_jumping`, `too_light`, `others_light`, `flying`,
`busy` (a launch is running). These are ids for the client's own sentences; a refusal spends no flight.

## What is saved and what others see

- `profile.Starbirth = { births = 0, sky = { [line] = { stars, slot } } }`, to the owner. Version 1: there is no older shape, so no `Migrate` yet.
- `global.Ranch.plots.p<n>.constellations = { [line] = { stars, slot } }`, to everybody, late joiners included; nil without any. It goes through
  `Ranch:RegisterVisitorView`, so it stands beside name and pets of that plot, comes at most 3 s after the birth, and leaves with the player.
  Her name for a label: `plots.p<n>.pets[line].name`.

## API (server)

```lua
Starbirth:Constellations(player): { [string]: { stars: number, slot: number } } -- a copy
Starbirth:Births(player): number
Starbirth:Running(player): string?                 -- the line that is leaving now
Starbirth:Preview(player, line): Preview?          -- what the button shows; nil for a pet that does not jump

local sky = ctx:GetSystem("Starbirth"):Constellations(player)
```

Topic `Starbirth.Born` with the Born payload, after everything is written.

## What the button shows

`Rules.preview(team, line, purse?)`, with `team` = the jumpers as `{ line, kg, rank }` and `purse = { flight?, jar?, crew? }` (`profile.Flight.last`,
`profile.Pets.jar`, `#team.fly`):

```lua
{ ready, reason?, missing = { her, others }, kg, others, before, after, share, metres = { before, after },
	rank, times, nextKg, back = { stars, flights?, seconds? } }
```

`missing` holds both numbers, whatever the reason: 0 is enough. The others are measured at the weight she will have when she is ready.
`back` answers "when does she weigh this much again", and it assumes:

- she gets the whole jar at once and every star of every flight; nobody else is fed, and no pile, wish, wind or twin comes to help;
- a flight pays as the last one did (`profile.Flight.last`), less by as much as a star is worth less at the height the lighter team reaches,
  and more again with every meal. Rings, Fever and the tricks of a smaller crew pet are not looked at;
- a flight is 55 s, the design's cycle with feeding. Without a flight yet there are only the stars; it stops at 200 flights.

At the first birth (100 t, the others 120 t) with 225,000 stars a flight that is 19 flights, 17 minutes: the design's "10 to 20 minutes".

## Decided here

| Question | Decision | Rejected, and why |
|---|---|---|
| A guest pet on the ramp | does not jump | She weighs as much as the heaviest, so a lone giant could always leave, and would cost the whole weight |
| Bowls swapped while she stands there | her bowl must have the same rank and at least as many stars at the end, else nothing happens | Paying anyway: an empty bowl would get a rank, and the full one would still be there |
| Stars fed to her on the plank | go back into the jar | Lost with her weight: the game never takes a meal |
| A pet of the crew that is ready | has to jump first | The team would lose none of its weight, but the light end is for one who can lift |
| No taps | own clock, 5 s | The seesaw forgets a launch after 10 s without calling `done`; the birth would be gone |
| Where others read it | the ranch's plot | A root of its own: a second list to tidy up, without the names |

The star coat of a rank is not a coat in the save: the bodies draw it from `pets[line].rank`. The rank rides in the bowl, so after a swap the look goes
with it; `constellations[line].stars` is what stays with her.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Contract.luau` | yes | action, events, topic |
| `src/shared/Config.luau` | yes | grace, cycle |
| `src/shared/Rules.luau` | yes | `jumpers(team, line)`, `preview(team, line, purse)`, `back(kg, others, rank, purse)` |
| `src/server/init.luau` | no | the birth, the constellations |

## Tests

`rules.spec`: ready on the edge for ten ranks, both reasons, never more than half, order of the jumpers, the way back.
`server.spec`: the happy way with the real pets, flight, seesaw and ranch; no taps, forged and late ones; every refusal; two requests at once and one twice;
swapping before, during and after; feeding on the plank; leaving; a save in the middle of the step, a crash after it, an old save; neighbour and late
joiner; a second birth; ten births without growth; without a ranch.
