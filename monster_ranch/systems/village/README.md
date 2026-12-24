# Village

Who moves into the houses of a ranch, the ways between their doors, and the one wish each visitor brings along. Page:
`design/wild/home/TOGETHER.md` 5 to 7; where it and `HOME.md` differ, `HOME.md` wins. Borders: `CONTRACTS.md`, village.

**In the first release: the visitors and their wishes.** The shops (`Shops`, `Rules`, `Streets`) are written as pure rules and sleep until an update.

How it plays: a guest of home, or the washer-goose, the porter or the uncle at the gate (`Callers`: one a day, the goose first), thinks of a thing: a
cloud over its head with the thing in it and a small doll beside it for the size. Make the thing that large, let it stand so for ten seconds: it is
glad, runs round it, and leaves something. If one is a light short, a stranger may give it: `Fit { user, name }`, for this one thing and this one size
only; the light comes back to its giver at once, with thanks. Each wish counts as a like at home; with the third like the guest stays for good.

Server: `init` (asks once in 15 s, looks once a second). Client: `World/Caller` (who stands at the gate), `World/Thought` (the cloud).
Doors of home it uses: `Guests`, `Like`, `RegisterHand`, `Pieces`, `Spot`, `Pals`; client `Yard().extras.folk`. Bodies and things: `Folk:Body`, `Folk:Thing`.
API: `Village:Call(player)` a caller comes now, `Village:Asks(player)`, `Village:RegisterLive(name, fn)` who lives here, for wishes about company.

| File | What |
|---|---|
| `Shops` | the eighteen: figure, what must stand beside a house, four goods. `soon` = not built yet, it does not come. First six: goose, baker, tailor, bowler, film-cat, bear |
| `Rules` | who sits before which door this morning, room by home step, what is on the shelf tonight |
| `Streets` | the ways: from the gate the nearest door first, each next one branches off what is trodden already; round things and nest, under them only when there is no other way; age is that of the oldest shop that walks there |
| `Wishes` | the 46: which thing, how large beside the guest, what it leaves |
| `Fits` | met, "this thing has to become that large", "only the moment is missing", or nothing here can do it. The wished thing is the only one a stranger may give light to (`HOME.md` 3), so exactly one slot and one size come out |
| `Match` | which things a word means, and how far two of them stand apart |

Decided here, because the page leaves it open:
- *Beside* is 14 studs from rim to rim, not from middle to middle: otherwise nothing stands beside a hill.
- A shop has everything up to the size its house has tonight, not only the good of that size.
- A wish that fits already when the guest arrives is not asked for: it would be a present for nothing.
- `stage` wants something flat: a thing at least as broad to each side as it is high.

- `view` (he carries it, and her) and `sea` (he sleeps in the land it has named) are asked for once he has got up for the first time.

Not built: the wish `seek` (it is not asked for yet), shops, birds and the cards of section 7.

Whoever wakes the shops up asks `Opening.open("shops", now, { step = Home:Step(player) })` first (from home step 5 on, NUMBERS.md 20.5): the rules here
know no date.
