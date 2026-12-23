# UI: how to build a screen

`ctx.UI`. Nothing here is a plain box: every block is a sticker of the world's craft, and only the skin changes
between worlds, never a place or a size. Do not set colours, fonts, corners or strokes yourself; say what a thing is
(`Kind`) and what it lies on (`On`).

**Every option may be a value, a Live value or a function that reads Live values.** Everything ends with the scope it
was made in. Places are pixels of a 568x320 phone; bigger screens scale by themselves.

Kinds: `main` (one a screen: press me), `soft` (the usual one), `plain`, `good`, `bad`, `dark`, `card`, `paper`, `well`.

```lua
-- systems/<id>/src/client/Screens/Team.luau, opened with ctx.Router:Open("Team"). It grows out of the control that
-- was pressed; the cross, B and Backspace close it.
return { Build = function(ctx)
	return { Root = ctx.UI.Panel({
		Title = "Team", Icon = "friends",
		Tabs = { { id = "crew", icon = "paw", text = "Crew" }, { id = "bag", icon = "bag", text = "Bag" } },
		Tab = tab,                                        -- Live.Value("crew")
		Main = { UI.Button({ Text = "Best", Icon = "crown", Kind = "main", Wants = true, Do = best }) },
		Note = UI.Bar({ Value = share }),
		Children = { UI.Grid({ ... }) },                  -- scrolls; Scroll = false when it always fits
	}) }
end }
```

## Pressed
All take `Do`, `Off` (a text says why when tapped), `Busy`, `Wants` (breathes on the beat), `New` (wobbles once; there is
no red dot), `Badge`, `Down`/`Up` (while held), `Position`, `AnchorPoint`, `LayoutOrder`, `ZIndex`, `Name`.
```lua
UI.Button({ Text = "Fly again", Icon = "rocket", Kind = "main", Big = "large", Width = 220, Do = fly })  -- small medium large
UI.Round({ Icon = "book", Text = "Book", New = hasNew, Do = open })      -- 48 px; Text is shown with Named = true
UI.Thumb({ Icon = "jump", Text = "Jump", Wants = ready, Do = jump })     -- the big one in the corner
UI.Trick({ Icon = "bolt", Text = "Thunder", Fill = charge, Do = use })   -- a glass that fills, then a button
UI.Toggle({ Value = Prefs.LeftHanded, Changed = fn })                     -- writes the Live value
UI.Slider({ Value = Prefs.Music, Icon = "music" })                       -- 0 to 1
UI.Tabs({ Value = tab, Tabs = { { id = "a", text = "Crew", icon = "paw" } } })   -- a row inside a page
UI.Press(button, true)  UI.Press(button, false)                          -- a key of the keyboard presses it
```

## Words, numbers, pictures
```lua
UI.Text({ Text = { "Reach %s", height }, Style = "head", On = "card", Align = "left" })
UI.Count({ Value = kg, Format = Text.weight, Style = "title" })          -- digits roll to the new value
UI.Icon("star", { Size = 32, Shadow = notFound })                        -- all 53: core/tests/scenes/ui_icons
```
Styles: `huge title head body small`; text shrinks to its box, never below 15 px, so give long words two lines.
`On = "sky"` for words over the world. English is the key: put Spanish and Portuguese in your system's
`src/shared/Text.luau` (`{ es = {...}, pt = {...} }`); `Raw = true` for names and formatted numbers. `UI.Gaps()` lists
what has no line. Numbers: `packages/Text` (`stars weight height time clock percent times`), in the player's language.

## Holding things
```lua
UI.Field({ Value = typed, Clean = fn, Start = fn, Done = fn })   -- one types here; it is not seen: show `typed` in a UI.Text below it
UI.Card({ Size = UDim2.fromOffset(200, 90), Children = {...}, Do = fn })  -- with Do it can be pressed
UI.Row({ Gap = 8, Children = {...} })  UI.Column({ Gap = 8, Children = {...} })
UI.Grid({ Items = list, Key = function(pet) return pet.id end, Cell = Vector2.new(84, 90),
	Build = function(pet, key, index) return UI.Portrait({ Pet = pet, Text = name, Raw = true }) end })   -- pet, index are Live
UI.List({ Items = list, Key = key, Tall = 56, Build = row })             -- Across = true, Cell = ...: sideways
UI.Bar({ Value = share, Ghost = after, Kind = "good", Icon = "flag", Text = "340 m", Raw = true })   -- Ghost: where it would be
UI.Ring({ Value = share, Size = 64, Children = UI.Icon("clock", {}) })
UI.Stars({ Value = stars })                                              -- a currency tag; it hops and grows
UI.Portrait({ Pet = { line = "staticat", form = 2 }, Shadow = unknown, Do = pick })   -- nil = an empty place
```
Grid and List keep the instances of a key: things land, slide and leave by themselves. They build every item, so page
or cut lists over about 60.

## Over everything
```lua
local id = UI.Ask({ Title = "Let her go?", Text = "...", Icon = "moon", Choices = {
	{ id = "yes", text = "Let go", kind = "main" }, { id = "no", text = "Stay" } } })   -- waits; nil = closed
UI.Toast({ Text = "A twin was born!", Icon = "twin", Kind = "good" })    -- Kernel.Notify does this from the server
UI.Bubble({ At = part, Up = 2.4, Size = Vector2.new(66, 62), Children = UI.Icon("bowl", {}) })   -- String = true: a tag
UI.Beside(card, { At = part, Side = "right", Gap = 60 })                 -- keeps a card on the screen beside a body
```

## Fingers on the world
```lua
UI.Touch({ At = body, Size = 3, Do = openCard, Hold = pour, Stroke = pat, Press = leanIn, Icon = "bowl" })   -- a thing
local stop = UI.Glass({ Down = drum, Move = steer, Up = letGo, Keys = { "Space", "ButtonA" } })              -- the screen
```
A thing gets an invisible button of at least a thumb that moves along: no rays, no fight with the camera, the nearest wins, E and X
work by themselves. The glass lies under the HUD; `finger.Moved` counts in thumb pixels. All of it: header of `Touch.luau`.

## Playing
```lua
UI.Hud:Add({ id = "jump", slot = "bottomRight", order = 1, modes = { "ranch" }, build = function() return ... end })
UI.Hud:Mode("flight")      -- ranch flight show off; what does not belong slides out     UI.Hud.Current()
UI.Hud:Only("opening", { "jump" })   -- nothing but these as long as somebody asks for it; nil ends it
UI.Hud.Height({ Metres = metres, From = floor, To = next })              UI.Hud.Chain({ Value = rings })
```
Slots: `topLeft top topRight left right bottomLeft bottom bottomRight`. Left-handed players get left and right swapped.
On a phone Roblox's own button takes the start of `topLeft`: during a flight put the stars into `left`.

## Movement
`UI.Motion.spring(start, speed, damping, apply)` (`:To :Kick :Set`), `.tween(seconds, fn, done)`, `.after`, `.follow`.
They run on the one step of the kit, in the frame rate of the craft (clay 12), and end with the scope. Animate sizes,
places, `Rotation` and gradient `Offset`; never a gradient's colours. Never turn anything around a ScrollingFrame: a
turned one does not cut off its content. For reduced motion, nothing you do with these needs a check except `run`.
In a function that Live runs again, everything built in it is built again: put the reading into the option instead.

## The screens of design/DIRECTION.md, made of these
No new block is needed; `core/tests/scenes/ui_combos.luau` has the first four to copy.
- **PetCard**: `Card` + `Beside`; `Bar` with a `Portrait{ Shadow = true }` of the next form at its end; `Round` below.
- **Book**: `Panel{ Scroll = false }`, a `Row` of turned `Portrait`s (`Shadow` = not found), a `Row` of `Icon`s as stamps.
- **Result**: a `Column` of `Stars`, each value set a little later with `Motion.after`.
- **Wishes, questions**: `Bubble`, `Ask`.
- **Team**: `Panel` + `List{ Across = true }` of `Portrait`s + `Bar{ Ghost }` as the live ruler.
- **Tower**: `Panel` + `List{ Tall }` of `Card`s. **Nest ladder**: `Column` of `Card`s, best with `Wants`, a `Ring` running out.
- **More**: `Round`s placed on an arc with `Motion.spring`.

## Good to know
- Icons and materials are drawn into EditableImages at start. Published games need "Allow Mesh / Image APIs" in the
  experience's security settings; without it the kit falls back to signs and smooth faces, and still works.
- Another craft for a while: `UI.Skin("jelly")`. Colours for the world's own things: `UI.Colours()`.
- See it: `python tools/shot.py ui_gallery --size 1136x640`, `ui_ranch`, `ui_flight`, `ui_panel`, `ui_press`, `ui_combos`.
