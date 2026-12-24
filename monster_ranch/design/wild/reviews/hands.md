# Review `hands`: a finger on a thing, the pocket, the home, the work, the bricks

Read on 24 Dec 2026, files as they lay in the folder. Only reading: no probe, no specs, no Studio. "Unproven" stands where I could not
follow it to the end. I found nothing that leaves a player stuck for ever, and no way to lose or double a light, a friend or a thing.
Lost are sizes (4).

## Findings, the worst first

### 1. I push the walking thumb forward and the bush under it grows (wrong)
`systems/big/src/client/Touch.luau:39-43`, `102-126`, `182`; the camera does it right: `systems/mount/src/client/Eye.luau:63-67`
Every touch that is not `taken` may take a thing, on the whole screen; Roblox's walking stick returns Pass when a finger comes down (its
`DynamicThumbstick.lua:277-310`, and Roblox's own `CameraInput.lua` says that it "does not sink inputs by itself"). So the thumb that comes down
over a thing within reach has it after 0.16 s, and 29 points forward is one size up, 29 back one down, while she also walks.
Mend: in `_down` leave out a touch where the camera leaves it out (X up to 0.42 of the width). Lane: **body**. Read on both sides, not seen on a phone.

### 2. Toys at home throw nobody and carry nobody (wrong)
`systems/decor/src/shared/World/Guest.luau:96-116`, `202-219`; `systems/home/src/client/World/Yard.luau:168-194`; `systems/mount/src/client/init.luau:905-920`, `995-1001`
Guest writes the root's speed (Fling) and place (Ride, Leap); the mount writes both anew in every frame from its own `me`, which knows nothing of
it. A trampoline does nothing; on a ride `Mount:Take("home")` takes her steering while no `Mount:Carry` says where she is, so monster and
picture stand still beside the toy until it ends or she pushes again. `home/tests/client.spec.luau:196` passes, as it asks only for the root's speed.
Mend: in `Yard:_me` let Fling call `Mount:Fling`, and Ride give `Mount:Carry({ hero = cframe, pose = .. })` each frame. Lane: **home**.

### 3. On my own ranch a finger on my house only turns the camera (not understood)
`systems/home/src/client/World/Yard.luau:348-357` (the tag has no `key`); `systems/mount/src/client/init.luau:411-416`; `design/wild/home/BUILDING.md:7`
Home registers no things with `Big:RegisterThings`, its solids carry only `{ home = user }`, and `touchable` wants a key: so without the hammer "touch
a thing and slide" does not exist at home. `Big:Find("h_..")` is nil for the same reason: no lights fly into a home thing, nothing trembles
before a lent light goes home, and a no of the server is not shown on the thing.
Mend: home registers its pieces (key, natural, at, tall, nod, `purse = "home"`) with Near, Under and Find. Lane: **home**.

### 4. I put my furnished house away, take it out again, and it is a teacup (lost)
`systems/home/src/server/init.luau:412-456` (`gone`, `pack`), `334-361` (`unpack`)
The suitcase keeps recipe, place and turn, but no `size`; `put` gives everything its natural size, and the slots are struck out of all three moods as well.
Undo gives only the carrier its size back (`Build.luau:280-291`). A seed in the house, or put away alone, loses its hours of light;
an invited friend can do all of this to my houses, and my Undo knows nothing of it.
Mend: keep `size` and `glow` in the case, and after `unpack` ask `Big:Sizes` for them, the largest first. Lane: **home**.

### 5. The far half of the ranch pops up and falls back (not understood)
`systems/mount/src/server/init.luau:399-406`; `systems/home/src/client/World/Build.luau:543-573`
With the hammer the picture goes over the whole ranch, but the server refuses a size further than 60 studs plus half her body from where she stands;
from the gate that is the far end of the lawn. Place and Move have no such limit, and because of 3 the no has no word.
Mend: no distance for `h_` keys when she stands within the fence of that ranch. Lane: **body**.

### 6. A toy that I made small does not become itself again (wrong)
`systems/home/src/client/World/Build.luau:559-567`; `systems/home/src/client/Bar.luau:206-211`; the server: `systems/big/src/server/init.luau:102-104`, `356-381`
The server charges only what is above the natural size, the hammer charges the whole cost: with no light free a toy of natural size 1 that was set to 0
is refused by the phone although it would be free. For the same reason the lights in her own hand, which the server would take for 90 s, are never asked.
Mend: count `max(0, cost(size) - cost(natural))` on both sides of the difference, and add `Big:Free()`. Lane: **home**.

### 7. A house grows where I stand and I am beside it in one frame (wrong)
`systems/home/src/client/World/Yard.luau:427-457`; land things do it right: `systems/mount/src/client/init.luau:400-406`, `893-901`
`_aside` writes the root's speed, which the mount overwrites (as in 2), and `_solid` takes the final scale at once, so the walls push her out in one go.
On top of it she is not lifted softly either: the "cottage as an elevator" of HOME.md. What it looks like is unproven.
Mend: `Mount:Fling` in `_aside`, and let the solid grow over the same time as things of the land. Lane: **home**.

### 8. Looking up or down near a thing changes the thing (wrong; how often is unproven)
`systems/big/src/client/Touch.luau:163-164`, `244-246`; `systems/mount/src/client/init.luau:430`
Up or down first, or 0.16 s of rest, on any thing within reach takes the finger from the camera, also on scenery that has no rim. Beside
a house of 26 studs nearly every finger comes down on something, so one cannot tilt the picture, and spends lights. It is meant so in the README.
Mend: for `rim = false` up-and-down first belongs to the camera, and only a rest of about 0.35 s takes the thing. Lane: **body**.

### 9. The server says no to a move, and the thing stays where it is not (wrong, rare)
`systems/home/src/client/World/Build.luau:220-237`; `systems/home/src/client/World/Yard.luau:664-674`
After a no `apply` puts the numbers back, but `Yard:Step` moves only what stands on another thing. If I have chosen something else meanwhile, the picture
stays wrong until the next `Sync`; one walks against a wall that is drawn elsewhere.
Mend: after `apply`, `it.piece:Move(yard:Frame(it.spot))` when it is not held. Lane: **home**.

### 10. My friend leaves while I build at his place, and my own bench goes (wrong, rare)
`systems/home/src/server/init.luau:263-277` (`here`), `395-410`, `458-485`; `systems/home/src/client/World/Build.luau:187-197`
Move, Away, Row and Copy do not say whose ranch they mean; when no owner is found the server takes her own, and slots are called `p<n>` everywhere. A
question that is on its way, or asked again after a lost answer, then moves or packs her own `p<n>`.
Mend: send the owner's user id with it and fail when `here` finds another. Lane: **home**.

### 11. I leave while a lent light is in my house, and tomorrow it is smaller than it need be (wrong, small)
`systems/home/src/server/init.luau:1143-1149`
The save keeps the size with the lent light in it. When the home's own lights do not reach for that, it falls to the natural size at once,
not to the largest that they would pay, as it would have done had she stayed.
Mend: try `size - 1` and so on down to natural. Lane: **home**.

### 12. Somebody stands on my mushroom and I shrink it under him (wrong, small)
`systems/mount/src/client/init.luau:720-722`; `systems/mount/src/server/init.luau:407-411`
"Nobody changes what somebody else stands on" goes by `on`, which is the key in the solid's tag; home things have none (as in 3), so it never holds there.
Mend: put `key = Rules.key(user, slot)` into the tag in `Yard:_solid`, together with 3, else fingers find it halfway. Lane: **home**.

### 13. A fight begins while my finger slides, and the thing goes on growing (wrong, small)
`systems/big/src/client/Touch.luau:153-193`
Reach and `Mount:Busy()` are asked only when the finger comes down, not while it slides. It spends lights that she has in her hand for the fight.
That the server lets it through in every kind of fight is unproven.
Mend: in `Step`, let go of a hold when `_reaches` says no. Lane: **body**.

### 14. A full server with full homes: every change of size goes over all sizes (slow, unproven)
`systems/big/src/client/init.luau:390-401`; `core/client/Store.luau:35-37`
Each change of `global.Big.sizes` clones the table and calls `tell` for every known and every shown key; each of them splits a path and walks the store. With
twenty full homes that can be over a thousand keys for one bush. I have not measured it.
Mend: compare the new table with `known` and `tell` only what differs. Lane: **body**.

## Read and found sound

1. The ledger of the lights (loans, 90 s, pocketed, put away, lender or borrower leaves): what is lent comes back once, never twice.
2. Two players at one thing, a thing pocketed while another holds it, land things that grow under or beside somebody.
3. Bag and home lie in one save, so a lost answer to Place, Make or Pocket doubles nothing; 300 pieces are about 18 KB (counted by hand), far below 4 MB.
4. Strangers can tickle, visit and give a light to a wish; they cannot move, take or shrink anything. Workplaces cannot be packed.
5. Loading goes the largest first, one piece is built a frame, far ones not at all; the chain is a film over time and needs no physics.
   Not read: Folk, Towers, Seams, Rooms, Moods in depth; work's Party, Uses, Crew, Evening; the ring.
