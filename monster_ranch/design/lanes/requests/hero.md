# Requests of lane hero

The hero stands. She takes the place of the doll in the flight, the seesaw, `together` and the opening with the lines below; nothing else
changes in those systems, because `Hero.Flyer(options)` has the same functions as the flight's own flyer (`core/client/Hero/Flyer.luau`).

## Flight (`systems/flight/src/client/init.luau`; whoever holds the flight, at the moment lane glue)

1. Below `person()`:

```lua
-- The hero of a player where there is one, the doll of the flight where there is not.
local function body(options: any, userId: number?): any
	local studio = ctx:Get("HeroStudio")
	if not studio then
		return Flyer.new(options)
	end
	options.look, options.own = studio:Look(userId), userId == nil
	options.stage = stage
	return (require(ctx.Player.PlayerScripts.Core.Hero) :: any).Flyer(options)
end
```

2. `Flight:Flyer()`: `ready = Flyer.new({ ... })` -> `ready = body({ ... })`.
3. `Flight:Someone(character)`: `return body({ ... }, Players:GetPlayerFromCharacter(character).UserId)` where the character belongs to somebody.
4. `World/Others.luau`, `_start`: hand `body` in and call `body({ character = character, parent = self._parent, reduced = true }, userId)`.
5. The twin of light (`twin`) stays the doll of the flight: it is recoloured part by part.
6. The spec `client_others` asks `flyer.Doll.Own` and `flyer.Doll.Parts`: both are there. It compares parts by the names of an R15 body: that
   case keeps the doll (no HeroStudio in the spec), so nothing goes red.

What it needs to look right: she is made before she is seen. `Hero.Make.warm(studio:Look())` once the ranch stands, and again on the cue
`HeroStudio.Changed`; then `Hero.Flyer` has her in the same frame. Without it she appears after half a second to two.

**In the hug and at the Moon** (`flyer:Pose("hug")`, `Pose("float")`): `flyer.Hero:LookAt(egg.Position)` when the egg comes, `flyer.Hero:LookAt(nil)`
afterwards. Her face changes with the pose by itself.

## Opening (lane start): the first shot from the front

`Flight:Now().flyer.Hero` is she. In your two seconds: `hero:LookAt(camera.CFrame.Position)`, `hero:Pose("wave")` or `flyer:Pose("cheer")`,
`hero:Face("joy")`; afterwards `hero:LookAt(nil)`, `hero:Face(nil)`. She has her own detail from the start (`own = true`), nothing is made in that moment.

## Ranch (lane ranch): the hero instead of the character of Roblox

Nothing to do in the ranch. The invisible character stays what walks and what the camera follows; `systems/hero/src/client` puts a hero on the feet
of everybody who is here (`core/client/Hero/Walker.luau`: stand, run, hop, fall, land, sit by itself) as soon as `HeroStudio` is there, and steps
aside while the flight shows her (`DisplayDistanceType` None). For a cheer or a wave on the ranch: `ctx:Get("Hero"):Of():Pose("wave", 2)`;
her face: `ctx:Get("Hero"):Mine():Face("joy")`. Both are nil until she is made.

## Light (whoever holds `core/client/Stage/Looks.luau`), only a hint

She does not need it any more, others may: `mirror = 0.5` in `BASE` (EnvironmentSpecularScale) lays the blue of the sky over everything seen at a flat
angle. Filmed in the cartoon world, trousers painted 61,63,150 came out 78,101,164 with it and 58,72,144 without.

## Studio, for the lead (only there can it be seen)

0. **First, one number.** Her cloth, skin and hair are pictures on Neon at 0.56 of their colour (`packages/Wear/Finishes`, `PAINT`). On coloured parts Studio
   showed that 0.56 looks as painted; on a picture, and in a ViewportFrame, nobody has looked. In a play test, on the client:

```lua
local Hero = require(game.Players.LocalPlayer.PlayerScripts.Core.Hero)
local hero = Hero.New({ look = require(game.ReplicatedStorage.Systems.Hero.Looks).storm, own = true, now = true })
hero:Place(game.Players.LocalPlayer.Character:GetPivot() * CFrame.new(0, -3, -9) * CFrame.Angles(0, math.pi, 0)) hero:Step(1/30)
local gui = Instance.new("ScreenGui", game.Players.LocalPlayer.PlayerGui)
local frame = Instance.new("ViewportFrame", gui) frame.Size = UDim2.fromOffset(300, 400)
local eye = Instance.new("Camera", frame) frame.CurrentCamera = eye
local twin = hero.Model:Clone() twin.Parent = frame
eye.CFrame = hero:Feet() * CFrame.new(0, 3, -11) * CFrame.Angles(0, math.pi, 0)
```

   Read four colours in the picture, in the world and in the frame: jacket (painted 255,248,238), trousers (61,63,150), hair (91,70,184), scarf (255,95,107).
   Too bright or too dark: the number is `Glow.PAINT` for pictures in `Wear/Fill.tone`; tell me both rows and I set it. The same once at night.

1. Do the bones of a mesh that was baked on a **client** move? In a running play test, on the client:

```lua
local Hero = require(game.Players.LocalPlayer.PlayerScripts.Core.Hero)
local look = require(game.ReplicatedStorage.Systems.Hero.Looks).storm
local t = os.clock()
local hero = Hero.New({ look = look, own = true, now = true })
print("made in", os.clock() - t, "s,", hero.Triangles, "triangles")
hero:Place(game.Players.LocalPlayer.Character:GetPivot() * CFrame.new(0, -3, -9) * CFrame.Angles(0, math.pi, 0))
local spent, n = 0, 0
game:GetService("RunService").PreRender:Connect(function(dt)
	local a = os.clock() hero:Step(dt) spent += os.clock() - a n += 1
	if n == 300 then print("a step takes", spent / n * 1000, "ms") end
end)
task.wait(3) hero:Pose("run") task.wait(2) hero:Pose("cheer") task.wait(2) hero:Pose("fly") task.wait(3) hero:Pose("stand")
```

   To look at: do the arms bend, does the skin follow without holes, does the hair swing; is white cloth white, or burnt out; is the ink a thin even line.
2. `hero:Awaken()` after that: is the light behind her or in front of her face; can the title be read; how many frames a second.
3. The same with `Hero.New({ look = look, detail = "far", now = true })` twelve times in a row: seconds, memory (`Stats:GetTotalMemoryUsageMb()` before and after).

## Words (glue, 23 Dec)

Flight: done, 1 to 6, for the seesaw and `together` as well (`Flight:Flyer`, `Flight:Someone`); made ahead on `HeroStudio.Changed`; she looks at the egg
until the dive begins; a hero that cannot be made leaves the doll (`flight/client_hero`, picture `flight/flight_hero`). Opening: open: start. Ranch: nothing to do.
Light: open: surfaces, only a hint. Studio: open: lead.
