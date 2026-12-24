# The ring in the browser

A toy to find out if fights by size are fun, before weeks go into them in Roblox. Open `index.html` (from disk, no server, no network).
Keys 1 to 4 are the bodies, space or 5 is the bolt, "?" is the corner for grown-ups.

`?all` opens all five fights, `?fight=a` to `e` starts at one, `?speed=0.5` slows everything down.

| What | How |
|---|---|
| Change rules or numbers | `make/parts/rules.js`, then `node labs/webring/make/sim.mjs` (win rates without pictures) |
| What the heart on the ladder is worth | `node labs/webring/make/hearts.mjs` (reader, planner, random; `SEARCH=1` tries favourites and star counts) |
| Build the page's script | `python labs/webring/make/build.py` writes `webring.js` from `make/parts/` and `make/frames.json` |
| Render the monsters again | `python labs/webring/make/bodies.py [line ...]` (queues by itself; `--again` only packs what is rendered) |
| Render the meadows again | `python labs/webring/make/plates.py [1 2 3 4 props]` |
| Play the real page by machine | `python tools/slot.py look node labs/webring/make/play.mjs bots` (or `clash`, `flow`, `hearts`, `page`, `speed`) |

The log is in the browser's `localStorage` under `webring.log`, and in the database (`plays/<time>`) where the page finds `window.claude.use`.
