# Opening

The first minute of a new player. No menu, no choice, no word of instruction: every control is the real one of its system and
comes only when it is needed. Script second by second: `design/fathom/verbs.json` (minute one), decisions D4 and D16.

| Step | What the player sees | Goes on when | With idle hands |
|---|---|---|---|
| `first` | A closed eye as big as the screen, back and down to a sleeping giant, the player tiny in front of her | a tap anywhere, Space, A | she wakes after 9 s |
| `throw` | The show of the seesaw with Big Mama, 22 s through nine worlds, the Moon, down | landed (Flight does all of it) | flies in the middle: about half the stars, one Fever |
| `egg` | The egg in the cradle | `Eggs.Hatched`, then 4.6 s for her first steps | the egg opens by itself |
| `feed` | Stars and Feed, nothing else | jar empty and thumb up | Feed is held for 4 s after 8 s |
| `jump` | and Jump | she jumps | Jump is pressed after 8 s |
| `fly` | Her own flight over the fence | landed: `done` | flies in the middle |

Measured with the real client (seconds to her own jump): one thumb 55, a pad 53, nobody at all 75.

**Server** (`src/server`): one throw in a life (`Throw`), a flight with a hand-made course (`src/shared/Climb.luau`) that opens no
world and sets no record, 240 stars whatever was caught, a staticat of 20 kg. Who already has pets counts as thrown. Leaving in
the air is a flight that ended well.

**Client** (`src/client`): `init` the steps; `First` the first picture; `Look` keeps egg and kitten in the picture until somebody
walks; `Thumb` the ghost hand, 1.5 s after the last input, gone in the frame of the next one. The step after a join comes from the
save (`Opening:_from`), so leaving anywhere is safe. `UI.Hud:Only` hides every other control.

**Asks of others**: `Ranch:BorrowMama(who) -> body` and `Ranch:MamaBack()`; without them it brings a body of its own.

**Specs**: rules, server, contract; `client_nobody` (nothing is touched), `client_thumb` (a phone), `client_pad`, `client_slow` and
`client_slow_home` (0.3 s, one call in ten lost), `client_leaving` and `client_leaving_later`. `LOOK=<folder>` writes the times.
**Pictures**: `opening_first`, `opening_home`.
