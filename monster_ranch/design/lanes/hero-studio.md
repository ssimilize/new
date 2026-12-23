# Lane `hero-studio`: the place where one makes, collects and shows a hero

Read `design/lanes/README.md` first (it wins), then `design/HERO.md`, above all sections 1, 2, 6, 8, 9 and 10. Model Opus 5.6, effort high (xhigh for the screen itself).

The owner, 23 Dec 2026: "a full character creator for the player character fully customizable ... players should be able to choose from 100s of customization options ... this can be another feature players play for they can collect and earn skin and cosmetics".
Other sessions make the pieces (`hero`, `hero-hair`, `hero-wings`, `hero-fx`). You make everything around them: choosing, colours, saving, owning, finding, wishing, showing off. Without you the pieces are pictures.

**Yours:** system `systems/hero_studio/**` (new: shared rules and text, server, client, tests, preview). Not yours: `packages/Wear`, `core/client/Hero`, `systems/hero` (session `hero`, `yard msg lane:hero`: the figure, and the hero standing in for the doll in ranch, seesaw and flight).

1. **Read**: `core/client/Hero/init.luau` (how a hero is made and changed), `systems/hero/src/shared/{Looks,Wear}`, `systems/hero/tests/pieces.spec.luau`, `core/client/UI/README.md`, `core/server` (profile, requests, rates), a finished pair of server and screen
   (`systems/decor`, `systems/eggs/src/client/Screens/Book.luau`), `systems/toys` (the mirror that opens you), `design/research/cosmetics-2026-12.md`.
2. **Rows.** A list of all pieces made from the files themselves (id, slot, set, tier, channels, name, sentence, how one gets it); sets from `design/hero/sets.json` as data in the game. A new file is a new piece, no line changes elsewhere.
3. **The look as data and as a short code** (12 to 20 letters to share), checked on the server: only pieces one owns, only colours and sliders inside their limits, a broken or old code never breaks a hero. Eight outfits. Saved, with a version. The laziest cheat has a spec.
4. **What others see**: the look goes to everybody near as one short value; their clients make the far hero by themselves, a few milliseconds a frame, the same look only once.
5. **The screen**, one thumb at 568x320 first: the hero stands large and alive on the left, camera flies to the part one is choosing, every tap changes it at once with a small pop and a reaction of the hero; pages Face, Hair, Outfit, Wings, Effects, Motion, Sets;
   pictures of the pieces on **your** hero; filters mine, new, near; four colour channels with ready palettes, finish and pattern; dice with locks; undo; outfits; a card that says how one gets a piece, and one tap makes it a wish whose progress shows on the HUD.
   **Everything can be tried on**, also what one does not own. A picture of a piece may cost at most one small render, made when it comes into view and kept.
6. **The first visit**: 40 seconds from "who are you?" to a hero of one's own (three faces, three hairs, three colours, dice), then straight back to the seesaw. Whoever skips it gets a good one.
7. **Earning** (`design/HERO.md`, section 9): parcels in the flight with the **next piece you do not have** from the set of that world, never chance and never a duplicate; unpacked at home on the ranch with a scene of 4 s; hearts, milestones, wishes, season as further ways.
   Two parcels a day hang where the first hour ends, so that a child has five pieces after its first hour and one whole set after its first week: prove it with `lune run scripts/play -- --minutes 60` and a week of the simulator.
8. **The book** of pieces: shadows with their way, a number that counts up, every tenth pays a pose. **Sets**: three pieces a small effect, the whole one its entrance and aura.
9. **Showing off**: a stage on the plaza where a hero turns in the light and others give hearts (looks only, no ranking that hurts), a photo page with poses, pets and the nine skies, the awakening on a button.
10. English, Spanish, Portuguese; specs for rules, server and the screen played through the interface; ten rounds without a leak; frame cost measured with `c:Costs`.

Show the lead the screen as a picture early (four pages at 568x320 and one at 1280x720), before the server is finished: `SendMessage` to `local_f224f2a0-5494-4a0d-b236-758b1de0b42a`. A screen that looks like every other Roblox menu is not the bar: it should be a place, not a list.

Done: a child makes a hero, finds five pieces in the first hour, sees what it wears on the ranch and in the sky, and others see it too; all of it played through by a spec.
