# Review `thumbs`: everything one can press, drag or read

Read on 24 Dec 2026, files as they lay in the folder. Nothing was run: no probe, no specs, no Studio. "Unproven" stands where the
answer lies in the engine or where I did not follow the path to its end. Findings 1 and 2 meet only players with a pad, 8 also the mouse wheel; 3 meets everybody.
Not read, or only searched for input: chain, village, stowaway, jelly, the inside of the studio's pages, the story after the first minute.

## Findings, the worst first

### 1. Pad: she looks at the ranch in the evening and cannot get back (stuck)
`systems/work/src/client/Evening.luau:66-82` (X opens it), `:103-150`; way out only `systems/work/src/client/init.luau:380-389`
X at the lantern opens the view and takes the body (`Mount:Take("evening")`). It closes only through the round moon button; its glass has no `Keys`,
nobody listens to B, no time ends it, and nothing puts the pad's selection on the button. Unproven: whether Roblox's own selection key
(View) rescues her; nothing on the screen speaks of it.
Mend: B closes it, and `GuiService.SelectedObject` = the moon button when `Env.Pad()`. In the same system `Rounds.luau:597-606` steers with A, D and
arrows only, so the tray of the oven cannot be steered with a stick. Lane: **games**.

### 2. Pad: she has won, and then cannot choose the friend; after 45 seconds it hops away (lost)
`systems/hold/src/client/Choice.luau:306-315`, header `init.luau:11`; `systems/hold/src/server/init.luau:113-117`, `:126`; `shared/Config.luau:15`
The header promises "left and right as everywhere", but nobody selects a button after `Hud:Put("ring", ..)`. `Config.MOST` then calls
`_over(player, false)`, and with lights still flying (`now.lights > 0`) `trusts` is false: no friend. The same gap (no selection) is in every other tray:
swap (`folk/World/Blanket.luau:173`), build (`home/Bar.luau`), dances.
Mend: `Hud:Put` selects the first button of "ring" and "tray" when a pad is in the hand, as `Overlay.selectFirst` does; that mends all of them.
Unproven as in 1. Lane: **hud** (one place), **ring** (checks it).

### 3. A tap on herself, G and the right stick do nothing: the wheel of feelings never opens (wrong)
`systems/hero/src/client/Wheel.luau:123-128`, `systems/hud/src/client/init.luau:177-181`, `systems/hud/src/client/Places.luau`
The wheel asks for the place `feel`, which is not in the table; the assert fails inside a `pcall`, and the wheel returns without a word. In the open
world its middle disc is also the only caller of `Moves:Toggle`, so bought dances and poses cannot be shown either.
Mend: a row `feel` in Places, middle of the screen, `off` and `hides` zero. Lane: **hud**, then **hero** looks at it.

### 4. Mouse hole, look-out and living bridge have no way out (stuck for a while)
`systems/tasks/src/client/init.luau:80-82` (`shelf.Leave`: no caller), `systems/tasks/src/server/init.luau:504`; `server/Kinds/Hole.luau:101`,
`LookOut.luau:95` (`Config.LOST` = 180); `server/Kinds/Bridge.luau:66-88` (no limit)
The server knows "Leave", the screen offers it nowhere. Whoever does not understand the burrow stands between closed walls for three minutes; on the
look-out the same; on the bridge it ends only when she holds her finger down until all are across, because `Big:Tap` ignores the ladder while she is busy.
Mend: one cross (place "wake", also B) that calls `shelf.Leave()` while `session.Tasks.now` is a hole, look-out, bridge or cork. Lane: **games**.

### 5. Pulling the Hill stops when the other thumb lifts (wrong)
`systems/hills/src/client/init.luau:287-298`, `:103-109`
`InputEnded` calls `Pull(false)` for any finger: the one on the stick, a tap on the ladder. The finger that still pulls counts for nothing
until it is lifted and put down again, and nothing says so.
Mend: remember the input that began the pull, end only with that one. Lane: **hills**.

### 6. One press of E (or X) does two things (wrong)
`systems/hud/src/client/init.luau:673` and `core/client/UI/Touch.luau:429-441`; `systems/hills/src/client/init.luau:31-35`; `systems/powers/src/client/init.luau:345`
None of them takes the key away from the other. E takes the prompt and also touches the nearest `UI.Touch`: beside a player it waves or joins her
dance, by the gate a mood lantern (`home/World/Moods.luau:92`) gives the whole ranch other sizes. X on a pad casts the power and does the same touch; at a laughing
Hill E also takes the prompt, X casts, R2 also makes the rimmed thing grow (`big/src/client/Touch.luau:44`).
Mend: `Touch.heard` is silent while `Hud` shows a prompt (E) or a power is ready (X); prompt, power and nudge are silent while `Hills` pulls. Lane: **engine**, **hills**.

### 7. One E beside a stranger lets him build on my ranch, for good (wrong, not understood)
`systems/home/src/client/Invite.luau:44-78`, `systems/home/src/server/init.luau:746-759`
The prompt is a hammer over the head of whoever stands within 14 studs on my ranch, order 5, above "step" (3) and "visitor" (4). A child reads "build";
the server writes `invited` into the save without a question, and he may then move and pocket everything there. The cross that takes it back comes only
within 6 studs of him, so never after he has left. (What he pockets goes back to me by the header; I did not follow that.)
Mend: hold instead of tap or ask once with his face and the house; a list to take people off. Lane: **home**.

### 8. Pad and mouse wheel: in a fight only the bodies next to her own can be chosen (wrong)
`systems/mount/src/client/init.luau:1329-1334`, `:660-666`; `systems/ring/src/server/init.luau:297-312`
`by()` counts from `Mount:Size()`, which changes only when the server has made the clash. Pressing up twice gives n+1 twice: as a kitten she can never
answer with house or hill; in a cup, where nothing is resized, that lasts the whole fight. The first minute has it as well (`Minute.size` is not asked).
Mend: count from what the ladder shows (`LendLadder.Size`, and the last tap), not from the ride. Lane: **body**.

### 9. The four sizes look alive and do nothing (wrong)
`systems/big/src/client/init.luau:279-280`; `systems/work/src/client/Evening.luau:116`, `Rounds.luau:243`, `Morning.luau:73`; `systems/tasks/src/client/Kinds/{Bridge,Cork,LookOut}.luau`
These call `UI.Hud:Only`, which clears the old hud only; nobody calls `Hud:Quiet`, so ladder, team, map and prompts of the open world stay on the
picture. A tap on the ladder is then swallowed without a sound, a tap on the map opens a page over the task. In the leap a tap on the glass does nothing in the air
(`leap/src/client/init.luau:246`), though its header promises a trick; only the jump button does it.
Mend: `Hud:Quiet("task", on)` beside every `Mount:Take`; or hud itself is quiet while `Mount:Busy()` has a reason without a row. Lane: **games** (tasks, work), **tools** (leap).

### 10. Phone of 568x320, in a fight: the upper edge of the power button leaves the fight (wrong)
`systems/hud/src/client/Places.luau` (`wake`, `power`), `systems/ring/src/client/Bar.luau:54-73`, `systems/ring/src/client/init.luau:245`
By my sums the ribbon covers y 10 to 76, the power button 66 to 120, both at the right edge, and the ribbon lies on top. A thumb a little too high
flees, and nobody asks. At 844x390 they are 20 points apart. Unproven: summed, not seen.
Mend: in a fight the ribbon goes to the upper left (the place `dream` is empty), or it asks to be pulled as the skip does. Lane: **hud**.

### 11. "Left hand" puts the four sizes under Roblox's stick (wrong)
`systems/hud/src/client/init.luau:131-133`, `systems/hud/src/client/Finger.luau:80`
The setting mirrors ladder and power, but nobody moves the stick or the jump button (no code does), so the sizes lie where the left thumb steers, and the
finger that teaches steering drags at 76 % of the width, where no stick is.
Mend: take the setting out until the stick moves too, or move only the power. Lane: **hud**.

### 12. Holding the little one: strokes that begin in the lower left do nothing (wrong, unproven)
`systems/hold/src/client/init.luau:55-66`
It hears only touches that are not `taken`, and the stick of Roblox takes what begins in the lower left part of a phone; stick and jump button
also lie over the picture. Nothing hides them in this film.
Mend: use `UI.Glass` as the hatch and the tasks do; it lies above and takes everything. Lane: **ring**.

### 13. On a French or German keyboard the letters on the tags are wrong or missing (not understood)
`systems/hud/src/client/init.luau:428` ("M"), `World.luau:142` and `core/client/UI/Touch.luau:336` ("E")
`KeyCode` is a place on the American keyboard, the tag a fixed letter: on AZERTY the key at M carries a comma, the one at Q an A. And Q, G, T, R, F and
1 to 4 stand nowhere on the screen, so nobody finds them.
Mend: `UserInputService:GetStringForKeyCode`; a tag on power and sizes when a keyboard is there. Lane: **hud**, **engine** (Touch).

### 14. Names of players are shown (rule)
`systems/folk/src/client/World/Lanterns.luau:97-105` (list of a cup), `systems/folk/src/client/init.luau:289`, `:488` (toasts of a swap)
They are `DisplayName`, long ones are cut at 128 points, and a child has to read them to know who asks. The typed name of a friend is filtered by the
server (`friends/src/server/init.luau:592-610`), that path is sound.
Mend: a small portrait of the hero in place of the word. If names are wanted here after all, say so in DESIGN. Lane: **folk**.

## Read and found sound
- Pages: each has a ribbon, a tap beside it, B and Backspace; the studio, tailor and "Who are you?" have a cross or a skip of 44 points. Pad selection works there.
- The first minute: nothing waits for the server; without a finger the light is caught by itself, skip needs 0.7 s of holding, a pull needs no press.
- Hatching: a thumb on its way elsewhere lets go; every key and finger is answered. Cork lets go of whoever does nothing. Rounds end after 50 s.
- Building: big targets, undo of 20 steps, tick to end, closes by itself when she is taken away; the whole hud but tray and toast steps aside.
- Prompts are pictures, the ladder sits round the jump button on both screen classes, targets are at least 44 points, settings are found from the map.
