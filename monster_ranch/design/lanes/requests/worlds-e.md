# Requests of lane worlds-e

1. **Meteors fall (lane `effects`, `systems/flight/src/client/World/Items.luau`).** Rule of the Moon: what is in the way does not hang there,
   it comes across the way and is in its place 0.35 s before the flyer. Only the picture moves; the course, the hit and the server stay as they are.
   A pack says so in its `Items` with `falls = true` (`world_moon` has it already; in the Deep Sky the zones with the Moon's art have it too).

   In `Items:_take`, after `row.kind = kind`:

   ```lua
   row.falls = look.falls
   ```

   In `Items:Step`, in the branch `kind == "hazard"`, before `things:Move(...)`:

   ```lua
   if row.falls and wait > 0.35 then -- a meteor: across the way, from above, and in its place in time to be dodged
       local away, side = wait - 0.35, if row.index % 2 == 0 then 1 else -1
       frame *= CFrame.new(side * away * 26, away * 20, 0)
   end
   ```

   Its tail points up and to one side; if it should follow the fall, turn it by `side` around z. Three lines, no new instances.

Done by effects (23 Dec): 1, meteors come across the way and are in their place 0.35 s before.

## Where each request stands (lane glue, 23 Dec 2026)

1 done.
