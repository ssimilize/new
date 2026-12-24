# Suction Night, as a toy in the browser

Open `index.html` (no server, no network). It asks one question before Roblox work starts: is `design/wild/home/NIGHT.md` fun?
Draw a light from thing to thing; tap a Muchling and your monster bumps him. Keys: 1 to 8 (from, to), 0 the monster, space bumps.
`?night=12` starts there, `?speed=2` runs faster. What players did is in localStorage `webnight.log`.

**Change** in `make/parts/`, then `python labs/webnight/make/build.py`. Never edit `webnight.js`.
- `rules.js` all rules, pure, numbers of `design/wild/home/night.py`; every difference says so in a comment
- `game.js` events of the rules become movement, and the hands; `paint.js` one picture; `stage.js` where things stand and the camera
- `draw.js` pictures and particles; `sound.js` all sounds, made by code; `page.js` pointer, keys, start

**Test** (`python tools/line.py webnight + view|look|shot ! <command>`, then once `python tools/line.py webnight`):
- `node labs/webnight/make/dry.mjs` plays the page without a browser in seconds, no queue: run it after every change
- `node labs/webnight/make/sim.mjs 6` bots play the rules; `each 3 24 8` lists night by night; `make/try.py '[{},{"lights":14}]'` compares options
- `node labs/webnight/make/play.mjs first night:7:well lost:20 speed` plays the page, pictures in `%TEMP%/webnight/play`
- `python labs/webnight/make/sheet.py "phone_first*"` puts them beside each other

**Render** real things of the game (queues by itself, raw pictures in `%TEMP%/webnight`), then pack:
- `python labs/webnight/make/shots.py <toys | plate | gear | crew:Nib,Pip> <%TEMP%/webnight/name> --size 560x560` (crew 420x420, plate 2200x1000)
- `python labs/webnight/make/pack.py toys crew cat gear plate` writes `pics/` and `make/frames.json`; then build
- What has no picture yet is drawn by `paint.js` in the same style, so the page always runs.
