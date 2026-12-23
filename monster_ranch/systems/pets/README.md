# Pets

The player pours stars into pets and watches kilograms turn into a bigger body, a new form and a stronger trick.
The whole loop, message by message: `design/CORE_LOOP.md`. Schemas: `src/shared/Contract.luau`.

## What the player sees

One jar of stars and up to 36 pets, one of each line, on the own ranch: small ones in the meadow, the team near the
seesaw, giants behind the fence. They stroll, rest, play, greet, sneeze (a giant blows the small ones over) and ride on
each other's heads. Hold a thumb on a pet or on the big Feed button: stars fly into her mouth, she swells, bursts into
her next form. A tap opens her card, a stroke pats her.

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
| `src/shared/Kit.luau` | yes | recipes `toon/jar`, `toon/jar_heap`, `toon/jar_round`, `toon/jar_star` |
| `src/client/init.luau` | no | what is shown (store plus what is under way), the client API, HUD buttons, a finger on a pet, the one step |
| `src/client/Pour.luau` | yes | the ledger of stars under way: one call in the air, nothing twice, nothing lost |
| `src/client/Order.luau` | yes | changing a team by hand: `put`, `remove`, `best` (heaviest jump, keeps the crew) |
| `src/client/Spots.luau`, `Look.luau`, `Shot.luau` | yes | homes on the plot; outfit, trick icon and name; where the camera stands |
| `src/client/Herd.luau` | no | bodies: homes, ideas, lend and take back, visits, out of the egg, twins |
| `src/client/Jar.luau`, `Feeding.luau` | no | the glass jar; a meal, the gauge, growing up |
| `src/client/Strip.luau` | no | a row of pets that scrolls sideways |
| `src/client/Screens/PetCard.luau`, `Team.luau` | no | the card of one pet; the seesaw from the side |

## How the client works

- **What is shown** = the store, plus `Pour` (stars under way), plus a swap and a team the server has not confirmed.
  The answer wins, quietly. Everything the player sees reads `Pets:Kg`, `Pets:Row`, `Pets:Team`, `Pets:Jar`.
- **Pouring.** Kilograms climb in the first frame by `Rules.pour`. A call every 0.25 s and on release, one at a time. Patches
  in a lost answer never come again, so after a lost call `Pour` asks with `Dress { line }` (changes nothing, returns her
  row) what has really arrived, and only then sends the rest.
- **Lending.** `Borrow` / `GiveBack` (`design/CLIENTS.md` section 3): one borrower at a time, the herd never moves a lent
  body. The open card is only a pose: feeding or a borrower takes her from it.
- **Card.** `Modal = false`, hangs on a string at her side. Pages: her, wear, swap (both new weights and the new height first).
- **Team.** Tap below: first free place, or she waits for a place to be tapped. Tap on the plank: home. Drag: anywhere. The
  change goes to the server 0.35 s after the last one. The last jumper stays.
- **Without neighbours.** No seesaw: the height is `Laws.ruler`. No ranch: a pat is only seen. No eggs: nobody is hidden.
- **Cost** (36 pets, headless, on a PC): 0.08 ms a frame at rest, 0.7 ms while feeding.
- **Pictures**: `python tools/shot.py pets_ranch` (also `pets_pour`, `pets_evolve`, `pets_card`, `pets_team`, `pets_touch`).

## Tests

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
Client:
- `client_herd`: 36 on the plot with room, giants behind the fence, a minute of life, lending
- `client_pour`: first frame, slow net, six lossy nets, empty jar, across 100 kg under one thumb, `Expect`
- `client_play`: a finger on a pet (thumb size, tap, hold, stroke), card (swap over a lossy net, name, coats), team (by hand, best,
  dragged with finger and mouse), egg, Spanish and Portuguese without gaps, reduced motion, left hand, pad, and nothing left
  behind after ten meals, cards and teams
