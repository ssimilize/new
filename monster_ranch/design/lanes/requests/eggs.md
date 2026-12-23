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

## 6. The second pet is somebody new (done, 23 Dec)

Decided by the lead: an egg keeps its draw unless it is the line that already lives on the ranch alone; only then it becomes the uncommon line of its
nest (`Rules.twin`, `Rules.odds`). Shell, ladder and book say so.

Done by effects (23 Dec): 1 (only `flight.cell` is drawn) and 3 (nothing to do); 2 was solved in `Critters/Picture`: what hangs about her is not measured.

## Where each request stands (lane glue, 23 Dec 2026)

1 done. 2 done. 3 done. 5 done. 6 done.
4 done: `Picture` keeps the camera of a line, form, rank, coat and outfit for the session (`world.measured`). What is left is the first time of a form: not worth it: spread over frames she would grow or jump in her picture, and hatch and book already paint one at a time.
