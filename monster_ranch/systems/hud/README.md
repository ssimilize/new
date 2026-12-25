# Hud: the screen is sewn from the world's cloth

![The screen](docs/screen.jpg)

Nearly nothing stands on the glass, and what does is a piece of the land you are in. Nobody draws a second style: everything on the
screen comes from `local Kit = ctx:Get("Hud").Kit`. If a part is missing, say so (`yard msg`, lane hud); do not build one.

**What means what, everywhere.** Chalk = not yet. Thread = done, yours. A golden bead = a light. A pin = a place. A button = press.
A woven label = words. A patch = a surface. A ribbon at the upper right = close, always there, always the same movement.

**Not on our screen:** glossy panels, currency bars, red dots, rows of round icons, white text with an outline on the world.

## The parts

![Buttons](docs/buttons.jpg) ![Words](docs/words.jpg)

```lua
Kit.Button({ Icon = "egg", Do = fn })                                  -- soft: one of several
Kit.Button({ Icon = "heart", Tone = "main", Wants = true, Do = fn })   -- the one thing to do now; it breathes
Kit.Button({ Icon = "bolt", Off = function() return left() > 0 end, Fill = charge, Do = fn })   -- a thread is sewn around it, 0 to 1
Kit.Button({ Text = "Feed", Icon = "bowl", Width = 150, Do = fn })
Kit.Label({ Text = "Giggle Meadow" })            Kit.Label({ Text = "3 / 8", Raw = true, Icon = "egg" })
Kit.Letters({ Text = "Album", Tall = 22, Align = "left", Position = ... })   -- Position is the middle of its left side
Kit.Text({ Text = "She sleeps where the hill is warm.", Style = "body", Align = "left" })                -- "small" 16, "body" 19, "head" 24
Kit.Thread({ Value = share, Width = 130 })   Kit.Ring({ Value = share, Size = 64 })
```

```lua
Kit.Slide({ Value = Prefs.Music, Width = 180 })   Kit.Switch({ Value = Prefs.Haptics })     -- they write into the Live value
Kit.Pick({ Value = Prefs.Language, Width = 320, Rows = { { id = "en", text = "English", raw = true }, ... } })
```

![Monsters](docs/monsters.jpg) ![Small things](docs/small.jpg)

```lua
Kit.Outline({ Line = "cometkit", Form = size + 1, Size = 48, State = "now" })   -- "now" "can" "no" "chalk"
Kit.Outline({ ..., Loop = Color3.fromRGB(255, 200, 60) })   -- stands on the world itself: gets an edge of felt, and "now" the golden seam
Kit.Picture({ Line = "bubblin", Form = 3, Size = 100 })     -- alive, in a hoop: a few on a page, never a grid; Still = true is felt
Kit.Bead({ Size = 16, Free = true })   Kit.Pin({ Size = 50 })   Kit.Line({ From = a, To = b, Bend = 10, Sewn = true })
Kit.Icon("feather", { Size = 44, On = "page", Chalk = false })          -- names: Kit/Acts.luau (they act), core/client/UI/Pictures.luau
Kit.Jar({ Size = 20, State = "free" })      Kit.Heart({ Size = 24, Dark = true })     Kit.Size({ Line = l, Form = 2, Size = 60, State = "can" })
Kit.Patch({ Size = ..., Tone = "page", Children = {} })   Kit.Pennant({ Width = 56, Height = 66 })   Kit.Quilt({ Size = 50 })
```

`On` is the tone of what lies **below** ("page", "bit", "main", "soft", "tag"): the kit then picks a colour that can be read there.
Every option may be a `Live` value or a function that reads one. `Position`, `AnchorPoint`, `ZIndex`, `LayoutOrder`, `Visible`,
`Rotation` and `Name` work as on any instance.

## A page

`systems/<id>/src/client/Screens/Name.luau`, and `Screens = { "Name" }` in your client module:

```lua
return {
	Build = function(ctx)
		local Kit = ctx:Get("Hud").Kit
		return Kit.Page({
			Title = "Bag",
			Width = 480, Height = 270,             -- never larger than 540 x 300: that fits 568 x 320
			Close = function() ctx.Router:Close() end,
			Children = { ... },                    -- inside the seam; the origin is below the title
		})
	end,
}
```

The page steps in, hides the ladder and the team and gives them back; Escape, B and the ribbon close it. Nothing else to do.

## A place on the glass

```lua
local remove = Hud:Put("power", function(info) return Kit.Button({ ... }) end)      -- ladder power lights team map ring toast tool tray skip
local stop = Hud:Offer("nest_1", { icon = "egg", x = x, z = z, up = 3, reach = 12, fn = open })   -- the one prompt: E, Y or a finger
local gone = Hud:Mark("friend", { icon = "heart", x = x, z = z })                   -- a pin in the world and on the map; three at most
Hud:Toast({ Text = "New land", Icon = "flag" })      Hud:Quiet("film", true)      -- "fight" and "film" have their own rules
```

`info.mirror`: the thumb is on the left. `info.centre`: the middle of its bow, from its corner. More: the header of
`src/client/init.luau`. `tool`: one button beside the map, only where it
is needed (build at home); `tray`: one row in the lower middle, at most 190 wide on a phone; `skip`: the way past a film, a ribbon one pulls
(`Kit.Ribbon({ Icon = "skip", Pull = live, Down = fn, Up = fn })`, `Pull` 0 to 1). A new place is a row in `src/client/Places.luau`: ask, I decide, and I may say no.

## Rules that a picture does not show

- A finger needs 44 points; the kit's buttons have them even when they look smaller. Words are 15 points or more, and nothing shrinks below that: words that do not fit are too long.
- A picture says what happens, not what a thing is called: `Kit/Acts.luau` has small figures that act (fight, stroke, dream, secret, bell, copy, twin,
  leap, jump, sing, mirror, turn, bowl, feed, hanger, fabric, face, pose, tower, wish, love, calm, wild). They stand still with reduced motion. On a
  prompt over a thing the old names still work: ring is `fight`, bubble `dream`, star `secret`, sound `bell`, feather `leap`, note `sing`, sparkle `mirror`.
  New one: two children of eight (fresh agents, no word about the game) say what happens before it goes in (`previews/reports/icons_blind*.md`).
- Three wishes from the settings, for every system to read where it applies: `ctx.Prefs.LeftHanded()` (buttons left; `Sides.luau` moves Roblox's stick
  right), `ctx.Prefs.Taps()` (a tap begins what others hold, a second one ends it; every button of the kit with `Down` and `Up` does it by itself),
  `ctx.Prefs.Gentle()` (where one plays alone, windows of time are wider). And `Prefs.Motion()`: the calm or the wild camera.
- `Text` is English and is said in the player's language: Spanish and Portuguese stand in your `src/shared/Text.luau`. `Raw = true` for names and numbers. Long names are sewn smaller, never cut.
- Do not colour things yourself. The nine stuffs (ink, jelly, clay, plush, foil, paint, film, fluff, moon) change with the land.
- 250 gui objects on the glass while one plays, 400 with a page. A grid shows `Outline`, not `Picture`.
- Never put a `Kit.Ring` or a scrolling part inside something that turns: the engine does not clip in a turned frame.

![The nine stuffs](docs/nine.jpg)

## One look: words and questions of everybody

When hud starts it puts its own form behind `ctx.UI.Toast` and `ctx.UI.Ask` (and `Core.UI.Overlay`, for the notes of the
server). Nobody has to change a call.

- **Toast**: a woven label. `Kind = "bad"` sounds like a no. While a page or a question is open it lies above it. The same words
  are not said twice in a row; an icon nobody knows is left out.
- **Ask** (`src/client/Ask.luau`): a small page as large as what is on it. Up to four choices, each as wide as its word, in one row
  when they fit. Ribbon, veil, B, Backspace, a fight or a film = nil. A second question waits for the first.
  `Children` lie on the paper from its upper left corner.
- `UI.Card` is `Kit.Card{ Size, Do, Kind, Badge, Pad, Children }`, `UI.Round` and `UI.Button` are `Kit.Button`, `UI.Tabs` is `Kit.Pick`.
- `tests/look.spec.luau` reads the client files of the open world (content/Release.luau) and counts the parts of the old kit. Its
  list `LEFT` may only get shorter.
- A page has plain paper before its cloth is painted. `Kit.Patch{ Plain = true }` does the same for a small piece whose word
  cannot be read without it.

## See it in ten seconds

`python labs/hud/dry.py <scene>` draws `systems/hud/preview/<scene>.scene.luau` in a copy of the game that has only the interface
(no waiting in the queue); `--size 568x320`, `--test` runs the specs. `labs/hud/over.py 568x320` lays the play screen over real pictures of the
world, `labs/hud/readme.py` makes the pictures of this page, `labs/hud/outlines.py <line>` cuts the felt of a new monster.

How it is made: `Kit/Stuffs` (nine rows of colour, weave, edge, seam), `Shape` (how far is the edge), `Painter` (stuffing, seam, shadow, once
into an EditableImage), `Loom` (one picture for all who want the same; 2.5 ms a frame; forgets what nobody holds). Without EditableImage the
parts are plain colours and text and still work.

## Large text, keys, pad

- Roblox's own text size setting makes `Kit.Text` larger; sewn capitals follow. What no longer fits its box is shown as large as it fits. Give `Kit.Letters` a `Most` (points), then it grows and shrinks too.
- `M` / cross right: the map. `T` / cross left: the page of whom you ride. `E` / `Y`: the prompt. `B`, Backspace and the ribbon: close. With a pad the first control of a page is chosen by itself; the thread around it is `Env.ClothRing`.
- `python labs/hud/dry.py large` shows the largest text.

## Minute one, and everybody who does nothing

| What | Who asks | What one sees |
|---|---|---|
| a tap on a grey size | nobody, the ladder knows | it shivers; the lights that are missing are dark holes for 1.7 seconds |
| lights come, a size is within reach | nobody | they run up the thread, the size flares once |
| lights go | nobody | their beads go out, the size ducks |
| `Hud:Lit(2)` | `ring`, in the first fight | the great moment: the lights run, the house glows like a sewn sun, the others step back; it glows until it is taken, 20 seconds at most |
| `Hud:Finger("drag")` | `story`, second 0 | a finger of light pulls over the steering half and sews golden stitches; who plays with keys sees W A S D pressed there, with a pad a leaning stick |
| `Hud:Finger("tap", 2)` | `ring`, after 12 seconds | it taps that silhouette. `fn() -> Vector2?` instead of the number: anything else |
| `Hud:Heart(0)` | `ring`, a wild fight begins | this silhouette wears a small beating heart: so it would love to be beaten. 0 to 3; `nil` when the fight is over |
| `Hud:Heart(1, { Left, Got, Over })` | the same | over the head of the wild one hang as many dark hearts as it has Bigs to lose. `Hud:Love` sews one in; a pop in another body closes one. They fill and never empty: nobody takes them for lives |
| `Hud:Love(where, done?)` | `ring`, a hit in that body | the heart jumps off the ladder and flies to `where()`, 0.62 seconds; then a new one grows |

The finger is gone in the frame something moves and comes back after 3 seconds of nothing; `back()` ends it. One at a time.
The lights count for the ladder, not `State`: whoever lends it and lets lights go has to lower `Free` too.
Pictures: `python labs/hud/dry.py minute --size 568x320`. The heart, and a friend that was set down: `love` instead of `minute`.

## Without a finger
What waits for an answer (places `ring`, `tray`, `feel`) needs nothing from its lane: with a pad its first button is chosen after 0.4 s, B and Backspace
press the button named under `back` in `Places.luau`, or your own: `Hud:Put("tray", build, { Back = fn })`. In a fight nothing is chosen: the cross is for the sizes.
`Hud:Door(leave)` hangs the ribbon upper right for something that holds her; for activities (`session.Tasks.now`) it is there by itself and asks `Tasks.Leave`. There B chooses the ribbon
and a second B pulls it. While `Mount:Busy()` gives a reason the hud does not know, ladder, team and map step aside.
Letters on buttons come from `Keys.luau` (`keys` in `Places.luau`): on a French keyboard it is the French letter.
The way out hangs upper right, in a fight too (the lead, 25 Dec); a first B pulls it half out for three seconds, the second one all the way, and it is never the chosen button. Roblox's list of players is off, its chat is closed and away while the place `skip` is used.
`Hud:Weather{ Made, Thanks }`: the last page of the book. `tests/walk.spec.luau` walks through every page and tray with a pad only and with keys only.

## What one has learned, what one has won

- `Hud:Trick{ Stuff, Line, Mine?, Over }` returns `away`: the habit of a stuff as two to four figures, a thought over its head for 2 s, then small beside it (NUMBERS.md 20.9). `Hud:TrickCard{ Stuff, Known, Line?, Mine? }` is the same as a card of 162 by 58 for the page of nine. The strips stand in `client/Trick.luau`.
- `Hud:Gift{ Art = fn(side), Text, Do, Key? }`: something she can put on, with its picture and one button. One after the other, and only when nothing else has the screen; one that a fight interrupts comes again.
- The map has a house where `Home:Where()` says; a tap asks `Home:Go()`. A folded land with a date says how many mornings are left (`content/Opening`).

## Three marks, one question, and who is hidden

- `Hud:Mark(id, { ..., when = "now" | "today" | "week" })`: one of each kind at most, never a fourth. Without `when` it is "now" (`wonder`, `dusk` are today, `wish` is this week).
- Prompt and marks hang below what stands on the upper edge (flags, house, map), and a mark goes beside the prompt. Nobody has to do anything for it. `Hud:Offer{ art = fn(side) -> gui }`: a face on the button instead of the icon.
- `Hud:Hidden(player, other)`: on the client (one of the two is me) and on the server (`OptionalDependencies = { "Hud" }`). Everybody who shows, asks or lets somebody in asks it. `Hud:Hide(user)` hides; the settings show everybody again. Whom Roblox blocks counts too.
- Who may ask me: the last row of the settings; systems/folk keeps it and asks one question at a time.
- F2 and F3, LB and RB: set the second and the third friend down, or whistle them back. On the map every ranch of somebody else has a face: a tap visits.
- `Kit.Ladder{ Dizzy = fn() -> false | 1..0 }`: a size she only holds a moment longer.
- `Hud:Goal({ x, z, y? } | nil)`: where the story's next goal lies (systems/story says it). A small light at the edge of the screen points
  there only while it is out of sight, on a free seat: never on the stick, the jump button, a face or the prompt. No fourth mark.
- A size whose lights are not there never shines. When the next body wants exactly one more, the dark hole shows what would fill it
  (`shared/Fits`: egg, book, lamp of the giant, sash). Pictures: `python labs/hud/dry.py dark --size 568x320`.
- `Hud:Grow(size | nil)`: the story would like her larger. A finger taps that silhouette once, six seconds, when it helps (she has
  the light, nothing else holds her or the screen), then not for five minutes, never at home, never after she has grown three times
  (`profile.Hud.grown`). The rules: `shared/Grow`.
- At home (90 studs) with nothing going on, the ladder folds to the body she is after eight quiet seconds. A change, a tap (the first
  one only opens it), a size key, a wish, a heart or a finger on a size opens it (`Kit.Fold`, `Kit.Stir`).
- Under the map (`client/HillRows`): one patch for each Hill of the tapped land she knows. Face in chalk until she has met it, gold
  paw and up to eight family paws from `profile.Hills.paws`, a dyed cloud while `global.Hills.coming` or `.awake` is it. A tap
  plants a flag at its door. No word.

## Friends on Roblox find each other

`src/server/Pals.luau` tells each player where her friends on Roblox are on this server (`session.Hud.pals`), only friends, never two of whom
one hides from the other. On the map each of them is a face where she is now, and a large one at the left edge; a tap puts you beside her on
open ground: outside a fight, before the door of a cave, in at the gate of a ranch. A face with a small sign (film, moon, gate) is pale: not now.

A wave calls everybody who is too far away to see it: her face and "Come!" at the top of their screen for 20 seconds, one tap (E, Y) goes there,
the star or a cheer says yes. After three calls without an answer there is quiet for three minutes, twelve seconds lie between two calls, and
whoever has set "nobody may ask me" hears none. When a friend begins to play, her face hangs over her new ranch and says "I am here!".

On the server `Hud:Come(player, why?)` calls her friends for her (the cord of a hill), with the limits of the button, and returns how many it called.

`Hud:Pal(user)` gives other systems the server's place for a friend, also when her body is too far away to be on this phone.
Pictures: `python labs/hud/dry.py pals --size 568x320 --strip 3` and `map`.
