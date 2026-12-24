# Lane wear: running note

State on 2026-12-24, 23:05Z. A session that takes this lane over reads this first, then `design/wild/lanes/wear.md`.

1. All nine lands have their outfit, seven pieces each: Toon `stillwet`, Jelly `wobble`, Plush `readyornot`, Clay `byhand`, Foil `dontletgo`, Painted `nearlydone`, Film `taketwo`, Fluff `tumbledry`, Moon `fallsup`.
2. Judged by an outsider, once: Toon, Jelly, Plush, all "mend"; mended since, the second judging is open. The other six are seen only by their maker, none in Studio.
3. Beside them: thirteen pieces of the great weathers (scarves of storm, comet, ember, frost, coral; cape of rain, crown of all weathers and so on) and One More, the scarf that grows with the longest row (waits for one call by lane hero or folk).
4. What the champions of the first release wear, one piece each: hats `onepeg`, `ontheminute`, `neverfell` (Toon), `othersock` (Plush), `deephere` (Jelly); `neck/comehereyou`, `hand/notafraid` (Plush); `cape/slowrunner`, `hand/oneintheair` (Jelly). Studio and folk know them. The 18 champions of the other lands: not begun.
5. The eight anime sets have own heads and are mended after their judges. Seen again on the 24th and good: pilotzero, pawcorps, ribbonvow, grandvoyage. Not yet: moonpatrol, setpoint, nightschool, the walk of ribbonvow, the wave of pilotzero.
6. Effects (aura, entrance, awakening): Toon, Plush, Jelly, Clay seen and measured, but for the entrance of Clay (red). Foil, Painted, Film, Fluff, Moon are written, not seen, not measured: "built" in the table of `systems/hero_fx/README.md`.
7. Paint: `Shape:Add` leaves painted rules behind (craters, glints, eyes). `lune run systems/hero_wear/tools/lost` names every place; `Small.move` and `Small.join` take the paint along. All places are mended, two pieces named by the tool (berryberet, tapedfingers) copy it by hand.
8. Specs: `check` (light) is green for every changed piece. The long ones (hero_wear/held, hero_hair/mix, hero/pieces_2 to 8) wait in line `wear` and have not run since the changes.
9. Open: riding pictures in all four sitting poses for the lands but Toon, Plush, Jelly; one picture of all nine; heads told apart at 60 pixels.
10. Tools: `python tools/line.py wear --show`; quick look `zz_look` (README of hero_wear, step 5); painted sheets only after 26 December, 16:58 UTC.

To start again after a stop: `python tools/line.py wear` in the background (one worker, the list is kept in `build/line/wear.json`). Two helpers mend and measure the
effects: one Moon, Film and Painted, the other the end of Clay, Foil and Fluff; what they have not said is seen stands in `BUILT` of `systems/hero_fx/tools/table.py`.
Next runs for the effects: byhand entrance_1, aura_1; readyornot awakening_3, entrance_3, aura_3; board, then measure, for dontletgo and tumbledry; fallsup_all, taketwo_all, nearlydone_all.
Not looked at since they were mended: othersock, slowrunner, comehereyou, the washing of Fluff, the moon with its craters, the paint of (7), the rim of the hats.
