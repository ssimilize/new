
## Done (182a793): dim stays after a screen was opened twice (`core/client/UI/Overlay.luau`, `presenter.Show`)
Opening a modal screen that is already open calls `Show` again, which counts the veil a second time; one `Close` then
leaves the picture grey and out of focus. Change: `if info.modal and not made.dims then dim(true) end`, asked before
`made.dims = info.modal`. Stand-in: decor closes its chest before it opens it again.

## Done (34143ca): the server bakes decor and toys only when somebody puts one up (`core/server/Kit.luau`)
All kits together are 1,697,000 triangles now; decor (563,000) and toys (115,000) are 40 % of it, and with the toys the server's kit is
over its 150 MB. Nobody has all of them on the screen, most are never placed on a given server. Change, about eight lines: `local ASKED =
{ Decor = true, Toys = true }`; `list` leaves out entries whose `system` is in it, `coming` keeps them, so the first `Kit.Give` for one bakes
it at once, before everything else (as today); `finish` and the second answer of `Give` count only what bakes by itself. `core/tests/Kit.spec`:
"bakes everything" becomes "everything but what waits to be asked for". The phone sees no difference: it already asks for those one by one
(`ALONE` in `core/client/World/Kit.luau`). It also leaves room for the seasons (two more sets, about 100,000).

## Where each request stands (lane glue, 23 Dec 2026)

- Dim stays: done (`Overlay.Show`). The server bakes decor and toys when somebody asks: done (`ASKED` in `core/server/Kit.luau`).

## Neighbours' pets wear their hats (`systems/ranch/src/client/World/Neighbours.luau`, lane ranch)
Every player's hats are in `global.Ranch.plots.p<n>.hats` = `{ [line] = hat id }` (written by Toys). Own pets and pets on a visit to one's own
ranch wear them already. The guests that stand on a neighbour's ranch are made by `Neighbours`: after a guest is made,
`ctx:Get("Toys")` and, when it is there, a hat for `hats[line]` as `systems/toys/src/client/World/Hats.luau` puts one on. Without Toys nothing changes.

## The shop corner stays free (lanes ranch and worlds)
Hermann's caravan, the bench-eating chest and the mirror stand at (47, 43), (36, 34) and (35, 47) of every ranch (`Decor.Config.CORNER`).
Nothing else of the ranch should be put within 7 studs of these three.
