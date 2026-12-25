# Leap: the seesaw as the best way to travel

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section leap. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`. Course and stars: `src/shared/Rules.luau`, the same numbers on both sides.
Pictures: `python tools/shot.py leap/leap_flight --strip 4 --size 568x320`.

## What the player sees
Two seesaws at every seam, one on either side. One prompt beside them. A tap: she runs up and jumps on the far end, as large as she is. A ring
of light closes round the board; a second tap in the moment she lands is a perfect throw (higher, a dozen stars more; no tap is fine too). One flies,
she is a kitten now, hurries after and holds on to one's back. Left and right steers through lines of stars, a tap is a trick. Just before the ground
she pops under one again, and both run on.

## Numbers
| Body | far | high | seconds | from Toon one lands |
|---|---|---|---|---|
| Kitten | 300 | 80 | 8 | behind the seam |
| Horse | 460 | 125 | 9 | on the way to the middle |
| House | 760 | 200 | 10 | in the middle |
| Hill | over two lands | 330 | 12 | at the far side; looking left or right: in the land at the corner |

- A Hill from Fluff Peaks southwards flies over Toon Meadows into the Jelly Sea. Where the map ends there is only the corner.
- Stars: 60 for a perfect throw (90 ms), 48 for a good one (260 ms), 36 otherwise, in lines of twelve; each one star.
- And 24, 16 or 8 for the throw itself, by the same three: a good leap pays about 60, one in the middle 40, one that catches nothing 8. Ten flights
  a game day in full, a tenth after them, and after thirty flights a real day nothing until the next one. The perfect tap is the
  word of the client and stays so: no server can see a tap. The place and the time are the server's.
- Nobody comes down in water, on a slope or in a house: `Rules.free` looks round and round for the nearest clear place.
- **A friend on the same board:** who leaps within six seconds after somebody is thrown as far as the larger of the two and flies the same stars.
  So a friend's Hill carries a kitten over two lands.

## Decided here
- **Her size is only a picture in the air.** The ledger of `big` is not touched: she is as large as before when she lands, and no loan is spent.
- **The flight does not wait for the server.** The client flies with the same rules; the answer only bends the end if it differs.
- **Stars are not gold.** Gold means Big (`design/DIRECTION.md`): they are ice, sky and rose, one colour a line.
- **No failing.** A tap too late is a lower flight, a missed star is a missed star. There is no crash.
