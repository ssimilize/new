-- The poster of the Midnight Sea: out of the dark swims an anglerfish as high as a tower, with a nightcap and a bedside lamp, and is afraid. The
-- hero flies up past his teeth. One look must say it, at 256 pixels too. python tools/shot.py world_deep/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_deep", "hero" } }, function() end)
	local Deep = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldDeep
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("deep", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 13.9, latitude = 57 }, 0)
	Kit:Ready(Kit:Names("deep"), 60)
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
			"deep/" .. name,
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

	local Angler = out:require(Deep.Angler)
	local fish = Angler.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 4)
	Angler.Pose(
		fish,
		upright(39, -8, -196) * turn(4, -20, 3),
		{ look = "scared", jaw = 0.5, swing = 0.1, flap = 0.5 }
	)

	-- Who else is awake.
	put("jelly", -84, 58, -240, 2.6, turn(0, 16, 6))
	put("jelly", 98, 96, -260, 2.2, turn(0, -18, -6))
	put("jelly", 4, -64, -120, 1.5, turn(0, 6, 4))
	put("seahorse", -56, -8, -190, 2, turn(0, 40, 0))
	put("whale", -128, -120, -360, 1.5, turn(0, 18, 0))
	put("coral", 62, -70, -126, 1.7, turn(0, 20, 0))

	-- What one does here: up through the rings, star after star.
	for index, q in { { -33, -30, -80 }, { -30, 27, -96 }, { -34, 70, -146 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -31, 42, -108 }, { -33, 55, -126 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero as a diver: white, coral and lamp yellow, so that they shine in the dark.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xFF7A5E,
		tip = 0xFFD66E,
		main = 0xFFF4E4,
		second = 0xFF9A3E,
		accent = 0x2AC4C8,
		metal = 0xFFC22E,
		glow = 0x9FF4E6,
	}
	look.face = { eye = 0x1E9A98, eye2 = 0xC8FFF4, brow = 0xB04A1E, lash = 0x35203F, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.6, -3.4, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi + 0.32, 0))
	hero:Pose("hop")
	hero:Face("open") -- she has eyes for him alone
	hero:LookAt(upright(39, -8, -196).Position)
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
