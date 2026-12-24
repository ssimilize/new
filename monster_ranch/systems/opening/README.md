# Opening

The first minute of a new player. No menu, no word of instruction, and one choice (who the player is): every control is the real one of its system and
comes only when it is needed. Script second by second: `design/fathom/verbs.json` (minute one), decisions D4 and D16.

| Step | What the player sees | Goes on when | With idle hands |
|---|---|---|---|
| `first` | A closed eye as big as the screen, back and down to a sleeping giant, the player tiny in front of her | a tap anywhere, Space, A | she wakes after 9 s |
| `throw` | The show of the seesaw with Big Mama, 22 s through nine worlds, the Moon, down | landed (Flight does all of it) | flies in the middle: about half the stars, one Fever |
| `egg` | The egg in the cradle | `Eggs.Hatched`, then 4.6 s for her first steps | the egg opens by itself |
| `who` | "Who are you?": three questions of the hero studio, about 40 s, with Skip. Asked once, never without a hero studio; who leaves in the middle is asked again. The kitten sits by the nest meanwhile | That is me!, or Skip | home with the hero that stands there after 45 s |
| `feed` | Stars and Feed, nothing else; the kitten in front of the player | jar empty and thumb up | Feed is held for 4 s after 8 s |
| `jump` | and Jump | she jumps | Jump is pressed after 8 s |
| `fly` | Her own flight over the fence | landed: `done` | flies in the middle |

Measured with the real client (seconds to her own jump): one thumb 55, a pad 53, nobody at all 75; to the second pet 81. All without `who`, which adds what the player takes for it.

Feed asks for most of the stars, not for the last one: 60 may stay in the jar. And whoever taps for 18 s, only never the thing that
is shown, gets the same help as somebody who does nothing. The help only holds Feed while there is something to pour: before 24 December
2026 it held an empty jar for ever, and Jump never came.

From the egg until her own flight the kitten lives beside the landing flower (`Config.BESIDE`, `Pets:Near`): 13 studs in front of the player,
nothing between them, Big Mama behind her. Decor and ranch cannot borrow her meanwhile. Her own spot is 80 studs away: there her first meal was a dot.

## The steps after it

`src/client/Beats.luau`: each shows once in a life what to do next (`profile.Opening.seen`, action `Seen`). Never a pop-up, never a
word: a pet shows it. She is let go the moment the player jumps or opens a screen. Whoever did it already does not see it.

| Step | Begins when | What the player sees | Ends |
|---|---|---|---|
| `friend` | two pets, seat free | the new one runs to the plank, sits, waves, a feather over her | a touch, or she takes the seat after 9 s; somebody who jumps at once finds her in it on the way back |
| `trick` | first flight with a passenger | the ghost thumb on the trick when it is ready | the trick, or the dive |
| `place` | the jar pays the second place | a pet that has nothing to do sits beside the empty nest and looks from it to the player | bought: she takes the place |
| `teen` | 80 of 100 kg | she shivers and sparks; grown: Big Mama gets up, is proud, lies down | the first evolution |
| `jelly` | home from the Lagoon for the first time | 20 s of jelly drops on the ranch | dry again |

The camera (`Look`, near) stays on the guide for 5 s if nobody walks. `Guide` borrows her with `Pets:Borrow`.

**Server** (`src/server`): one throw in a life (`Throw`), a flight with a hand-made course (`src/shared/Climb.luau`) that opens no
world and sets no record, 240 stars whatever was caught, a staticat of 20 kg. Who already has pets counts as thrown. Leaving in
the air is a flight that ended well.

**Client** (`src/client`): `init` the steps; `First` the first picture; `Look` keeps egg and kitten in the picture until somebody
walks; `Shot` the one look at the player's own figure, big and from the front, before the egg floats down at the Moon (`Flight.EggGiven`; whoever flies is filmed; the egg waits 1.4 s for it); `Visit` the way to "Who are you?" and back (`HeroStudio:First`): a white veil lies over both cuts of the camera; `Thumb` the ghost hand, 1.5 s after the last input, gone in the frame of the next one. The step after a join comes from the
save (`Opening:_from`), so leaving anywhere is safe. `UI.Hud:Only` hides every other control.

**Asks of others**: `Seesaw:Spot(what)`, `Pets:Borrow / GiveBack / Order`; `Ranch:BorrowMama(who) -> body` and `Ranch:MamaBack()`; without them it brings a body of its own.

**Specs**: rules, server, contract; `client_nobody` (nothing is touched), `client_thumb` (a phone), `client_pad`, `client_slow` and
`client_slow_home` (0.3 s, one call in ten lost), `client_dawdle` (feeds late or never, taps elsewhere; the kitten stays near), `client_leaving` and `client_leaving_later`; `client_beats_team` and
`client_beats_grow` (the steps after it, from a prepared save: `Later.luau`); `client_second_pet` (from joining to the second pet in her
seat, in one go); `client_rounds` (ten guides, nothing stays); `client_shot` (who flies there);
`client_visit` and `client_visit_left` ("Who are you?": answered, skipped, left in the middle, not answered). `LOOK=<folder>` writes the times.
**Pictures**: `opening_minute` (all of it in eight), `opening_first`, `opening_shot`, `opening_home`, `opening_beats`.

## The cover (`boot/first/Cover.client.luau`)

Before anything of the game has arrived, Big Mama's fur lies over the screen: closed eyes, a slow breath, after 6 s one line in the player's language. It runs in ReplicatedFirst,
draws everything with frames, needs nothing of ours and takes Roblox's own loading screen away at once.

- The game says `ReplicatedFirst:SetAttribute("Ready", how)`, once. A new player: `"asleep"`, as soon as Big Mama lies there; half an eye, and it falls shut in front of the real face
  that sleeps. Somebody who comes back: `"awake"`, when `Ranch:Standing()` or after `Config.WAIT` seconds. Without the opening `boot/client` says it.
- `Covered` is true until one can see through the fur: heavy work belongs before that. `core/client/Cover` asks it: slices are larger while she sleeps and end when the game says Ready
  (her eyes have to open smoothly), and the client starts over several frames, so that she breathes on. Behind the cover one body is built after the other, hers first.
- A new player waits for her plain body only; the fine one follows while the eyes open. The kitten of the first egg is made while she sleeps in front of the player.
- Nobody is locked in: 20 s after everything has arrived it goes by itself, and after 60 s even when things still have not arrived.
- In specs and scenes it is off; `cover = true` (ClientHarness, `s:Play`) switches it on. Scene: `opening_cover`. Specs: `core/tests/Cover.spec`, `client_cover.spec`.
