# Review: comeback (she closed the game somewhere awkward and comes back the next day)

By reading only: no probe, no spec, no play. "Proven" = both sides read to the end. Line numbers are of 24 Dec 2026, the tree was moving.

## Findings, the worst first

**1. Every morning she stands in the grass in the middle of Toon, and nothing shows where her ranch is.** (not understood) Lane: home, with body (mount) and hud
`systems/mount/src/server/init.luau:485-494`, `systems/mount/src/shared/Config.luau:87`, `systems/home/src/server/init.luau:145-158`, `827-849`, `1197-1205`, `systems/walk/src/server/init.luau:270-287`, `systems/hud/src/client/Screens/Map.luau:149-160`, `systems/story/src/shared/Pull.luau:73-81`
Why: Mount puts everybody at (0, 60), "before any system has a better idea", and after the film no system has one. Her ranch is 552 studs away on a place claimed anew at each join (with others on the server perhaps not yesterday's), or, once he has walked, in his bed in another land. The map has no pin for it, no system calls `Hud:Mark` for it, the light on her shoulder leads home only until the step `eye`, and the action `Home.Visit` that would bring her there has no caller in any client.
Mend: when she is ready, `mama` is seen and she has not moved yet, put her at her own gate as `visit` does, after `Walk.returns` has set his row (else it is the empty place in Toon). And one pin "home" on the map that asks `Home.Visit` with her own site. Proven.

**2. The giant gets up and walks off; the sack she had not opened stays behind in the empty grass, and every Muchling refuses her.** (stuck for this visit) Lane: folk
`systems/folk/src/server/init.luau:173`, `398-413`, `506`; `systems/walk/src/server/init.luau:402-404`
Why: `carry` writes the sack's place in world studs once and sets `sack.home = true`; from then on it returns at the top, wherever the ranch goes. Day 2 is just when this happens: he rises when she comes home on another day, and five seconds later he leaves for another land. The sack stays at the old site until she joins again, nothing marks it (the paw shows within 24 studs), and "Open the sack first" says no word about where.
Mend: while `sack.home`, compare with `Home:Spot(HOME.x, HOME.z)` every second and write it again when he lies somewhere else; a `Hud:Mark("sack")` while there is one. Proven; how it looks while he is walking is not.

**3. The great cake of the first night is finished, and she never sees the morning that belongs to it.** (lost) Lane: games (work)
`systems/work/src/server/Day.luau:306-329`, `systems/work/src/server/init.luau` (`Woken`), `systems/work/src/client/init.luau:300-313`, `Morning.luau:230-233`
Why: what was finished is only in the session, made from "done now, not done in the save before". The film plays only within 45 studs of her gate. If she does not walk home in that visit (see 1), `row.done` is saved, at the next join it equals the old value, and `morning` is false for good.
Mend: keep the list in the save (`save.woke = works`) until `Woken` clears it, and add to it in `Come`. The work itself is not lost. Proven.

**4. Day 2 says nothing: a ripe egg, finished work, a guest with a present, a new family in the land, all wait in silence.** (not understood) Lane: hud, with start (story) and wild
`content/Calendar.luau:129`, `core/server/Kernel.luau:361`, `systems/story/src/shared/Pull.luau:83-126`
Why: `Calendar.came(day)`, which knows who is new this morning, is called by no system, and no open-world system reads `awaySeconds` or `lastSeen`. After `eye` the shoulder light knows only the pants, the stolen thing, the footprint, tasks and the border, never her home. `Hud:Mark` is used by story, tasks, the stowaway and the wonder only, so what has changed over night is seen by whoever walks past it.
Mend: in `Pull.where`, before the tasks: once a visit `home` when an egg is ripe, `session.Work.morning` is set, a guest holds a gift or a sack is there; after that the nearest of `Calendar.came`. No new screen. Proven for the code; that a child misses it is my judgement.

**5. A visitor at the gate has a new wish as soon as the last one is met, and after at most three it is hers.** (wrong) Lane: folk (village)
`systems/village/src/server/init.luau:192-213` (`guest.wished`), `met` in the same file; `systems/home/src/server/init.luau:979-996`
Why: `TOGETHER.md:126` says a visitor brings one wish. `guest.wished` is read here and written nowhere, so once `met` has cleared `save.asks[name]` the next round of `guests` gives the same visitor another one. Each pays again and counts at least one liking, and the third liking makes it a friend: what was meant for several visits is over in one.
Mend: a `Home` function that sets `wished = true` on the saved guest (`Home:Guests` hands out copies), called in `met`. It ends by itself at three, so it is no endless farm. Proven.

**6. She left a bowl of light out over night, the server crashed, and the night does not count.** (lost, small) Lane: wild
`systems/wild/src/server/Bowl.luau:58`, `63-85`
Why: the hours count from `bowl.left`, which is written only in `PlayerRemoving`. After a crash, or when the last save fails, the save is that of the last autosave, with `left = false`, and `Came` adds nothing. The lights and the bowl are safe; only the waiting begins again.
Mend: in `Came`, when `left` is false, take the kernel's `lastSeen` (it is in the info of `PlayerAdded`). Proven.

## Read and found sound

1. **The gong and the wonders:** one clock from the time alone. A wonder comes on the full hour, and on the half hour for whoever has not seen it this week and has played four minutes, alone on the server too; it is told 2 to 5 minutes ahead with a mark, and no gong falls into it.
2. **Away for 30 days:** eggs in bed keep their fixed morning, seeds and work count by the clock (work until the lamp is out), the tailor saves up a limited number of pieces and none is lost, presents of guests wait, tasks pay again, dew is new at 05:00 UTC.
3. **Leaving in the middle:** a mouse hole or task frees her and nobody else is held up; a friend in her hands that was already won comes along; a walk is saved from its first step, so she wakes with him where he was going.
4. **What she finds again:** clothes, team, pieces of the ranch with their sizes, the half-sewn patch and the steps of the story come from the save; everybody starts as a kitten with the lights back in her hand. (0, 60) is dry ground (`arrival.md`).
5. **Not checked:** leaving in a fight on the ring's side, two devices beyond what `saves.md` says, and in which order Walk and Folk tick in the first second after a join (if Folk comes first, the sack lies at the empty site in Toon: unproven; the mend of 2 covers it).
