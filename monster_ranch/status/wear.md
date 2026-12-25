# Lane wear: running note

State on 2026-12-25, 01:15Z. A session that takes this lane over reads this first, then `design/wild/lanes/wear.md`.

1. All nine lands have their outfit, seven pieces each: Toon `stillwet`, Jelly `wobble`, Plush `readyornot`, Clay `byhand`, Foil `dontletgo`, Painted `nearlydone`, Film `taketwo`, Fluff `tumbledry`, Moon `fallsup`.
2. Outside judges: Toon PASS, Jelly PASS (what they still wished for is done: cape in three layers, skirt with round lobes; pictures wait). Plush mended since its second judge (tail), third one open. Clay and Painted mended once, second judge open. Foil, Film, Fluff, Moon: seen only by their maker.
3. All 27 champions have a piece of their own (`design/hero/champions.md`); lanes studio and folk have the ids. Seen in the game picture and good: all but Deep Breath, Only Joking, From the Top, No Hurry, One, Two, Four (in line `wear`, look_champs8).
4. Beside them: thirteen pieces of the great weathers, and One More, the scarf that grows with the longest row (waits for one call by lane hero or folk).
5. The eight anime sets have own heads and are mended after their judges. Seen again and good: pilotzero, pawcorps, ribbonvow, grandvoyage. Not yet: moonpatrol, setpoint, nightschool; the low flames of limitbreaker (look_lb).
6. Effects (aura, entrance, awakening): Toon, Plush, Jelly, Clay seen and measured, but for the entrance of Clay (red). Foil and Fluff: their drawings seen, good; not yet the films. Painted, Film, Moon are written, not seen, not measured: "built" in the table of `systems/hero_fx/README.md`.
7. Words: the language review of the 25th is in for all four systems, Words spec 4 of 4. New own names asked of studio and hero (Limit Breaker, King of Shadows, Lost in Yellow, Splinter, Lick of the Titans, STARSTORM). `python build/tailor/untold.py` names a piece without Spanish or Portuguese.
8. Specs: `check` (light) is green for every changed piece, hero_wear/held 24 of 24. In line `wear`: hero/pieces_2 to 8, hero_hair/mix_1 to 4 and acts, the effects' own ones.
   Hair: 69 heads, their outlines measured (`systems/hero_hair/tools/outline`); five new ones nobody can mix up: Up Periscope, Hairlift, Early Bird, Evergreen, Gift Wrapped (checks green, not seen in the game picture yet). Two more: Any Questions?, Do Not Lick. The small round bobs are alike by themselves, but whole outfits are not: no two of 40 nearer than 0.78 (`outline sets`, build/shots/hero_outline_sets.png).
   The pages of all nine lands say what is built.
9. Open: riding pictures in all four sitting poses for the lands but Toon, Plush, Jelly; one picture of all nine; the pictures of the five new heads (look_hair1); entrances and awakenings beside a hill.
10. Tools: `python tools/line.py wear --show`; quick look `zz_look` (README of hero_wear, step 5); painted sheets only after 26 December, 16:58 UTC.

To start again after a stop: `python tools/line.py wear` in the background (one worker, the list is kept in `build/line/wear.json`); `python build/tailor/first.py "<words>"` moves runs to its front.
Order: judge Plush, Clay, Painted, then Foil, Film, Fluff, Moon (fresh `see.sh <set> sheet back poses flight` first; brief `build/tailor/JUDGE_LAND.md`), then the films of the effects land by land.
