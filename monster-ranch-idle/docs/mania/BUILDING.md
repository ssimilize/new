# Monster Mania: rules for every work lane

Monster Mania reworks every system of Monster Ranch Idle and adds many new ones. Several builders work at once, each
in their own git worktree. This page is the shared agreement. Your brief says what to build; `PLAN.md` holds the
decisions; `audit/*.md` explains what is weak today and why.

Read first: the project `CLAUDE.md` (patterns, test gotchas), `docs/ARCHITECTURE.md` (contracts), this page, your brief.

## 1. Where you work

- Work only inside your own worktree. Your brief names the commit to start from. Check it with
  `rtk git merge-base --is-ancestor <commit> HEAD && echo ok`; if it is not an ancestor, run
  `rtk git checkout -B <your branch> <commit>` before anything else.
- Edit only the systems your brief gives you. Everyone else's systems you use through their public methods, bus topics
  and hooks. If you truly need a change there, make the smallest one, and list it in your report under "Outside my lane".
- Commit to your own branch as you go (small commits, plain English). Never push, never stash, never switch branches,
  never touch the main checkout or another worktree. Leave no generated files behind (`build.rbxl`, `scene.json`, pictures).
- Commit messages end with a blank line and the attribution line for the model you are:
  `Co-Authored-By: Claude <noreply@anthropic.com>`.
- Never start Roblox Studio, upload anything, call a paid generator or contact any outside service.

## 2. Commands (from your worktree's `monster-ranch-idle/`)

```sh
python tools/ci/test.py Fishing Kitchen   # spec files whose name contains a word, several processes at once
lune run tests "a long test name"         # one test by name
stylua src tests                          # format
lune run tests/lint && selene src tests   # must both be clean
rojo build -o /tmp/lane.rbxl              # must build
```

Run the specs of your lane and of anything that listens to it. Do not run the whole suite; the integrator does.
Split slow work into parts that run at the same time, and keep any script you write under a minute.
If a shell call is refused because "it was changed after review", send exactly the changed form (usually `rtk git …`)
on its own. Read and search with the Read, Grep and Glob tools.

## 3. Files several lanes add to: use your own part file

Never append to the end of a shared list. Create a file named after your lane instead (`Kernel/Parts.luau` merges them;
a duplicate key is an error):

| What | Your file | Returns |
|---|---|---|
| Actions, events, state roots, bus topics | `src/shared/Kernel/ApiParts/<Lane>.luau` | `function(T, Config, V) return { Actions, Events, State = { profile, session, global }, Topics } end` |
| New config module | `src/shared/Config/<Name>.luau` | becomes `Config.<Name>` by itself |
| Dailies, achievements | `src/shared/Config/QuestParts/<Lane>.luau` | `{ Daily = {…}, Achievements = {…} }` |
| Unlock levels | `src/shared/Config/UnlockParts/<Lane>.luau` | `{ Features = { key = level }, Names = { key = "Name" } }` |
| Sounds | `src/shared/Config/SoundParts/<Lane>.luau` | `{ Key = { id, volume, pitch, … } }` (reuse an id already in `Config/Sounds.luau`) |
| Particle bursts | `src/shared/Config/VfxParts/<Lane>.luau` | `{ name = burst }` in the shape of `Vfx.Bursts` |
| Systems | `src/server/ManifestParts/<Lane>.luau` | `{ "SystemA", … }` |
| Controllers, screens | `src/client/ManifestParts/<Lane>.luau` | `{ Controllers = {…}, Screens = {…} }` |
| Spanish and Portuguese | `src/shared/Locale/es_<Lane>.luau`, `pt_<Lane>.luau` | `{ ["English"] = "…" }`, same keys in both |
| Notes for the docs | `docs/mania/lanes/<Lane>.md` | what changed for players, then for code |

Changing an entry that already exists (a schema, an unlock level, a daily) is done where it is.

## 4. What every feature must do

- **Pattern:** Config (data, with a comment on every tuning number) → Logic (pure functions, unit tested) → System
  (server) → Api part → manifest part → screen or controller. Each system file keeps its header (save section, session
  and global state, actions, topics, public API) accurate.
- **Never trust the client.** The server rolls, checks distance, time and cost, and grants. Clients may send timing
  scores, and the most they can win with them is a small shown bonus. Charge or count before any call that yields.
- **Saves:** contiguous arrays, `false` for empty, string keys, never keys made only of digits (`"u" .. userId`), no
  Instances. Raise `Profile.Version` and write `Migrate` when a shape changes. Nobody may lose something they own.
- **Compelling through delight, mastery and surprise.** No loss threats, no "last chance", nothing that punishes being
  away, no paid randomness, no paid timer skips, odds always shown, new things never sold for Robux. A failed try still
  gives something. If a player is offline or has no friends on, there is still a way to do it.
- **Feels alive:** every action answers within 0.1 s with sound, motion and (when it matters) particles; build-up before
  a reveal; bigger moments get bigger shows; other players on the server can see it.
- **Phones first:** everything works by touch at 568×320 (design size 1100×560, scale 0.5). Tap targets at least 44 px,
  text at least 15 px. Also gamepad (`UI/Focus`) and keyboard.
- **Performance:** no per-frame work while nothing is visible, one connection per controller, pooled parts, sounds and
  labels, `Quality.IsLow()/Level()` respected, `Anim.enabled == false` means no camera moves, shakes or flashes.
  Anchored parts, `CanCollide/CanQuery/CanTouch = false` on decoration. Clean up when a player leaves or a screen closes.
- **Text:** one literal or one `string.format` per string, present in your es and pt part files. Short, friendly, no jargon,
  readable for a nine-year-old. Use real Spanish and Brazilian Portuguese, not word-by-word translation.
- **Code style:** like the code around it. Tabs, 140 columns, a header comment per file, comments that explain why.
  No duplicated helpers: look in `Shared/Logic`, `UI/Components`, `Parts/Util` first.

## 5. Shared layers (use them, do not rebuild them)

`PLAN.md` §3 has each one's API: **Crafts** (skills 1–99), **Hype and Frenzy**, **Perfect** (timing grades),
**Stickers**, **Spectacle** (celebrations), **ServerClock** (shared events), **UI kit** (`Paint`, `Button`, `Panel`,
`Widgets`). A layer that is not merged yet when you start is looked up lazily: `ctx:GetSystem("Crafts")` on the server,
`ctx:GetController("Spectacle")` on the client, and everything still works when it is nil.

## 6. Proof

- A server spec (`tests/specs/<Feature>.spec.luau`): the rules, every refusal, the exploits you thought of, saves and
  migration. A client spec (`<Feature>Client.spec.luau`) that plays the feature through real buttons.
- Specs that describe behaviour your brief changes on purpose are updated, never deleted or weakened to pass.
- Look at it: `lune run tools/snapshot/scene <scratch>/scene.json <Screen>`, then
  `node "C:/Users/sim/Documents/monster ranch/.claude/worktrees/mania/monster-ranch-idle/tools/snapshot/render.mjs" <scratch>/scene.json <scratch>/out.png`
  and open the picture with Read. Fix what looks cramped, clipped, empty or dull, then look again.

## 7. Your report (at most 40 lines)

1. What now works, in player terms. 2. Commits and branch. 3. Commands you ran and their exact result lines.
4. Anything not done, not verified or uncertain. 5. "Outside my lane": every edit to someone else's file.
6. Numbers the integrator should put through a balance check. No praise, no plan retelling.
