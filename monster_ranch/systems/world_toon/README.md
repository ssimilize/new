# Toon Meadows

The first of nine world packs: ink and flat colour, the meadow all ranches stand on, the beanstalk that is the tower's foot, a windmill you fly through.
A pack has no server and no contract; it gives `src/client/Place.luau` to the Stack. Rules for packs: `design/CLIENTS.md` section 7, their form: `design/LAYERS.md` 7.5.

| File | Holds |
|---|---|
| `src/shared/Kit/*.luau` | recipes `toon/...`: flight items, tower, floor, islands, landmark, inhabitants |
| `src/client/init.luau` | `Init`: `ctx.World.Stack:Add(Place)` |
| `src/client/Place.luau` | where everything stands, what moves, the burst, the moments |
