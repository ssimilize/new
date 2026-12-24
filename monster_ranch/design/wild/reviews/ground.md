# Review: ground

The way: riding for an hour through toon, plush and jelly, from kitten to hill and back, by day and night, on a phone.
All of it is read, nothing was seen in the engine. Times are from a small `lune` probe on this PC; what a phone makes of them is an
estimate and says so. Line numbers are of 24 December, some of these files are being worked on.

## Findings, the worst first

### 1. A house is solid but drawn as small as a kitten, or not drawn at all (wrong, often)

`systems/land/src/client/Stream.luau:258-266` and `:336-344`, `core/client/World/Life.luau:112-121`, `:169-185`, `:256-260`

When a thing changes its size, `Stretch` writes the OLD size at once and leaves the new one to Life's step. Life skips whatever is behind
the camera or further away than `(90 + 9 * size) * 0.55` (quality 1: about 124 studs for a thing of 15, which Stream shows up to 390),
and after 0.45 s Stream calls `Stop`: the right size is never written. Borrowed lights fly home after 90 s, mostly behind her, so this
happens all the time; a thing that grows back after the pocket stays at 3 % (invisible), while Mount's walls have the right size.
**Mend:** in `Handle:Stretch` write at once also when `row.rate == 0` (`if not row.stretched or row.rate == 0 then`).
**Lane:** engine (Life); land knows the case.

### 2. Riding on a horse stutters about once a second (slow; how much on a phone is unproven)

`systems/land/src/client/Drawn.luau:41-70`, `:73-102`, `systems/land/src/shared/Config.luau` (`DRAWN`)

A horse runs 60 studs a second, the drawn ground lies in squares of 128: with the smallest reach (130) that is one to two new squares a
second for as long as she rides, each a live mesh, a bake and a `CreateMeshPartAsync` (2,000 triangles on average, 4,400 at most).
`design/engine-facts.md` 124-125 has 14 + 16 ms for the two and a spike of about 23 ms each; slices do not help, the engine does it whole.
From a hill's back the reach grows by up to 160, so each change kitten to hill lays a ring of squares and throws it away again.
**Mend:** measure one ride in Play; then at quality 1 no drawn ground above kitten size (the terrain is there), or keep squares until `reach * 2`.
**Lane:** land.

### 3. A hitch the first time she comes near Plush or Jelly (slow; size on a phone estimated)

`systems/mount/src/client/init.luau`, `built` (near line 324)

All rows of a land get their walls in one frame: 429 rows in Jelly, 399 in Plush. The probe needs 24 ms and 16 ms for the first time and
2 to 5 ms for each later one; a phone is some four to six times slower, so about 100 ms once in each land.
**Mend:** put the rows in a thread of its own with a slice of 1 ms a frame, the nearest first; it begins 260 studs before the border, that is time enough.
**Lane:** body.

### 4. At the outer edge the world ends and nobody turns her back (wrong)

`systems/land/src/shared/Ground.luau:207-213`, `systems/land/src/client/init.luau`, `cloud` (`Fold.back` is nil there), `systems/mount/src/client/init.luau` (no border)

In the west of Plush and the south of Jelly the ground falls to -150 within 60 studs of the edge (probe: 120, 82, -69, -150). The water
counts as 0 everywhere, so she swims on; terrain is written to 64 studs beyond the edge only, after that she swims in the empty sky, as far as
she likes (the server believes places up to 20,000).
**Mend:** in `cloud()` the same throw back when `max(|x|, |z|) > Lands.HALF + 40` and she is not busy and not in a room.
**Lane:** land.

### 5. The far hills can be missing for the whole visit (wrong; how often is unproven)

`systems/land/src/client/init.luau`, `shell` and its `task.delay`, `systems/land/src/client/Mesh.luau:18-19`, `systems/land/src/client/Drawn.luau:56-69`

A client holds about eight live meshes, the ninth is nil. Five seconds after the start the shell asks for its four, while Critters builds up
to four bodies, Kit bakes one, the drawn ground one, and heroes are sewn. If it gets nil, the `assert` ends the thread and nobody asks again:
behind the streamed terrain there is nothing. A square of drawn ground that fails stays bare until she has left it.
**Mend:** try the four tiles again after 2, 4 and 8 s; store no `false` for a square that failed, only for one that is empty.
**Lane:** land.

### 6. A bake that fails takes one of the eight mesh places away for good (slow, rare)

`systems/land/src/client/Mesh.luau:18-43`

Any error between `CreateEditableMesh` and line 43 (a full memory, a bake that says no) leaves the live mesh behind; after a few of them
no monster, no thing and no ground can be made on this client. `packages/Craft/Bake.luau:134-153` does it right.
**Mend:** the same `pcall`, `mesh:Destroy()`, `error` as there.
**Lane:** land.

### 7. It rains and lightning flashes under the ground (wrong)

`systems/hills/src/client/Cave.luau` (`Go`), `systems/jelly/src/client/Hall.luau` (`_build`, `Clear`), `systems/land/src/client/Sky.luau:185-190` (only x and z), `:240`

What falls from the sky hangs on the camera and stops only for rooms that have told `Land:Roof`. Mouse holes, hats, homes and the Lining do;
the Hollow of a Hill and Under the Bell do not, so rain, snow and fireflies fall in there with full sound.
**Mend:** one `Land:Roof(id, { x, z, r, low, high })` when I go in, `nil` when I come out. The flash at `Sky.luau:245` should ask `Roof.inside` too.
**Lane:** hills (Cave), tools (Hall), land (the flash).

### 8. In the mouse hole "piano" the floor of the last room is water (wrong, small)

`systems/jelly/src/client/init.luau`, `under` and the end of `step`; `systems/tasks/src/shared/Config.luau:599`

`under` never asks whether she is below the land. The last room of this hole lies under the lagoon (probe: ground -10 to -14 from 80 studs on), so for
Jelly she swims: a jump in time throws her against the ceiling of the burrow, and the wave of the cow lifts her there every 240 beats.
**Mend:** in `step`, after the hall: `if at.Y < -60 then bouncer:Step(dt) return end`, and the same question in `Mount.Landed`.
**Lane:** tools.

### 9. Kitten to hill throws all grass away in one frame (slow, size unproven)

`systems/land/src/client/Grass.luau:78-89` (`clear`), `:287-291`

`clear` drops every tuft at once: up to 196 on a weak phone, 784 and 1,444 on the others. The shelf takes 24 of a kind, the rest is destroyed.
Putting them back is sliced, taking them away is not; the same happens when the quality changes, just when the phone is already slow.
**Mend:** hand the old slots to a list that is emptied within the same time as `todo`.
**Lane:** land.

### 10. Relief is worked out four times a second where none is allowed (slow, small, unproven)

`core/client/World/Kit.luau:801-848`

At quality 1 no relief is allowed, yet `_coats` still asks every placed thing for its pivot and distance in one frame, some hundred of them.
**Mend:** `if not allowed and not self._anyNear then return end`, and note when the last one was stripped.
**Lane:** engine.

## Sound

1. **She cannot fall through the ground.** Mount never uses the physics of the engine: her height is the same function and the same 4 stud grid as the terrain and the server; terrain that has not streamed changes nothing. In a room whose floor is not there yet she waits where she was put; 200 studs below it she is put back.
2. **What is built near her goes again.** Stream, Kit (shelf of 24, recipes gone after 180 s), Lamps, Glitter, Hound, Critters with their bodies and painted coats, Wild's bodies and balls, Cord, Swap, Lining, Hall, Jar, Hole and Cave all destroy or give back what they made; I found no table and no connection that grows with the hour. Not read, or only searched: Critters' Looks, Wear, Sparks and Stuffs/Recipes, Toon's Bell, Prints and Tells, Wild's Bowl, World/Skins.
3. **Seams and quality.** Lands are blended over 34 studs with the same numbers on both sides. Quality goes down after 5 bad seconds and up again after 20 good ones, with 180 s of grudge; critters, stream, grass and drawn ground follow both ways.
4. **Rooms do not meet.** Burrows at -240, the Lining at -330, the Bell at -400; none lies in the reach of another one's test.
5. **Already being mended while I read:** walls of a thing that was pocketed or has grown back, and of parts on a thing that changes its size (`again`, `goes`, `thingSized` in Mount's client, not committed yet). Read once, it closes both orders of the two messages.
