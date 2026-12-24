# Review: arrival (from Play to the first ride and the big one on the bridge)

Read on 24 Dec 2026, working tree of that afternoon. Only read, nothing run but one probe of `Land/Ground`. "Unproven" = the code allows it, nobody has seen it.
Paths: `story` = `systems/story/src`, `mount` = `systems/mount/src`.

## Findings, the worst first

**1. If the film breaks once, she has no control until she leaves the game.** Lane: start (story)
`story/server/init.luau:436-438` takes her, only `:397-406` (Seen "mama") gives her back; `story/client/init.luau:155-164, 364-376, 472-504`.
The server holds her busy "film" with no time limit, and only this client's film can end that. `begin()` is the last of about twenty constructors in `WhenReady`, so an error in any of them (a bed, the lion, the
bay) means no film and no `Seen`; an error in `minute:Step` repeats every frame and `skip:Step` below it is never reached, so Skip is dead as well; `seen()` gives up after five tries. The path is proven, a trigger is
unproven (I found no line that throws in a normal run).
Mend: on the server, after 150 s of film, do what `Seen` does. On the client: step `skip` before `minute`, call `begin()` first or in its own `pcall`, let `seen()` ask until it is heard.

**2. The film ends and she looks at an empty meadow; the gold, the Baron and the bridge are out of the picture to her left.** Lane: start (story)
`story/client/Minute/init.luau:209-211` (the carry has no rotation), `mount/client/init.luau:914` (yaw 0 from it), `:694-700`, `mount/client/Eye.luau:130-133`; `story/server/init.luau:398-404` (Put without `r`).
Yaw 0 is north. From SNEEZE (143, 378) the first gold (131, 376) and the bridge (-10, 352) lie 80 degrees to the left, and half a phone picture is at most about 57 degrees wide. The hero also snaps
round, because the film's hero faced the Baron; the light on her shoulder leads only after 10 s of standing. No film spec looks at this direction.
Mend: `feet = self.lap` in the carry (it already looks at the Baron, and so along the gold), and the same angle as `r` in the server's Put.

**3. On a slow server the film's figures vanish and nothing answers her thumb.** Lane: start (story)
`story/client/init.luau:187-196` (`handing > 3`), `story/client/Minute/init.luau:1144-1163`, `mount/client/init.luau:129-131, 221-224, 904-905`.
After 3 s `hand()` gives her back here, although `session.Mount.busy` is still "film". Mount then feeds her no input and its eye does not film, so the picture falls to Roblox's own camera, until the answer comes; if it
never comes, this is finding 1. Nothing on the screen says why.
Mend: keep rider, kitten and the film's last picture until the server has answered (`there`); drop the 3 s way out, or make it 15 s together with the server's limit of finding 1.

**4. A slow save: the cover opens on a world without her, and the film starts with an egg.** Lane: engine (boot), with start
`boot/client/Main.client.luau:48-61`, `story/client/init.luau:133-135`, `story/client/Minute/init.luau:493-497`, `core/server/Data.luau:52-85`.
The 9 s run from `kernel:Start`, not from the snapshot: before it `Story:Opening()` is false, and at 9 s Main sets "awake" whatever the film still waits for. A failed load costs 3 s a try, and the lock of a crashed server
three tries (9 s). Then `_covered` finds the cover gone and returns at once, so her body, the hero and the land are no longer waited for.
Mend: Main waits for `kernel.Store.Ready` before it starts to count (the cover's own 20 s still save her); Minute waits for its bodies, with its own 8 s, also when the cover is already open.

**5. Two newcomers at once: a stranger sits inside her in the close-up of the kitten.** Lane: body (mount), with start
`story/client/Minute/init.luau:206-211`, `mount/client/init.luau:920-922` (the real root goes there), `:1018-1096` (`others_` draws everybody).
During the film everybody's real character stands at exactly SNEEZE, for the whole minute. Catch, sneeze and flight are filmed at exactly that place, from 6.7 studs away, and nothing hides the other riders.
At a launch, with a full server of newcomers, this is the normal case.
Mend: while `Mount:Busy()` is "film", do not draw other riders within about 12 studs of SNEEZE (hero and monster).

**6. The first pictures of the film may stand on missing ground.** Unproven. Lane: start (story)
`story/client/Minute/init.luau:209-211`, `story/shared/Config.luau:192-197`, `scripts/lib/layout.luau:51-55`.
The film begins at (0, -620), but her character is carried to (143, 378) in the first frame: 1,008 studs away, with a streaming target of 1,024 that weak phones do not reach. Nothing in core, systems or boot sets
`ReplicationFocus` or asks for the area. With `PauseOutsideLoadedArea` Roblox may also show its own "gameplay paused" notice.
Mend: carry the character along under the hill (`self.me`) and take it to SNEEZE only when the thief begins. Look at it once on a real phone.

**7. On a PC Roblox's player list and chat lie over Skip, map and team.** The code is proven, the picture unproven. Lane: hud
`story/client/Skip.luau:28-30`, `systems/hud/src/client/Places.luau:42-43, 53-58`; no `SetCoreGuiEnabled` anywhere in `core`, `systems`, `boot`.
The list is open by default at the top right, the chat window at the top left, and both lie above every ScreenGui of ours. So the mouse does not reach Skip, and Backspace is written nowhere.
Mend: switch the player list off at the start, and keep the chat window closed while the film runs.

**8. Skip held while the cover is still closed: errors every frame until the cover goes.** Lane: start (story)
`story/client/Skip.luau:79-91`, `story/client/init.luau:371-376`, `story/client/Minute/init.luau:501, 1149-1153, 1210-1212`.
Skip counts under the cover too (B, Backspace, or a finger top right). `Handover` then removes `mama` and `rider`, while `_covered` goes on asking `self.mama.mesh` and `self.rider:Step`. The story's step dies in that line
each frame until Main opens the cover (at most 9 s); after that it recovers.
Mend: `if skip and minute.open then skip:Step(dt) end`.

**9. Correcting a word in the chat skips the film.** Lane: start (story)
`story/client/Skip.luau:65-75`.
`InputBegan` has a second argument that says the chat box has the key; Skip does not read it. Backspace held for 0.7 s in the chat ends the first minute, and it never comes again.
Mend: ignore the key when that argument is true.

**10. At the hand-over the grey Roblox figure may flash in her place for up to 0.3 s.** Unproven. Lane: start (story)
`story/client/Minute/Rider.luau:39-56, 98-105`, `core/client/Hero/Walker.luau:60, 409-413`.
Rider remembers how visible the parts of the character were when the film began and puts that back at the end. If that was "visible", Walker hides them again only at its next look, every 0.3 s.
Mend: use `Hero:Lend(true)` / `Hero:Lend(false)`, made for exactly this, instead of `Show(0)` and the remembered list.

**11. Who plays with keys is shown a finger that drags.** Lane: hud, with start
`story/client/Minute/init.luau:341-343`, `story/client/init.luau:247-248`, `systems/hud/src/client/Finger.luau:176-177`.
The only hint how to steer is the dragging finger, and neither side asks which device it is. On a PC dragging does not steer her. The ride goes on by itself after a while, so nobody is stuck.
Mend: with a keyboard show W A S D there, with a pad the left stick.

## Read and found sound

- Order at the start: save, then ready, then snapshot; events wait for `Net:Open`; the server really has her before anything can start with her; who leaves in mid-film sees it from the beginning again.
- Idle hands: ride, thief, pull, catch, sneeze and flight each end by themselves. Skip in each open phase lets go of wind, duck, lights, glass, grass, light and camera.
- A new character in mid-film (reset, fall) is tamed and carried again. After `Give` she comes up from 400 studs under the ground in one step, without a splash or a landing (`Motion.luau:522-590`).
- The bridge: a lost, aborted or refused fight comes again after 4 s, three refusals let the big one come along anyway, and each newcomer has one of her own.
- Who comes back after the film stands on dry ground at (0, 60) (probe: 2.2 studs), sees the gold laid out again, and the light leads after 10 s.
