# Lane hud: running note

1. Done: the cloth kit in nine stuffs, ladder, lights, team, prompt, marks, toasts, ring place, map (M / cross right) with book, photo and settings beside it; felt monsters with glass eyes.
2. Done: photo mode (`Hud.Photo`, cue `Hud.Photo { land, size }`), settings (`Hud.Settings`), large text, keys and pad (`Answer.luau`: a pad chooses what waits for an answer, B is the way out; `Hud:Door`; feel place; no left hand while Roblox's stick cannot move). 44 specs green (hud, hands, hidden), 568x320 to 1024x768 seen in pictures.
3. Seen in Studio once (24 Dec, Play, Release "wild"): kit, team, map, settings in English and Spanish, photo mode with Roblox's own camera. Lane body played with the ladder in Studio the same day: it shows the size. Not seen there: prompt and marks (no ground: Land.Start failed, mended since), pad, large text (read-only in Play), and what was mended after it: veil in photo mode, whole print, words painted first.
4. All packed families have felt outlines with eyes; mudpuff waits for lane pets-last. A new family: `python labs/hud/outlines.py <line>`, then look with `python labs/hud/dry.py felt --size 1280x960 --strip 0`. NOT done: the second look in Studio (line 3).
5. The first evening on 568x320 and 844x390 is being walked through (line of runs `python tools/line.py hud --show`; scene `hud/evening`); then one strip to the lead. `systems/settings` is this lane's now: no More button in the open world.
6. Quick pictures without the queue: `python labs/hud/dry.py <scene> --size 568x320` (kit parts hud_play map settings photo large felt); specs: `--test`.
7. Others: `systems/hud/README.md` first. Reasons for `Hud:Quiet`: fight film dream hold build task have their own rules in `Places.luau`, all others clear the glass.
8. Studio needs "Allow Mesh / Image APIs", or the cloth stays plain colour (words and icons still show). It was on.
9. Minute one (24 Dec): `Hud:Lit(size)`, `Hud:Finger(kind, where?, wait?)`, dark holes for missing lights, `Hud:Heart(size)` and `Hud:Love(where, done)` for wild fights; team row sets a friend down (pin in its pennant); folded lands on the map lie under wool with a needle; seen in pictures at 568x320, not in Studio. Dark hearts over the foe (`Hud:Heart(size, { Left, Got, Over })`), the pulled skip ribbon (place `skip`): ring still has to call the first. Pages of the book `Hud:Weather` and nine `Hud:TrickCard` are ready, lane wild has to open tabs for them; `Hud:Trick` waits for ring, `Hud:Gift` (won clothes) for studio. Map: her ranch as a house, the faces of the others (tap = visit), mornings until a land opens. One mark each for now, today, week. Server side: who is hidden from whom (`Hud:Hidden`).
10. Bag, building and dream doors are built by their lanes with the kit; who wants a new part asks here.
11. 24 Dec 23:55Z: `Hud:Goal` (pointer to the story's goal when out of sight; story calls it), a size without its lights no longer shines, the dark hole shows what would fill it (`shared/Fits`, `dark` scene). Not seen in the game. Open: games asks for a two-paw pin on every "For two" game while `#Hud:Pals() > 0` (`Tasks.Rules.two(land)`).
12. 25 Dec 00:35Z: `Hud:Grow` (the story's finger on her second body is a hint with limits, `shared/Grow`), at home the ladder folds to her own body after 8 quiet s. Specs green (grow 3, hud 34, goal 5); not seen in the game or a film.
13. 25 Dec 01:10Z: a place gives back what a newer thing covered (`places.spec`); under the map one patch per Hill of the tapped
    land (`client/HillRows`, `hills_map.spec`); 'One moment!' and 'Go a little closer.' (ring's lane still has its own five lines).
14. 25 Dec 01:50Z, D166 committed (`people.spec`): `Hud.Hid { by, who, on }` (user ids), 300 hidden then 'full', one face
    shown again from a row (Settings, crossed speaker), Nobody stops call and coming, one 10 s clock for the cards. 'down' at a
    rider's face is in folk's Beside (Mount:Down). Open: an answer within 10 s of her own card is dropped without a word.
15. 25 Dec 04:30Z: pictures that act (`Kit/Acts.luau`), read blind three times: 42, 60, 63 of 87 understood by both readers; the goal of 75 is NOT
    reached (`previews/reports/icons_blind2.md`). Fight and twice drawn new after that, not read again. Settings have a second page 'Easier to
    play' (calm or wild, left hand, tap instead of hold, more time), seen in pictures in four stuffs and three languages at 568x320.
16. Faults of the strict reader (`bugs_client_hud.md`) mended: 1, 4, 5, 6, 8, 9, 10, 11, 13. A page and the photo close when fight, film or hold
    begins; `Hud:Quiet("game")` hides what "task" hides and is never touched by hands(). `Hud:Trick{ Again }` leans in before each question.
17. 25 Dec, order of the lead after the first play: `ctx.UI.Toast` and `ctx.UI.Ask` are hud's own form for everybody (`client/Ask.luau`,
    README "One look"), a page has paper before its cloth, the letter of the prompt keeps off the numbers of the sizes. `look.spec` (9) counts
    the old kit in the open world. Pictures: `previews/reports/hud_questions.jpg`, scenes `ask` and `unpainted`. Not seen in Studio.
18. A pin she runs to stays (row "round buttons and pins that call" of `studio_night_1.md`): it keeps its place until she has not come nearer for
    10 s; only order 9 goes before it (`World.walk`, hud.spec 39). What its owner takes down is gone all the same. Not seen in Studio.
    Green with 17 and 18: core UI 25, WildBoot 5, home together/glass/guests/client, folk, friends, hero_studio client_won, hills_map; on a full
    machine night client needs 390 s and warm touch 533 s (`--limit 1200`). `Hud:Quiet("over")` for ring: only toast, ring and wake stay (places 2).

## Open
- Still the old kit on the glass: `UI.Card` in home/World/Box:99 (becomes `Kit.Card`). The other six places in `look.spec` LEFT stand behind "no Kit".
- `Sides.luau` (Roblox's stick on the right for the left hand) was never on a touch device. Studio, device emulator, before anyone relies on it.
- `Prefs.Taps` works on every kit button that is held; `Prefs.Gentle` (on the server `Settings:Gentle(player)`) is read by nobody yet: each play
  has to ask for it, games will.
- Sizes and lights cannot be judged on a sheet: watch a child in the first evening.
- `bug4_hud`: "control: the camera of who sits behind a friend" is red without any hud code in it (the ride is shorter than the case wants, or
  mount's camera); so the case of the photo behind a friend proves nothing yet. The settings count (147 to 168) did not come again in a
  run of its own with one player: 50 openings, nothing left.
- Two-paw pin on "For two" games while `#Hud:Pals() > 0` (games asked). The evening strip: `previews/reports/hud_evening.jpg`, a real play
  from before these mends.
