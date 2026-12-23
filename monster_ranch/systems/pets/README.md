# Pets

The player pours stars into pets and watches kilograms turn into a bigger body, a new form and a stronger trick.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

One jar of stars at the edge of the screen and up to 36 pets, one of each line, on the own ranch. Hold a thumb on a pet or
on the big Feed button: stars pour into her, she chews, swells, bursts into her next form. A tap on a pet offers
Jump, Fly along, Stay home, Swap bowls (and Star Birth, later), her name and her coats.

## Rules

| Rule | Numbers |
|---|---|
| Weight | `Laws.kg(eaten, rank)`; form and trick strength `Laws.form(kg)`: 100 kg, 1 t, 10 t; body `Laws.bodyStuds(kg)` |
| One pet a line | an egg with a known line is a twin |
| Family rank | 0 to 5, at 1, 3, 7, 15, 31 twins. More twins are counted, the rank stays 5 |
| Shine of a pet | `Lines.Rarities[rarity].share` percent x (1 + family rank). Shine of a team is the sum: nine plain commons 0.18, nine legendaries of family rank 5 16.2 |
| Pouring | the jar empties in 3 s of holding: `share = min(1, held / 3)` of what was in it at the touch, at least 1 star a call |
| Swap | trades `eaten` and `rank`, nothing else. Free, always, also in the air: a running launch has its own copy of the kilograms |
| Team | 1 to 6 jump in their order, 0 to 3 fly along; how many is asked from `RegisterPlaces` and `RegisterSeats`. A pet is in the team once. The first pet of a save takes the first place by herself; nobody else is placed without a tap |
| Evolution show | 6 s the first time this pet shows a form (`form > shown`), 2 s after that |
| Gifts | hearts 3, 8, 15, 30 open gift 1 to 4: scarf, hat, pose, second pose. A new one is put on at once; hearts are never spent |
| Coats | any coat she has; a new one is put on at once. A pet with a star rank may also wear the star coat (`starbirth` adds it) |
| Names | 1 to 24 bytes, filtered with `ctx.Services.Text.Filter`; refused politely when the filter fails. Others only ever see the filtered name |

Stars are whole numbers, `math.floor` on the way in, 1e300 at most. `why` in `AddStars` and `TakeStars` goes to the analytics: `flight`, `pile`,
`wish`, `help`, `place`, `seat`, `opening`.

## API (server)

```lua
type Pet = { eaten: number, rank: number, twins: number, coats: { string }, worn: string | false,
	name: string | false, hearts: number, gift: number, shown: number }
type Welcome = { new: boolean, twins: number, family: number, up: boolean, newCoat: boolean }

Pets:Stars(player): number
Pets:AddStars(player, amount: number, why: string): number        -- what was added
Pets:TakeStars(player, amount: number, why: string): boolean      -- all of it or nothing
Pets:Has(player, line: string): boolean
Pets:Get(player, line: string): Pet?                              -- read only
Pets:Lines(player): { string }                                    -- in the order of content/Lines
Pets:Kg(player, line: string): number                             -- 0 for a pet that is not here
Pets:Form(player, line: string): number
Pets:Heaviest(player): (string?, number)                          -- line, kg
Pets:Team(player): { jump: { string }, fly: { string } }          -- a copy
Pets:Shine(player, lines: { string }): number                     -- 0.18 = 18% more
Pets:Coats(player): number                                        -- coats on all pets, for the book and the pot
Pets:Welcome(player, line: string, coat: string?): Welcome        -- an egg opened; only eggs calls it
Pets:AddHearts(player, line: string, count: number): number       -- her hearts now
Pets:StarBirth(player, line: string): number                      -- eaten 0, rank + 1; only starbirth calls it
Pets:RegisterPlaces(name, fn: (player) -> number)                 -- places above the first
Pets:RegisterSeats(name, fn: (player) -> number)                  -- usable crew seats

local welcome = ctx:GetSystem("Pets"):Welcome(player, "budling", "thunder")
```

Every change marks only its own path dirty (`Dirty(player, "pets", line)`), then publishes `Changed { what }` once.

## Files

| File | Pure | Holds |
|---|---|---|
| `src/shared/Config.luau` | yes | pour seconds, family steps, gift steps |
| `src/shared/Rules.luau` | yes | `family(twins)`, `shine(line, twins)`, `teamShine`, `pour(jar, held)`, `gift(hearts)`, `checkTeam(team, owned, places, seats)`, `suggest(pets, team)`: whom the Feed button means (lightest jumper; the first pet always) |
| `src/shared/Text.luau` | yes | Spanish, Portuguese |
| `src/server/init.luau` | no | save, actions, API |
| `src/client/init.luau` | no | bodies of the own pets, jar, Feed button, pouring |
| `src/client/World/Herd.luau` | no | the bodies: place, walk, look, lend and take back |
| `src/client/Screens/PetCard.luau` | no | the card of one pet |

## For the client builder

- **Touch.** Hold on a pet or on Feed (bottom right, beside Jump, both under the right thumb). A short tap on a pet
  opens her card near her body: big buttons in one column. Swap bowls: tap, then tap the other pet; both ruler flags show first.
- **Pouring is predicted.** From the first frame stars leave the jar, kilograms climb by `Rules.pour`, the ruler moves. Every
  0.25 s, and on release, send what was poured since the last answer; keep one call in the air at a time. Correct
  quietly to the answer. An evolution breaks the pour for the show, the thumb may stay down.
- **Client API** (`ctx:Get("Pets")`): `Team()`, `Kg(line)` with the predicted value, `Borrow(line, who) -> body`, `GiveBack(line)`,
  `SetHome(cframe, size)` (ranch), `HidePet(line)` until `Eggs.Hatched`. A lent body is never moved by the herd.
- **Cues** `PourStarted`, `Poured`, `PourEnded`, `Evolved`, `Swapped`, `TeamShown`, `Reacted`: camera leans in while pouring, one
  chew sound a star group with rising pitch, a drum at each doubling.
- **Needed from the kit**: a jar that shows a very large number shortly (1.2M), a hold button with a filling edge, a card that points at
  a thing in the world, a text field. From the bodies: a pet by line, form, coat, gift, kg and star rank that can swell smoothly; eat,
  chew, burst into the next form, swap with another, look at the player; a light copy; a hit area of at least 44 px for newborns.
- Screens: `PetCard`. Jar and Feed button always stand there, except in the air.

## Tests to write

Rules: weight table of the design; family steps; shine 18% and 1,620%; pour never gives more than the jar; suggestion.
Server:
- feeding takes from the jar exactly what the pet eats; more than the jar holds, 0 stars and a line that is not here change nothing
- fed kilograms pass 100 kg: `Grown` once, `shown` moves; a swap that lifts a newborn to Mega publishes `Grown` for both
- swap twice is the start again; the sum of all `eaten x 4^rank` never changes; ranks move with the bowl, names, coats, hearts do not
- a pet twice in the team, jumping and flying, too many for the places, not owned: refused, team as before
- a seat provider that goes to 0 (error in it) leaves the saved team alone
- `Welcome` new, twin, rank steps at 1, 3, 7, 15, 31, coat twice counts once; the first pet takes the first place
- `TakeStars` with too little takes nothing; `AddStars` with a fraction, NaN or a negative number adds nothing wrong
- a name the filter refuses is not saved; private data of others never leaves
- a save with 36 pets loads, an unknown line in it is kept and not drawn
Client: hold Feed for 1 s with a slow server: kilograms climb in the first frame, end at the server's number; card buttons fit 568 x 320;
gamepad and reduced motion; every text in three languages.
