# Review `gong`: the Hill that wakes, the Hollow, the walk of the ranch

Read on 24 Dec 2026 at 1c862716, plus files as they lay in the folder. Nothing was run but two small `lune` probes of pure modules
(Form, Lie, Event, Clock, task places). No specs, no Studio. "Unproven" stands where I could not follow it to the end.
I found nothing that leaves a player stuck for ever.

## Findings, the worst first

### 1. I helped for eight minutes, my phone dropped out, and I got nothing (lost)
`systems/hills/src/server/init.luau:361-368`, `570-575`
Thanks are given once, at "over", and only to those for whom `ctx:PlayerByUserId` answers at that moment. Whoever has helped enough and
leaves before that loses stars (150 to 500), heart, light and cub; an event can last up to 575 s. Coming back to the same server in time does
work, because `event.help` goes by UserId.
Mend: in `PlayerRemoving`, when `event` runs and `Event.helped`, thank at once (the save comes after this hook) with the cub straight into
`owed`; then take her out of `event.help`, so that coming back does not pay twice. Lane: **hills**.

### 2. The Hollow throws everybody out without a warning, because somebody far away played a chord (wrong)
`systems/hills/src/server/init.luau:339` (`Wake` calls `shut`), `492-509` (`call`); client `init.luau:224-236` (`chord`), `Cave.luau:302`
Neither `call` nor the stones of the chord ask whether a Hollow is open, and `Wake` shuts it at once, whichever land it is in. The yawn that
warns comes only when `till` is less than 9 s away, so here there is none. The ten minutes are over for all, also for those who
were still on their way to the door. (`Hills:Want` would do the same through `turning`; I found nobody who calls it yet.)
Mend: `call` fails while `global.hollow` is open and the client's `chord` is not ready then; or set `till = now + 10` and wake after it. Lane: **hills**.

### 3. The three singing rocks hang 80 studs up in the air, or are buried in Posy (wrong)
`systems/tasks/src/shared/Config.luau:416` (320, -360); Posy `systems/hills/src/shared/Config.luau:126-135` (330, -330);
`systems/tasks/src/client/Kinds/Copy.luau:21`, `35`; `systems/tasks/src/client/init.luau:97-109`
The whole place lies on Posy's back: in the probe all 81 points of 40 x 40 studs are Hill, up to 88 studs high. Its height is asked once, when the view is
built. When Posy gets up the rocks stay in the sky; whoever comes near while she is away gets them on the meadow, and she
lies down on top of them. The hat den does the same more mildly (`Config.luau:446`, 62 of 81 points on Twine, up to 32 studs).
Mend: move `three_rocks` and `hat_den` off the Hills; a spec that asks `Form.feet` for every place against every row keeps it so. Lane: **games**.

### 4. The same Hill at the same time every evening, and one land for a whole hour (wrong)
`systems/hills/src/shared/Event.luau:485-487`, `systems/hills/src/server/init.luau:414-421`
`pick` is `index % 9` over rows sorted by land, so it goes toon, toon, toon, plush, plush, plush, jelly, jelly, jelly. 72 gongs a day divide by 9, so
every day is the same as the one before (probe: twelve gongs, all the same a day later). Whoever always plays from 18:00 to 19:00 UTC meets
three Hills of nine, for ever; `CALENDAR.md:13` promises "never the same land twice in a row".
Mend: land = index % 3, Hill within it = (index // 3 + day) % 3. Lane: **hills**.

### 5. In the Hollow I pick up a shy one and suddenly see daylight on top of the Hill (wrong)
`systems/hold/src/client/Lap.luau:62-68`, `systems/hold/src/client/init.luau:257`
`Lap.new` takes its height from `land:Height(at.x, at.z)`. The Hollow has the same x and z as the Hill above it, so lap, hero and camera are up on its
back, about a hundred studs over the cave. Afterwards she is back below, so nothing is lost; the picture of the cub is wrong every time.
Mend: when `Mount:Place().Position.Y` is far below the ground (under -60), take that height. The same holds for a mouse hole. Lane: **ring** (hold).

### 6. My friend who rides behind me falls off when the Hill gets up or lies down (wrong)
`systems/hills/src/server/init.luau:110-122`, `systems/mount/src/server/init.luau:74-76`, `172-181`
`clear` goes through all players, and `Mount:Where` of a passenger is the place of the one in front. If the passenger comes first in the list,
`Mount:Put` sets `behind = false`: she stands alone beside the Hill. If the front one comes first, all is well, so it looks like chance.
Mend: skip whoever is `Mount:Behind(player)`. Lane: **hills**.

### 7. A called Hill can swallow the gong everybody waits for (wrong)
`systems/hills/src/shared/Config.luau:63`, `Clock.luau:22`, `systems/hills/src/server/init.luau:459-462`, `261-265`
The phases may last 575 s together, but a call is allowed until 420 s before the gong. If it is still awake at the gong, `Wake` returns false and
`plan` goes on to the next one: 20 minutes without a Hill. If it ends just before, its Hollow gets `next - 5` and is open for seconds or not at all.
Rare: it takes few hands and a late call. Mend: `CALL_LAST = 720`, and in `gong` do not `plan` while an event runs. Lane: **hills**.

### 8. Monsters jump between giant and small all through the feast (wrong, rare)
`systems/hills/src/server/init.luau:170-192`
`giants` is set to nil only when `who` is empty. If one helper of the last photo has been busy ever since (a dream, a long fight), it still stands at the
next feast with its old `till`. Then every helper gets `Play(8)` and in the same call `Play(nil)`, once a second for the whole feast.
Mend: at a feast, when `now >= giants.till`, set a new `till` and keep `who`. Lane: **hills**.

### 9. The Hollow closes and I stand on the side of the Hill, not at its door (wrong, last step unproven)
`systems/hills/src/server/init.luau:240-258`, `systems/hills/src/client/Cave.luau:84-93`, `systems/mount/src/client/init.luau:1236`
`Put` goes out at once, `session.Hills.hollow` only with the next flush, up to 0.1 s later. Until then the phone still has the walls of the cave and presses her
from the door (63 to 100 studs out) back to 54 to 58 studs from the middle; there the Hill is 9 to 68 studs high (probe), and that is the ground
she then gets. The room of 60 studs after a `Put` mostly lets it pass. She is never inside the ground.
Mend: in Mount, a `Put` with why "hollow" and y above -60 clears `elsewhere` at once. Lane: **body** (mount), with hills.

### 10. On a phone the ribbon tears when I lift my other thumb (wrong)
`systems/hills/src/client/init.luau:276-298`
`InputEnded` lets go for any touch, also for the thumb that was steering, and does not ask which one began to hold. She holds on and sees no ribbon,
until she taps again. The other way round, any free finger on the camera counts as holding.
Mend: remember the `input` that began, let go only for that one. Lane: **hills**.

### 11. A hitch for everybody at the gong, also three lands away (slow, size unproven)
`systems/hills/src/client/init.luau:244-251`, `Actor.luau` (`Actor.new`, `_wake`)
`step` makes the whole Actor at any distance: four bodies preloaded, and the bed is shown without the `Kit:Expect` that `asleep` waits for (`171`).
Whoever is building 2,000 studs away pays for it, too. How many milliseconds it is only a phone can say.
Mend: beyond `FAR` only the pillar and the sound; Actor when she comes near (it can start in any phase already). Lane: **hills**.

### 12. After the photo my horse is a house again (wrong, small)
`systems/big/src/server/init.luau:620-638`, `systems/hills/src/server/init.luau:182-186`
`Big:Play(nil)` gives back the size from the moment the feast began. Whoever has chosen a kitten since then, for the door of the Hollow for instance,
is changed under her; inside the cave that is a body too large for its door.
Mend: give back `was` only to bodies that are larger than their lights allow; leave the others. Lane: **body** (big).

### 13. The walk of the ranch on the giant's back is not in the game (not understood)
`systems/walk/`: only `shared/Line` and `shared/Walk`; no server, no client
The README says so honestly. `home` does play its beginning (`Rises`, `systems/home/src/server/init.luau:844-873`): the giant under the ranch opens
an eye and gets up, and then nothing walks.
Mend: until walk is there, no page or line may promise it. Lane: **hills** (walk).

## Sound

- It always ends: every phase has a longest time, nobody at all = asleep again after itch and laugh, one player alone gets through, and the clock is planned anew after each gong. Late joiners get every phase from state and server time.
- Nobody is left in the ground: `clear` puts everybody beside it at 4.6 s, 11.4 s, at the pop to a house and before it lies down; Motion lifts whoever is too low. The awake one is only a picture, it moves no home and no thing.
- Hollow and gifts: shut 5 s before the gong, all are put out; too large a body is refused; the light once (`Big:Grant`), the cub once, with full hands it waits in the save (three at most).
- Twenty at once: only changed fields go out, five times a second, by my count 0.3 to 0.5 KB/s down for each; up 5 `Walk` and at most 2 `Pull` or `Itch` a second. The spec asks for under 1,500 B/s and 2 ms a step (read, not run). Over 24 bodies the crowd rule makes the rest simple where the phone's limits have it.
- Two clocks cannot meet today: only the gong is in `Clock.rows`, dusk giant and wonder are not written. The rain now goes through `Clouds:Rain` and leaves a player's own weather alone.
