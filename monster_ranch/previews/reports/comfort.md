# Comfort and signals check, 25 Dec 2026 about 01:35 UTC

Checked: 33 films (previews/film, previews/reports, start_minute, ring fight, pitch), the client code, dry screen pictures.
Verdict: **FAIL** (nr 1, 2, 3). No true strobe seen. No Studio run; findings from code are not seen in play.
Sheet: previews/reports/comfort_colours.jpg.

## Findings, worst first

| nr | what | file:line, or film and second | how bad | smallest cure |
|---|---|---|---|---|
| 1 | With reduced motion on, the camera still flies: every Take and Release blends (0.35 to 1.2 s), no Motion check. Takes whose file never asks: chain init:138, hero_studio Show:487, home Inside:665 and Wake:56, ring Lens:38, story Print:141, toon Climb:80 Float:94 Shot:85, work Evening:183 Rounds:211, tasks Bridge:165 LookOut:97, opening Look:41, pets init:208, ranch Wishes:253 (all under systems/*/src/client) | core/client/Stage/Camera.luau:181-191 (`_cut`) | high: Prefs promises "short fades instead of flights" | in `_cut`: if not Motion, seconds = 0 and a short fade |
| 2 | Hide and seek: "you will giggle soon, move" is told by a breath sound and a buzz only. PC or tablet with sound off gets nothing. The count before it is a tick only | systems/plush/src/client/Seek.luau:148-150; count 167-172 | high: one must react | a picture over her (puffed cheeks) and a count on screen |
| 3 | Camera passes through a big body: the picture goes scene, black, blue within 0.6 s (mean brightness 0.37, 0.20, 0.30, 0.06, 0.32; my block measure: 61 % of the picture over 3 flashes/s) | previews/film/bus2_fight_3.mp4 4.0-4.6 | medium-high; not seen again in the bus4 and bus5 fight films | keep the lens outside bodies; film the same fight again |
| 4 | Flight camera still zooms with speed (68+15*speed, 74+8*speed, start 84) and swings over at the dive | systems/flight/src/client/Film.luau:42, 101, 111-129 | medium | when `reduced`: fixed fov, no swing-over |
| 5 | The reduced-motion switch is "Wild camera" with a rocket. A child who cannot read sees a toggle beside a rocket. Reached by the quilt button, then the gear (the hud page); a second page exists in systems/settings | systems/hud/src/client/Screens/Settings.luau:154-157; systems/settings/src/client/Screens/Settings.luau:114-134 | medium | a small moving picture of the shaking screen beside the toggle |
| 6 | Floor change: dark to white to dark inside a second (mean 0.25, 0.57, 0.21, 0.62; blocks 33 %). Whole picture stays at or under 3 flashes/s | previews/reports/core_loop_play.mp4 40.6 | medium-low | fade the white of the floor change over 0.5 s |
| 7 | Ten weather clouds of one shape, told apart by colour alone. Protan and deutan: several merge (orange, gold; the blues and violets). Tritan: the pinks and reds | systems/hud/src/client/Weather.luau; sheet row 2 | medium-low (collection page) | one small sign on each cloud |
| 8 | Pet coats: round buttons with the same drop icon, only the tint differs; 38 px wide on 568x320 (41 on 844x390) | systems/pets/src/client/Screens/PetCard.luau:210-222 | medium-low (not simulated: no picture) | a mark per coat, Size 44 |
| 9 | Letters under 12 px on a phone: Kit.Label default 11 px (12.0 on 844x390): map "soon" count, "+more" on the ladder, home badge | systems/hud/src/client/Kit/init.luau:435; Screens/Map.luau:176; Kit/Ladder.luau:552; systems/home/src/client/Bar.luau:87 | low-medium | default Tall 12 |
| 10 | Text style "small" is 15 pt, capitals about 10-11 px (estimate 0.7 x size). Text that does not fit may shrink to 9 pt, about 6-7 px | core/client/UI/Label.luau:41; systems/hud/src/client/Kit/init.luau:343 | low-medium | small = 17, floor 14 |
| 11 | Light under a fighter: mine (gold) and friend (cream) differ by lightness only. Mine and foe (blue) stay clear in all three kinds | systems/ring/src/client/Fighter.luau:40-42; sheet row 1 | low | a dashed edge for the friend's |
| 12 | Lightning that does not ask Motion: monsters' own strike (0.1 s, whole picture, one ColorCorrection per effect set, so two could stack) and the thunder weather (every 11-18 s) | core/client/Critters/Kit/Fx.luau:787-800 (set at 841, 1529); systems/land/src/client/Sky.luau:287-291 | low: single flashes | skip when Motion is off |
| 13 | Pitch video: white-out at 25.6 s (one flash, brightness 0.94); red gates sweep past at 47.5 s (saturated red to and fro over about 46 % by block measure) | previews/pitch/pitch.mp4 | low: not the game, but shown to people | soften the white cut before showing it again |

## Flashes in code (whole picture unless said)

| place | length | per second | asks Motion |
|---|---|---|---|
| core/client/Stage/Screen.luau:400-413, all `Fx:Flash` (flight, powers, story, worlds, world_film, world_jelly, hero Awaken) | 0.08-0.4 s | at most 2.9 (0.34 s lock) | top 0.2 instead of 0.85 |
| core/client/Stage/Fx.luau:589-617 wide bright bursts | short | by effect | left out |
| core/client/Critters/Kit/Fx.luau:787-800 | 0.1 s | one per strike | no |
| systems/world_moon/src/client/Weather.luau:69-71 | 0.06 in, 0.7 out | one per 4-7.5 s | yes |
| systems/land/src/client/Sky.luau:287-291 | 0.02 in, 0.6 out | one per 11-18 s | no |
| systems/powers/src/client/Answers.luau:162 one lamp, small | 0.35 s | about 9.5 | no |
| systems/powers/src/client/Hand.luau:7 thin lightning lines | strike | 22 jumps | not checked |
| systems/toon/src/client/Screen.luau:312-317 film screen, faint | film | noise, few percent | not checked |

## What passed

- Every `Stage.Camera:Shake` and `:Kick` goes through core/client/Stage/Camera.luau:332-356, which asks Motion. Roll of a take is zeroed too (line 497).
- Screen flashes are rate limited in one place. Films of bus4 and bus5: per-pixel measure at most 6.6 % of the picture.
- Touch targets of the hud kit are at least 44 px (Kit/init.luau:57, 1358); close ribbon 48x66; core toggle 84x46.
- Hearts (full, empty), power beads, ready and not ready stickers, lights on the ground, map tiles: still readable in all three simulations (sheet rows 3-6).
- I found no good/bad ground told by colour alone in the pictures I had.

## Method and limits

- Flash: films scaled to 160 wide, all frames, relative luminance; flash = opposite changes of 0.1 with the darker below 0.8. Per pixel this also counts moving edges (bus2_owner 50 %, ride_2 27 %), so findings use 16x9 blocks and a look at the frames.
- Films run at 6-60 fps (Studio films mostly low): flicker faster than that cannot be seen.
- Colour: Machado matrices, full strength.
- Not done: sizes measured from code and dry pictures, not on a device; sound-only search was by reading likely places, not every Sound:Play.
