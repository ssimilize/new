# Lane `land`: the Patchwork

**What it must be:** you ride out of the meadow, over a seam as thick as a road, into hills of cloth, and nothing ever loads. Every mushroom is a thing you can shrink and pocket. Lie down among the grass as a kitten and it is a jungle.

**Yours:** `systems/land`, `content/Lands.luau`, `labs/openland`. You ask the `world_*` packs for recipes by name; you do not change them (say what is missing).

**Read:** `lands/toon.md` first (the map of the first evening, with coordinates), then the other `lands/*.md`; `labs/openland/README.md` and `../../research/wild/10-openland-measured.md` (what is measured already); `core/client/World/README.md`, `core/server/Kit`, `systems/things` (how the big baked things of the packs reach a client).

**First useful result:** Toon, walkable, with hills, brook, lake, village, the 24 home sites and the four seams; behind the seams the ground, colour and three landmarks of the four neighbours, so that every horizon is right. `Height(x, z)` one pure function, the same on server and client. `Things` in their four sizes, listening to `Big.Sized`.

**Then, in this order:** pocketing and growing again · the grass jungle (tiny things only on the client, only near somebody small) · baths · day of 24 minutes, weather for each land · burrows: a mouse hole leads into a room where crumbs are carts · the other lands: jelly, plush, painted, fluff, clay, foil, film, moon, each from its page · what one sees from a hill: far bodies, clouds you look over.

**It is good when** a picture from the saddle in any place could be a poster (rich colours, real shadows, something big far away, something small near); when something new asks for attention every 15 seconds on a horse; when it runs at 60 on a PC and inside the phone budget; when no monster ever sinks or floats.

**Traps:** the kits were made to be seen from below in the sky for seconds: look at them from the ground, from above and from very near. Far things must be cheap: a hill sees six lands. Terrain and far ground must come from the same function as the server's numbers.
**You meet:** `body` (what a finger touches, collisions, water), `wild` (spots, height), `hills` (where the sleeping ones lie), `home` (sites), `engine` (streaming, budgets).
