# Neon Stage

A dream world (`design/DREAMS.md`): a night city that is one stage show. It has no floor of its own in the sky; on its day a
floor wears it (`content/Dreams.luau`, `Laws.look`). Everything below the client is recipes, so a new thing is one more entry in `Kit/`.

| Where | What |
|---|---|
| `src/shared/Lux.luau` | light that is painted: tubes with a white core, dark bodies lit from beside them, faces, locks of hair (`blade`), the mark |
| `src/shared/Kit/idol, hair` | the singer in seven parts; `idol_arm` and `idol_tail` are used for both sides, the second one turned by 180 degrees |
| `src/shared/Kit/stage, folk, items, roof` | storeys, stands, screens, records, floor lamps · fans and voices · star, ring, amp, nest · petals and signs of the roof |
| `src/client/Place` | what stands where; the pack the Stack asks for |
| `src/client/Idol` | she turns to the flyer, hops on the beat, sings the height every hundred metres, is sorry when a row of rings breaks, flies along (`Lend`) |
| `src/client/Ceiling` | the floor: round lamps, spotlights that look for the flyer; the way goes through the middle of a lamp |
| `src/client/Roof` | twelve night petals between this world and the next one, which would hang into the night with its daylight; one slides open just in time |
| `src/client/Moments` | light sticks (0.22), choir (0.5), high note (0.72), roof (0.86); on the way home the heart of light sticks |

**Rules that cost time to find**

- Dark things are pieces of light too (`Craft.piece(shape, "Neon", { light = true })`): a dark body of plastic mirrors the sky and turns grey.
- Beams start behind the singer and turn with her. None may cross her face.
- What hangs under the next world's floor reaches 104 studs down. The roof lies at 112, and the singer stays under it.
- A thing that moves along the way must follow it: the way bends, and 22 studs around it stay free.
- One shout at a time: she sings the height only once the title of the day is gone (`QUIET` in `Idol`).
- The top face of the sky is painted half as sharp as its walls. A screen that crosses that edge looks cut (`core/client/Stage/Sky/Painters/neon.luau`).
- Hearts and stars in the floor stand upright for the flyer (`Data.ahead` in `Ceiling`).
- Budget: 60,000 triangles for all recipes together, 320 parts in full. `lune run scripts/kit -- neon/` tells.

**Look at it:** `python tools/shot.py world_neon/<scene> --strip 3 --size 1136x640`. Scenes: `climb`, `dive`, `idol`, `crowd` (her, from the last row), `gallery`,
`poster` (`--strip 0 --size 1024x1024`). **Specs:** `way` (22 free studs, all eight ranches), `sight` (nothing stands before the lens), `client` (parts, moments, words, nothing left behind).

**Flashes:** at most three a second, none with reduced motion (`Calm` in `Ceiling` and `Moments`): spec `flash`; the picture itself is measured by scene `flash` and `python tools/flashes.py`.
