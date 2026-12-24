# Lanes: many sessions build one game

The owner, 23 Dec 2026: "go all out you have the whole computer to yourself you launch as many sessions as you need continue building the game the pets
all props all effects everything go all out no limits". This page is for every session that builds the game. Your own page is `design/lanes/<lane>.md`.
Where a lane page says something else about commits, helpers or who may change what, **this page wins**.

Lead: session "Monster Ranch lead: all lanes relaunched fresh", id `local_14534148-2b4b-4b9a-8b05-5bcfaa9778ca` (yard lane `lead`, `4ec4065e`). There is only one lead.

## The game in one breath

Pets have real kilograms, from a 20 kg kitten to a 100 t mountain. They leap onto a seesaw, the player shoots into a sky of nine worlds stacked on top of each
other, steers through stars and rings, picks an egg at the top, dives home with it, hatches it, feeds the stars to the pets, who grow and throw higher.
Four pillars: weight is the only power; everything ends in the next launch; pets are bodies, not cards; the game is kind (nothing lost, no paid chance, no pressure).

## Since 24 Dec, 04:00Z: fresh sessions again

The PC stood still on 23 Dec at 19:09Z and was switched off; every session stopped in mid-step. The owner, 24 Dec: "resume development lauch all stalled session fresh and continue go all out". So:

- The stopped sessions stay asleep for good. Never message or wake one by an id you find on a page; reach the others by lane: `python tools/tell.py <lane> "..."` (`--who` lists them). `yard msg lane:...` finds nobody here.
- Your predecessor's brief is `C:\Users\sim\.claude\handoffs\2026-12-24-0400-mania\<lane>.md`; its whole record lies beside it in `records\<lane>.txt` (its own last summary, every step after it, the board's messages). Look there before you guess.
- What was not committed at the stop is safe: `git show refs/backup/stop-2026-12-24:monster_ranch/<path>` shows a file as it was then.
- **Memory is what stops this PC.** On 23 Dec at 19:09Z it stood still for two hours and had to be switched off, with all sessions in it. Since then nothing starts through `tools/slot.py` or a bench without
  room in memory, however long it waits ("waiting for memory" is no fault; do something light meanwhile). A command that ends with **exit code 75 and "ENDED: this PC had ... left"** was ended to save the PC: no fault of yours,
  run it again later or in smaller parts. **One heavy program at a time in a lane.** Never start one outside its queue, never several views side by side, no second Studio.
- **Pictures you open land in your session's record; records of 300 MB froze the app.** Never open a large PNG: `python "C:/Users/sim/Documents/monster ranch/.claude/worktrees/mania/monster_ranch/tools/look.py" a.png [b.png ...]` makes one small JPG of them (`--crop l,t,r,b` for a sharp part), open that. One sheet instead of six pictures.
- Heavy commands always through their queue (`tools/slot.py`, `atelier.py`): they wait while memory is short. Anything longer than a minute runs in the background with a log file.
- **How the queue decides (since 24 Dec, 06:00Z):** a program starts when it fits beside what the running ones will still grow to. It knows what your very command took the last time
  (`python tools/slot.py --sizes`), so the smaller a command, the sooner it starts; whoever came first and waits for memory keeps his room. Light programs (0.3 GB, some seconds: a view of the
  hero, a small lune tool) take `slot.py view` instead of a loop with sleep. `tools/shot.py` takes its places by itself: never several side by side. A test run counts 0.6 GB for each of its `--jobs`: use 1 or 2.
- Finish what your predecessor had in its hands first, then the list of your page.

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
- No uploads to Roblox, no publishing, no downloads or installs, no paid generation (Meshy, ElevenLabs, Suno, Studio `generate_*`), no messages to anybody outside. Studio is one window for all:
  only with the lease and only when your brief says so (films of pets, the ranch check); otherwise write what only Studio can show into your report.
- Heavy commands take a slot: `python tools/slot.py test lune run scripts/test -- <your specs> --jobs 2`. `tools/shot.py` queues by itself. Keep one command under about a minute; split
  longer ones. Never run the full check: the lead does.
- Triangles of a system in two seconds, without a test: `lune run scripts/kit -- --of WorldKaiju [part of a name]` (the system's `Name` in `src/client/init.luau`).
  It prints every recipe with triangles, parts and seconds, names what breaks a limit with WRONG, and the sum against 60,000.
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
