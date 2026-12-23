# Lanes: many sessions build one game

The owner, 23 Dec 2026: "go all out you have the whole computer to yourself you launch as many sessions as you need continue building the game the pets
all props all effects everything go all out no limits". This page is for every session that builds the game. Your own page is `design/lanes/<lane>.md`.
Where a lane page says something else about commits, helpers or who may change what, **this page wins**.

Lead: session "Game pets, props, and effects", id `local_826babd0-cb84-4b34-ae75-0c2f7a5f909d` (yard lane `lead`). There is only one lead.

## The game in one breath

Pets have real kilograms, from a 20 kg kitten to a 100 t mountain. They leap onto a seesaw, the player shoots into a sky of nine worlds stacked on top of each
other, steers through stars and rings, picks an egg at the top, dives home with it, hatches it, feeds the stars to the pets, who grow and throw higher.
Four pillars: weight is the only power; everything ends in the next launch; pets are bodies, not cards; the game is kind (nothing lost, no paid chance, no pressure).

## Where and how

- Folder: `C:\Users\sim\Documents\monster ranch\.claude\worktrees\mania\monster_ranch`, branch `monster-mania`. All game lanes share this one tree. Never build in
  `monster-ranch-idle/` (the old game and the pet workshop), never `git stash`, never switch branches, never reset.
- Start Bash commands with `cd "/c/Users/sim/Documents/monster ranch/.claude/worktrees/mania/monster_ranch" && export PATH="$HOME/.rokit/bin:$PATH" && ...`
- A hook rewrites `cat`, `grep`, `ls`, `find` in Bash and such calls may be refused. Read with Read, search with Grep and Glob; Bash is for lune, python, stylua, selene, git.
  Python writes files with `encoding="utf8", newline="\n"` and prints ASCII only.
- First thing: `yard iam <lane>`, then `yard checkin "<what you do>"`; again when that changes. `yard who` shows the others.
- **Your folders are yours** (your lane page names them); your first edit claims them. Everybody else's are not.
- **core/, packages/, content/, scripts/ are shared.** You may add to them: something new, small (up to about 60 lines a time), that changes no signature and no behaviour anybody
  uses. Read the file again right before the edit, run its spec (`-- Critters`, `-- UI`, `-- StageFx` ...), commit it at once by itself. Anything larger: write it in
  `design/lanes/requests/<lane>.md` (exact change, why, what you use meanwhile), go on with a stand-in. The lead reads those files.
- **Commit your own files after every finished step, at least once an hour**: `python tools/commit.py "What changed" <your paths>`. A usage limit can stop all sessions without
  warning; what is not committed is hard to pick up. Never commit something that breaks other people's tests. Never push.
- No uploads to Roblox, no publishing, no downloads or installs, no paid generation (Meshy, ElevenLabs, Suno, Studio `generate_*`), no messages to anybody outside. Studio belongs
  to the lead: write what only Studio can show into your report.
- Heavy commands take a slot: `python tools/slot.py test lune run scripts/test -- <your specs> --jobs 3`. `tools/shot.py` queues by itself. Keep one command under about a minute; split
  longer ones. Never run the full check: the lead does.
- You may use up to two helpers at a time (Agent tool) when pieces are truly independent. State model and effort: `yard-builder` (sonnet, high) for clear pieces,
  `yard-builder-hard` (opus, high) for hard ones, `yard-verifier` (sonnet, high) for a fresh pair of eyes. A helper gets one folder of its own. You answer for its work.
- Do not ask the owner anything and do not stop to report half-way. Decide in the spirit of the pillars, write the decision down (`fathom decide` from PowerShell, or your README), go on.
  Only if you truly cannot go on, message the lead (`SendMessage` to the id above) with one precise question, and work on something else meanwhile.
- When your context is compacted, read this page and your lane page again.

## Read first

`ARCHITECTURE.md`; `design/DIRECTION.md`; `design/CLIENTS.md`; `design/CORE_LOOP.md` (the parts you touch); `design/COMPASS.md`; the READMEs of `core/client/{Stage,UI,Critters,World}`
and `packages/Craft`; `tools/snapshot/README.md`; `design/engine-facts.md`; what the bible says about your systems (`design/fathom/systems.json`, `design/BIBLE.html`,
`fathom ask "<question>"` from PowerShell); then the finished neighbours as examples of the hand we want: `systems/seesaw`, `systems/pets`, `systems/flight`, `systems/world_toon`.

## Traps

- In the mock `os.clock()` is game time; for script time use `c:Costs`. `task.wait()` without a number hangs a spec: `task.wait(0.05)`. `c.world:Run(fn)` returns a thread.
- Lune's own `CFrame.lookAt` gives a transposed rotation: in client specs and scenes use `c.globals.CFrame.lookAt`.
- Actions are rate-limited: `h:Advance(2)` between two calls. HUD ids are shared: begin yours with your system's name. Recipe names are shared: `<world>/<thing>`, unique over all systems.
- After a new `src/client`, `src/server` or `src/shared`: `lune run scripts/project`, commit `default.project.json` in the same step (it is generated: on a conflict run it again).
- **The engine is not the picture tool** (`design/engine-facts.md`, section 0, from the first plays in Studio). Neon burns out: things of the kit are dimmed by themselves, hand-made
  parts take `Craft.Glow.colour(colour)`, and a shape that must be read (star, letter, face) has a solid body with a thin rim of Neon. A box that takes its width from its content needs content
  with a width of its own (`c:Problems()` now says "layout: ... has no width"). Scripts may not write `LightingStyle`, maps of a SurfaceAppearance or `MeshPart.MeshContent`.
- **A call into another system must never stop yours**: it may not be there yet. `local Eggs = kernel:Get("Eggs")`, `if Eggs and Eggs.Land then`; around a moment that pays the player, `pcall`.
- A new sound needs its row in `tools/listen.md`; every player text needs Spanish and Portuguese in your `Text.luau`; recipes stay under 60,000 triangles a system and world.

## The bar

"Fine" is not the bar. A still of any moment could be the store picture, and something surprising happens every few seconds. For everything you make: draw a scene
(`python tools/shot.py <scene> --strip 6`), open the picture, say what is ugly, dull, empty, unreadable or cut off, fix it, draw again; four rounds for what a player looks at
longest, three for the rest, also at 568x320. One thing that makes a child laugh is worth ten correct ones. Big beside small, faces everywhere, everything answers a touch in its frame.

Done is: rules spec, server spec with the laziest cheat in it, client spec that plays it through the interface; three languages; ten rounds without a leak; budgets kept;
scenes looked at; README true; `stylua` and `selene` clean; committed.

## At the end

Finish everything on your lane page, then the "Then" list. Your last message is the report, at most 25 lines, plain words: what a player can now see and do, what is proven (numbers), what is
weak, what only Studio or ears can judge, what you need from the lead, the three pictures to look at first (full paths).
