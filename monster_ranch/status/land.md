# Lane land: running note

True at 2026-12-24 22:00Z (session 26aa4aa2). How everything fits: `systems/land/README.md`, `systems/toon/README.md`, `systems/crumbs/README.md`.

- **Lands and dates:** Toon, Plush and Jelly are open. The server chooses once at boot from `content/Opening` and says it on the Workspace (`Lands`); a client takes it from there. In Studio the attribute `ReleaseDay` plays any day. A land that unfolds while people are in it is not written.
- **Sky and weather:** a weather comes as a front in 8 seconds, also when the sky is like that already and somebody has made it; each of the ten has signs in the sky; one field of blossoms in each open land. Rain falls round one, with rings and puddles; tufts bend aside in front of a kitten.
- **The night** was rewritten after bus 1 (violet to teal, moon's way on the water, islands of gold). **Not judged with eyes yet: that is my first job in Studio.** Scene for it: `labs/play` `still`.
- **Toon's toys are playable** (`systems/toon`): hat cannon, balloons, gong, dents, wet stones, the beanstalk with its cloud, flower and small cloud that goes by weight, the dog's three rounds. Open: Crow Screen, the house that leans on the dog.
- **The dog gets up when `content/Wonders` says so** (12 minutes, 63 studs); who rides on him goes round with him, nobody is ever under him when he lies down.
- **Crumbs** (`systems/crumbs`): something small to find every few steps, at most 12 a minute.
- **The hem of the world is in:** patches and lost things on the seams; sixteen linen samplers on the fold of the next land; `Land:Stitch`, a finger that sews with stars, one cloth for all servers (`shared/Hem`, `shared/Sampler`, `server/Hem`, `client/Hem`). `hem.spec` 8 green; `client.spec` never ran to its end (the harness took over two minutes), the same steps by hand worked.
- **Grass that lies for a ring:** `Land:Round` (client). Played headless with one single tuft inside; look at it in a thick meadow.
- **Half done, nothing written yet:** frozen water in frost (body #2334), the law of golden (crumbs; tools offers to write it, #2371) and of shadow, their sounds in `Sky.luau` (#2206), warm windows in rain, houses for close eyes (home #2254). `land.spec` has one red case: "turns the light with the hour and the weather".
- **Look without the queue:** `python systems/land/tools/glance/glance.py <views file>`, six pictures in a minute.
- **Cost, counted without Studio:** about 1,055 things and 770,000 triangles from Toon's saddle at middle quality.
- **Checks:** ground 27, air 4, front, toon rules 14, crumbs 7 green. `systems/toon/tests/client.spec` is red for one warning of Tasks (`toon/task_ant` made twice).
- **Never seen in Studio:** drawn ground, hem, front, rain, signs, blossom fields, crumbs, Plush's new carpet, the toys, the beanstalk.
- **Missing, for later lands:** Moon threads, needle, safe; Film piano crane, washing lines, signal posts, rails; Foil railing, claw, mirrors, benches, fans, pump; Clay press slab, portcullis, pot doors; crumbs for the other six.
