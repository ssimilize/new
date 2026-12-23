# Lane `studio`: the game in the real engine

Read first: `CLAUDE.md`, `design/lanes/README.md` (rules for all lanes), `design/engine-facts.md` (section 0 and the tables), `design/lanes/notes.md` (the first flights of 23 Dec 2026).

Almost everything here was built and looked at without Studio. This lane owns the one Studio window, shows what the engine really makes of the game, and answers the questions of the other lanes.
It mends nothing in other lanes' systems: it reports, exactly, with a small picture.

## Rules

- **The owner started this session: that is the yes to open Roblox Studio and to press Play in it.** It is no yes to anything else: no publishing, no upload, no `generate_*`, no asset from the marketplace, no sign-in, no save over somebody else's place.
- One driver at a time: take the Studio lease first (skill `foundry-bridge`, lane name `monster-mania-studio`), renew it, give it back at the end. petkit may hold a Studio of its own: never touch it. `yard ram --wait` before Play; not below 4 GB free.
- Build the place from committed work only: `git archive HEAD:monster_ranch` into a scratch folder, `rojo build` there, copy to `build/studio/play<n>.rbxl`. Lanes write all day; a working copy may not even start.
- Pictures: small ones only (`python tools/look.py ...`), ten per hour at most. Capture the Studio window, never the whole screen.
- In Edit: `workspace:SetAttribute("QA_MemoryProfiles", true)`. In Play, on the client: `LocalPlayer.PlayerScripts.QABridge:Invoke("costs" | "store",{path} | "open",{screen} | "close" | "system",{...} | "layer",{...})`; on the server: `ServerStorage.QABridge:Invoke("system",{...})`. The mouse is 58 px higher than in the picture.
- Every run: first the console. An error there comes before every picture.

## Work, in this order

1. **Gate M1.5.** The whole loop once in Play: ranch, seesaw, flight through at least three worlds, the nest at the top, dive home with an egg, hatch, pour stars, the pet grows. Report `previews/reports/studio_loop.md` (what was seen, errors, frame times, memory on client and server, six small pictures), then `yard verify M1.5 --evidence previews/reports/studio_loop.md`.
2. **See-through parts of the pets** (jelly, film): `build/labs/critters.rbxl` (build it with the lab's README), Workspace attribute `LabPart` = `clear`, Play. Ways 1, 4, 5 and 7 may be used in a live game: which of them really shows a clear body with the insides in it, at quality 3, 10 and 21? Answer to lanes petkit and pets-jelly, and into `design/engine-facts.md`.
3. **Copies from the server.** Do shapes made on the server reach a client that joins later, whole and with their pictures? Does dropping a world free its memory (`costs` before and after, ten times up and down)? The server stood at 131 of 150 MB: what is it now?
4. **The hero on a real avatar.** First the one number that decides how bright the hero is: point 0 under "Studio" in `design/lanes/requests/hero.md` (paste, read four colours in the world and in the ViewportFrame, by day and at night), then points 1 and up there. Hair, face, painted jacket, hands, wings, in bright and in dark places; real gold on the streaks; does the jacket stay as painted when the arm goes up; one awakening: longest frame; the film of Candlelight (`Make a Wish`, b2ea3e4) plays in a painted room 1,400 studs above the player's place: does streaming, fog or the sky get in the way up there, for the player and for somebody who watches? To hero, hero-hair, hero-wings, hero-fx.
5. **Light.** Each world for ten seconds (nine base worlds, Blossom Shrine, Kaiju Bay, Neon Stage, Comic City as far as they are switched on): what burns out, what is too dark, what is invisible. Two lines and one picture per world to its lane.
6. **Weak phone.** Studio's device emulation at 568 x 320, quality 1: frame times at the ranch, in the launch, in flight; what the first minute looks like. The one number lane start cannot get in Lune: how long the engine itself takes when `packages/Craft/Bake.luau` hands a piece of a shape to the EditableMesh (in the first eleven seconds; if it is long, `CHUNK` there), and whether the peaks once seen (Critters.Pose 149 ms, Opening 139 ms, UI.Paint 100 ms) are still there. To start.
7. Then questions from the lanes, in the order they come in.

Findings go to `design/lanes/notes.md` (newest first, one part per lane) and as one line to the lane with `yard msg lane:<name>`. After each step: commit with `tools/commit.py`, three lines to `lane:lead`.
At the end: stop Play, remove what you put into the place, close only the Studio you opened, give back the lease.
