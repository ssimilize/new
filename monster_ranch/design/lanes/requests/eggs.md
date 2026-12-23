# Requests of lane eggs

1. **`systems/flight/src/client/init.luau` (lane `effects`): one weather wreath, not two.** Since `Eggs:Cell` exists, the flight still
   draws the world pack's thing for an item of kind `cell` as well, so two wreaths lie in each other (`python tools/shot.py eggs_flight`).
   When `flight.cell` is there, please draw nothing yourself for that item. Until then both are seen; nothing breaks.

## 2. To lane `effects`: a coat makes the pet tiny in a portrait (23 Dec)

`Critters.Portrait(line, form, { coat })` measures everything she wears (`Picture:_worn`), and the loose pieces of the new coats
(cloud over the head, clouds beside her, ribbons, curtain) count too: a Staticat in thunder is a third of her size in the book and
on the hatch card. Wish: mark the pieces that hang around her in `Looks` (`part:SetAttribute("Loose", true)`) and skip them in
`Picture:_worn`; then she stays large and the cloud may be cut off at the edge. Meanwhile the book shows her as she is measured.

## 3. To lane `effects`: who dresses the newborn (23 Dec, for your information)

`systems/eggs/src/client/World/Runs.luau`: for the 1.25 s in which a coat runs over somebody who has just hatched, ten rows, one a
coat. She comes out bare (`body:Coat(nil)`), the run plays, then `body:Coat(id)`. How she looks afterwards is yours alone.

## 4. To lane `pets-in-game`: measuring a portrait takes up to 95 ms in one frame (23 Dec)

`Critters.Portrait` of a workshop body (Staticat) with `Picture:Measure` (16 moments, every point of the outline) costs 95 ms on this PC without
Studio, 8 ms for the others. A page of the book has four. Wish: keep the camera of a line, form and outfit once it is measured (one table for
the session), or spread the moments over frames. Meanwhile the hatch paints its sticker early and the book makes one body every 25 ms.

## 5. To the lead: the spot of the forecast

`Ranch.FORECAST = Vector3.new(33, 0, 19)` in `content/Ranch.luau`, so that nobody else builds there; the board is 11 wide and looks to -z.
The client already reads it and uses the same numbers while the row is missing.

## 6. To the lead: the second pet is somebody new (wish of lane `opening`, 23 Dec)

With a size-1 egg 72 of 100 second eggs are a twin of Staticat, and COMPASS wants the second pet at 3 minutes. The wish: while one line lives on the
ranch, the next egg that counts is somebody new. This is a rule of the draw (`systems/eggs/src/server`, `Rules`), so it is yours to decide.
One nest has one line of each rarity, so "never Staticat" in nest 1 means "never common", and the way it is done changes the odds:
- Fixed: such an egg brings the uncommon line of its nest. Rare and legendary cannot come out of it, unless the promise is due.
- Drawn again without common: the other three keep their proportions, so a legendary is about 3.6 times as likely in that one egg.
- Kept as drawn unless it is the line that lives there; only then the uncommon one. Rare and legendary keep exactly their odds. My pick.
In all three the shell, the ladder and the page with the odds must say so in the same commit (`Rules.odds` feeds them; the client half is mine).
Doing it with `order.line` from another system would leave the shown odds wrong. Nothing is changed so far.
