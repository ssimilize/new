# Lane engine: running note

Open world, page `design/wild/lanes/engine.md`. Numbers: `design/engine-facts.md` ("The open world: sizes, streams, bodies").

- In (751415b8): `ctx.Net:Stream` over an unreliable remote with the server's clock in every packet; `kernel.Traffic` weighs what leaves the server.
- Written, waiting for its specs: hero of any size and carried (`hero:Size`, `walker:Size`, `walker:Carry`), pets of any height that are carried (`critter:Drive`, `Critters.Floor`), limits of bodies and memory (`Critters/Limits`), the place of the open world (`scripts/lib/layout`: streaming, no flat ground), characters that come when the land carries them (`core/server/Arrival`), the cover that opens when the things around her stand (`boot/client`).
- Tools: `lune run scripts/crowd` = 20 players without Studio, network and server time by system. `labs/play` = 1 to 8 clients in Studio with one line, join time, frames, memory, costs.
- Next: Release.Set on "wild" when Boot, WildBoot and Arrival are green, then Studio.
