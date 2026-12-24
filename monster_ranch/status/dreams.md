# Lane dreams: dungeons made of your own three monsters

- **Page:** `systems/dreams/README.md` (floor = sentence of three rooms, twelve questions, lights 12/8/4/3/1, twelve troubles, twelve wishes, "Decided here").
- **Works, headless:** generator and solver (`solver.spec`: over a thousand seeds, each floor can be done with the team it was made for), server from bed to waking (`server.spec`, 7), plan (`plan.spec`, 5), and a bot that rides every room with the true movement of `mount` (`ride.spec`, 13).
- **Written, not seen moving yet:** client `World/Floor` (the world is dreamt before your feet), `Live`, `Sleeper` (your own monster is the sky), `Moves` (the troubles as movement).
- **Not there yet:** client `init` (entrance, call buttons, doors, morning), text, wishes' things, 22 of 24 places, play in Studio, films. Nobody has played a dream.
- **Waits for:** lane body: `Mount:World(world)`, `Mount:Fling`, `world.wind`, `Config.BOUNCE["dream/cushion"]` (msg 1061 and the next); lane hud: a place "dream" for the three sleepers.
- **Quick check without the queue:** `lune run labs/dreams/quick solver plan ride` (2 s); jumps of all bodies: `lune run labs/dreams/leap`.
