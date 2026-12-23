Read `design/lanes/README.md` first; it wins where this page says something else. Then `design/DREAMS.md`: the design and the contract. Your page is this one.

# Lane `dreams-a`: the tower wears costumes, Blossom Shrine, Kaiju Bay

Model Opus 5.6, effort xhigh: these are the pictures people click on, and other lanes will copy how you do it.

**Yours:** `content/Dreams.luau` (new), `Laws.look` in `content/Laws.luau`, `systems/world_shrine/**`, `systems/world_kaiju/**` (new), `core/client/Stage/Sky/Painters/{shrine,kaiju}.luau` (new), scenes in your systems' `preview/`.
Not yours: `systems/worlds` and `core/client/World/Stack` (lane `worlds-a`), `systems/flight` and `systems/seesaw/src/client/Ruler.luau` (lanes `effects` and lead). For the few lines that must change there: write them exactly into `design/lanes/requests/dreams-a.md`, `yard msg` the owner of the file,
and if nobody holds the file right now (`yard who`) make the change yourself, run that system's specs and commit it alone.

1. **Read** `systems/world_toon/README.md` ("How to build the next world"), `design/CLIENTS.md` section 7, `core/client/World/README.md`, `packages/Craft/README.md`, `design/engine-facts.md` section 0, the two best worlds as pictures and code (`systems/world_fluff`, `systems/world_film`, `build/shots/world_fluff-climb_b`, `build/shots/world_film-climb_b`), `design/research/viral-looks-2026-12.md`.
2. **The mechanism first** (half a day of work at most): rows, `Laws.look(place, day?, highest?)`, the same answer on server and client, fallback to the floor's own art, specs (same dream for all players of a day, never a floor that is not open, course and picture agree, switched off = nothing changes).
3. **Blossom Shrine**, alone, until it is better than the best world we have. Sky, items, gates that are rings, tower, islands, folk, ceiling, three moments, weather of petals, its hazard. Then the eight pictures of `DREAMS.md` section 3, among them the poster at 256 px. At least five rounds on sky, gates and the fox. A `yard-verifier` (sonnet, high) who has not seen it
   must name the genre from the 256 px poster and list what looks cheap; mend that, ask again.
4. Send the lead the poster and two pictures (`SendMessage` to `local_826babd0-cb84-4b34-ae75-0c2f7a5f909d`). Then **Kaiju Bay** the same way.
5. Write into `systems/world_shrine/README.md` what you would tell the next session that builds a dream (what made it look expensive, what cost time, sizes, traps).

Quality before number: nobody counts dreams, everybody sees a cheap one. Budget 60,000 triangles a world and 320 parts as everywhere.
A wall in front of the lens: `systems/world_clay/tests/sight.spec.luau` flies the real camera through a world and fails when something near fills the picture; take it over for each dream.
Notes for whoever goes on: `status/dreams-a.md` (`yard checkin`); commit after every step.
