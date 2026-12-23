# Comic City

A dream world (`design/DREAMS.md`): a city that is one comic. The masked comet, our own hero, stands on a tower of panels; its suit has the
colours a comic is printed in: cyan, pink, yellow.

| Where | What |
|---|---|
| `src/shared/Ink.luau` | how things are printed: `Ink.make` gives flat colour, a hard edge between light and shade, print dots in the shade and an ink line around; letters, bangs, rays, masks, punched pages |
| `src/shared/Kit/heroes` | the comet in four parts (body, head, arm, cape), the small ones, standing and flying |
| `src/shared/Kit/city` | storeys with panels, bangs, open books, houses on clouds, pages as high as houses |
| `src/shared/Kit/paper` | panels of the floor, the page with a hole and its plugs, bubble, blot, the artist's hand |
| `src/client/Place` | what stands where; every ring makes its word |
| `src/client/Comet` | turns to the flyer, throws its fist up at a ring, flies along on the way home (`Lend`) |
| `src/client/Pages` | the floor and the lid: round pages; a star is punched out of the panel the way goes through. The lid keeps the next world's floor out of the picture |
| `src/client/Moments` | pages (0.2), bubbles (0.44), artist (0.7), lid (0.86); on the way home the escort |

**Rules**

- The ink line is a second skin and doubles every triangle. Save on what nobody sees (small limbs, backs), never on a head's outline.
- `more` in `Ink.make` is flat drawing without a line: eyes, letters, art. It must lie clearly above the skin (`lift`, `deep`), or its edge frays.
- What a bubble says comes from the flight itself (`Moments.Flight`, filled in `init`): hit, row broken, long row, or else that it is fast. One shout, once the title of the day is gone: more cannot be read in two seconds. Every line is in `Text.luau` in Spanish and Portuguese.
- The lid's page moves to where the way comes through (`shift` in `Pages`): up there it is not on the circle of the floor.
- Panels, plugs and the tower have drawings on top as well: that is what one sees on the way home.
- A bang in the air is flat, so it turns to the flyer all the time (`face` in `Place`). What is seen from every side carries no word: "WOW!" upside down is "MOM!".
- Own heroes only: no known mask, letter on a chest, city, sound word in a known form.

**Look at it:** `python tools/shot.py world_comic/<scene> --strip 3 --size 1136x640`. Scenes: `gallery` (heroes, items), `city`, `paper` (pages, floor, hand), `climb`, `dive`, `poster` (`--strip 0 --size 1024x1024`).
**Specs:** `way`, `sight`, `client`, as in `systems/world_neon`.

**Flashes:** at most three a second, none with reduced motion (`Calm` in `Pages`): spec `flash`; the picture itself is measured by scene `flash` and `python tools/flashes.py`.
