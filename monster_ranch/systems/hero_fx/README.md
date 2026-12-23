# Hero effects

Auras, trails, footsteps, entrances and awakenings of the player's hero. Looks only: nothing here changes weight, height, stars or luck.
Every set tells **one idea** in all of its effects (`design/hero/sets.json`), and every effect is a small story with drawings in it, not coloured light.

## How a piece is played

| Slot | Played with | Notes |
|---|---|---|
| `aura`, `trail`, `steps` | `hero:Effect("aura/surge")`, `effect:Stop()` | runs until it is stopped; follows her on the ground and in the air |
| `entrance` | `hero:Effect("entrance/surge")`, stop it after `piece.seconds` | the piece hides her itself (`hero:Show(0)`) and lets her out when the moment has come; place her first |
| `awakening`, the film (6 to 8 s) | `hero:Awaken("awakening/surge", { film = true, say = NAME })` | camera, dark, sound, name; told in a painted room far above her place (`Build/Away`), her place stays |
| `awakening` in the flight (1.6 s) | `hero:Awaken(Versions.of(piece, "flight"))` | no camera, no room, nothing in front of her |
| `awakening` of others (about 2 s) | `hero:Awaken(Versions.of(piece, "far"))` | at most 40 particles |
| quality 1 or 2 | `Versions.of(piece, as, quality)` | same idea and drawings, fewer particles |

`Versions` is `systems/hero_fx/src/shared/Versions.luau`; `piece` comes from `hero.Make.piece(path)`.

## Files

- `src/shared/Wear/<slot>/<set>.luau` the pieces; a new file is a new piece everywhere (book, parcels, specs).
- `src/shared/Build/` what they are built from: `Toon` (drawings: flat cards with a rim, bodies with ink and tones, flip books), `Ease`, `Room` (a painted dome with a floor),
  `Away` (the place far above, cameras, the name), and the things of one set (`Candle`, `Kittens`).
- `src/shared/Text.luau` names and sentences in Spanish and Portuguese.
- `src/shared/Preview.luau` what the scenes in `preview/` share.
- `tools/film.luau` a strip of a scene in seconds, without a browser: `lune run systems/hero_fx/tools/film surge_wish 4 420` writes `build/shots/fx_surge_wish.png`
  (`FX_SKY=day|pale|night`). It shows shapes, timing and sounds; for the real light use `python tools/shot.py hero_fx/surge_wish --strip 4`.
- `tools/weigh.luau` which drawing costs how many triangles: `lune run systems/hero_fx/tools/weigh aura/surge`.
- `tools/measure.luau` the budgets, played: every spec in `tests/` is one line. `FX_ONLY=surge FX_SAY=1 lune run scripts/test -- hero_fx` measures one set and prints the numbers.

## Budgets (measured by the specs)

Own hero 150 living particles, others 40; one light without shadow; two trails; one beam; three qualities; at most three flashes in a second; nothing left ten seconds after the end.
Triangles of an effect, own / others: aura 9,000 / 6,000, trail and steps 5,000 / 3,000, entrance 16,000, film 40,000, short awakenings 9,000.

Colours: what is drawn here shines by itself, and the light of the worlds makes pale colours paler. `Toon.fit` takes that back, so one sees what was painted (`preview/swatch`). Paint a cream as a cream.

## The pieces

State: built, judged (by this lane, by day and night), passed (by the lead).

| Set | Slot | Name | Tier | What happens | State |
|---|---|---|---|---|---|
| surge | aura | Little Lights | 2 | five candles with faces hop after her, blow each other out by accident and light each other again | judged |
| surge | entrance | Lit | 2 | a fat candle falls, gets a flame, burns down, she stands cheering in the wax | judged |
| surge | awakening | Make a Wish | 4 | her flame goes out, giant eyes in the dark; she lights one small flame and is the candle on a birthday cake of giant kittens, who cannot blow her out | judged |
