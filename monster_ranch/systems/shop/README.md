# Shop

Looks for Robux, for oneself or for a friend. **It is off** (`content/Release.luau`, `Shop = true` under `Off`).

| Rule | How it is kept |
|---|---|
| Never power, never chance | A box holds hats and toys of `content/Toys.luau`, listed on the card and tried on by an own pet before anybody pays |
| Nobody misses anything | Everything in a box can be had for hearts too; nothing leaves the shop; prices do not move |
| Paid once, given once | See below |
| No pressure | No timer, no "sale", no window that opens by itself, no dot. One button in the fan behind More |

## Turning it on (owner)

1. Make one developer product for each row of `content/Shop.luau` with the price that stands there, and write its number into `product`.
   A row with `product = 0` is not shown and is refused by the server.
2. Take `Shop` out of `Off`. The button in the fan comes by itself.
3. In a private server: buy one box, buy one for a friend, close the window once without paying.

## A purchase

1. `Plan { id, to }` (0 = oneself): the server says no when there is nothing new in the box, or the friend is not here. It writes down who
   gets it and returns the product. Nothing is given.
2. The platform's own window asks and takes the money.
3. The platform sends the receipt to the server, again and again until it hears "done", also after a crash and on another server.
   The things and the receipt go into the same save, and "done" is said only after that save was written.
4. For a friend: the present lies in the buyer's save (`waiting`) until the friend's own save holds it (`got`). If the friend has left it waits
   until they meet again, gets another name, or is kept. The same box paid twice becomes a present to give away.

Save (version 1): `{ receipts = { id }, got = { id }, plans = { [box] = { to, name } }, waiting = { { receipt, id, to, name } } }`; the last 200
receipts are remembered.

## Files

| File | Holds |
|---|---|
| `content/Shop.luau` | the boxes: price, product, what is in them. Another box is a row. `season` instead of `gives`: the second side of a season |
| `src/shared/Rules.luau` | which row a product is, what somebody lacks |
| `src/server/init.luau` | Plan, Send, the receipt, the way to a friend |
| `src/client/init.luau` | the platform's window, the toasts; `Shop:Open(id?)`, `Shop:Buy(id, to)`, `Shop:Price(id)` |
| `src/client/Screens/Shelf.luau` | the shelf. The model is `Toys:Stand` |

Specs: `server` (receipt twice, save that fails, player gone, friend gone, friend's save that fails, cheats), `shelf` (568x320, closed window, lost
answers, three languages, ten rounds). Picture: `python tools/shot.py shop/shop_shelf --strip 2 --size 568x320`.
Only a live server can show the platform's window itself.
