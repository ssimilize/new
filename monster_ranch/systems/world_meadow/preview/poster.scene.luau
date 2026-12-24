-- The poster of the Block Meadow: everything is a cube, except one enormous sheep who has just lost his disguise. The hero flies past.
-- One look must say it, at 256 pixels too. python tools/shot.py world_meadow/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_meadow", "hero" } }, function() end)
	local Meadow = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldMeadow
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("meadow", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 13.9, latitude = 57 }, 0)
	Kit:Ready(Kit:Names("meadow"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(-4), 0)
		* CFrame.Angles(math.rad(12), 0, 0)
	local function upright(x: number, y: number, z: number): CFrame
		return CFrame.fromMatrix(
			(eye * CFrame.new(x, y, z)).Position,
			eye.XVector,
			Vector3.yAxis,
			eye.XVector:Cross(Vector3.yAxis)
		)
	end
	local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?): any
		return Kit:Put(
			"meadow/" .. name,
			upright(x, y, z) * (turn or CFrame.identity),
			{ scale = scale, shadow = false }
		)
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new((eye * CFrame.new(x, y, z)).Position) * eye.Rotation
	end
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end

	local Sheep = out:require(Meadow.Sheep)
	local sheep = Sheep.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 1.9)
	local middle = upright(38, 0, -190) * turn(-4, -12, 5)
	Sheep.Pose(sheep, middle, { look = "shy", corners = 0.15 })
	Kit:Put("meadow/hill", upright(40, -172, -206) * turn(0, 14, 0), { scale = 1.7, shadow = false })

	-- Everybody else is as one should be here, and looks at him.
	put("cow", 57, -63, -108, 1.2, turn(0, -34, 0))
	put("cow", 57, -44, -108, 1.2, turn(0, -24, 0))
	put("hen", 57, -25, -108, 1.5, turn(0, -30, 0))
	put("lamb", -8, -58, -112, 1.2, turn(0, 44, 0))
	put("mill", -112, -62, -300, 1.3, turn(0, 30, 0))
	put("cloud", -104, 84, -340, 2.2, turn(0, 16, 0))
	put("cloud", 124, 96, -360, 2, turn(0, -16, 0))

	-- What one does here: up through the rings, star after star.
	for index, q in { { -33, -30, -80 }, { -30, 27, -96 }, { -34, 70, -146 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -31, 42, -108 }, { -33, 55, -126 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero as a farm hand of the morning: red scarf, cream, sky blue.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xB4583A,
		tip = 0xFFA85A,
		main = 0x4A8CE8,
		second = 0xFFF4DE,
		accent = 0xF0524E,
		metal = 0xFFC22E,
		glow = 0x9FF4E6,
	}
	look.face = { eye = 0x1E9A98, eye2 = 0xC8FFF4, brow = 0xB04A1E, lash = 0x35203F, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.6, -3.4, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi + 0.32, 0))
	hero:Pose("hop")
	hero:Face("open") -- she has eyes for him alone
	hero:LookAt(middle.Position)
	hero:Wind(eye:VectorToWorldSpace(Vector3.new(4, 10, -7)))
	s:Camera(eye, 62)
	for _ = 1, 40 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	-- The renderer draws small shadows as grey specks: a poster has none.
	for _, one in workspace:GetDescendants() do
		if one:IsA("BasePart") then
			one.CastShadow = false
		end
	end
	s:Shot("poster")
end
