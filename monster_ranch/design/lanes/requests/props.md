
## Dim stays after a screen was opened twice (`core/client/UI/Overlay.luau`, `presenter.Show`)
Opening a modal screen that is already open calls `Show` again, which counts the veil a second time; one `Close` then
leaves the picture grey and out of focus. Change: `if info.modal and not made.dims then dim(true) end`, asked before
`made.dims = info.modal`. Stand-in: decor closes its chest before it opens it again.

## The server bakes decor and toys only when somebody puts one up (`core/server/Kit.luau`)
All kits together are 1,697,000 triangles now; decor (563,000) and toys (115,000) are 40 % of it, and with the toys the server's kit is
over its 150 MB. Nobody has all of them on the screen, most are never placed on a given server. Change, about eight lines: `local ASKED =
{ Decor = true, Toys = true }`; `list` leaves out entries whose `system` is in it, `coming` keeps them, so the first `Kit.Give` for one bakes
it at once, before everything else (as today); `finish` and the second answer of `Give` count only what bakes by itself. `core/tests/Kit.spec`:
"bakes everything" becomes "everything but what waits to be asked for". The phone sees no difference: it already asks for those one by one
(`ALONE` in `core/client/World/Kit.luau`). It also leaves room for the seasons (two more sets, about 100,000).

## Where each request stands (lane glue, 23 Dec 2026)

- Dim stays: done (`Overlay.Show`). The server bakes decor and toys when somebody asks: done (`ASKED` in `core/server/Kit.luau`).
