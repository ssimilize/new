# Lane wear: running note

State on 2026-12-24, 23:55Z. A session that takes this lane over reads this first, then `design/wild/lanes/wear.md`.

1. All nine lands have their outfit, seven pieces each: Toon `stillwet`, Jelly `wobble`, Plush `readyornot`, Clay `byhand`, Foil `dontletgo`, Painted `nearlydone`, Film `taketwo`, Fluff `tumbledry`, Moon `fallsup`.
2. Judged by an outsider, once: Toon, Jelly, Plush, all "mend"; mended since, the second judging is open. The other six are seen only by their maker, none in Studio.
3. Beside them: thirteen pieces of the great weathers (scarves of storm, comet, ember, frost, coral; cape of rain, crown of all weathers and so on) and One More, the scarf that grows with the longest row (waits for one call by lane hero or folk).
4. What the champions of the first release wear, one piece each: hats `onepeg`, `ontheminute`, `neverfell` (Toon), `othersock` (Plush), `deephere` (Jelly); `neck/comehereyou`, `hand/notafraid` (Plush); `cape/slowrunner`, `hand/oneintheair` (Jelly). The 18 champions of the other lands: not begun.
5. The eight anime sets have own heads and are mended after their judges. Not seen since: pawcorps, the flight of grandvoyage, the walk of nightschool and ribbonvow, the wave of pilotzero. Second judging open.
6. Effects (aura, entrance, awakening): Toon, Plush, Jelly, Clay seen and measured, but for the entrance of Clay (red). Foil, Painted, Film, Fluff, Moon are written, not seen, not measured: "built" in the table of `systems/hero_fx/README.md`.
7. Found on the 24th: `Shape:Add` leaves painted rules behind (craters, glints, eyes). `lune run systems/hero_wear/tools/lost` names every place, `Small.move` takes the paint along.
8. Specs: `check` (light) was green for every piece before the paint was kept (7); it runs again for the changed ones. The long ones (hero_wear/held, hero_hair/mix, hero/pieces_2 to 8) wait in line `wear` and have not run since the changes.
9. Open: riding pictures in all four sitting poses for the lands but Toon, Plush, Jelly; one picture of all nine; heads told apart at 60 pixels.
10. Tools: `python tools/line.py wear --show`; quick look `zz_look` (README of hero_wear, step 5); painted sheets only after 26 December, 16:58 UTC.

If the computer went off (battery, 24 December about 22:10Z): all code is committed up to adf8b29f. Line `wear` is kept in `build/line/wear.json` (copy `wear.kept.json`); start its worker again with
`python tools/line.py wear`. First of all run `lune run systems/hero_wear/tools/lost` (it had not finished) and give its output to `python build/tailor/keep_paint.py <file>`. Two helpers were
running: one looks at the effects of Moon, Film and Painted, the other mends the end of Clay's entrance (`hero.Shift` stays) and measures Foil and Fluff; start fresh ones, their files are all in.
Lanes studio and folk do not know the nine champion pieces yet: studio puts them into `content/Wardrobe` as champion1 to 3 of toon, plush and jelly, folk lets the champions wear the same.
Next runs for the effects, in this order: byhand entrance_1, aura_1, awakening_1; readyornot awakening_3, entrance_3, aura_3; weigh, then board, for dontletgo and tumbledry; stillwetfx line: fallsup_all, taketwo_all, nearlydone_all.
Not checked since the last commit: `check ceilinglight berryberet otherhalf onesmallstep waxing longwayup sleepyking`. Not looked at: othersock and slowrunner after their mending, hungout, the moon with its craters.
