-- The poster of the Pirate Sky: a kraken as large as an island hugs a pirate ship and is very happy; somebody flies past them both.
-- One look must say it, at 256 pixels too. python tools/shot.py world_pirate/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_pirate", "hero" } }, function() end)
	local Pirate = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldPirate
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("pirate", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 13.9, latitude = 57 }, 0)
	Kit:Ready(Kit:Names("pirate"), 60)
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
			"pirate/" .. name,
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

	local Kraken = out:require(Pirate.Kraken)
	local kraken = Kraken.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 1.56)
	local body = upright(36, -30, -238) * turn(-2, -10, 3)
	-- The ship low before his chest: his eyes and his laugh are what one must see.
	local low = body * CFrame.new(0, -30, 6)
	Kraken.Pose(kraken, body, {
		look = "happy",
		mouth = "open",
		arms = Kraken.Arms(low, 1.42, 0.7, 1),
	})
	Kit:Put(
		"pirate/ship",
		low * CFrame.new(4, -20, 44 * 1.42) * turn(4, 82, 0),
		{ scale = 1, shadow = false }
	)

	-- His crew, who are not impressed, and who else is on the way.
	put("sailor", 66, -52, -96, 1.25, turn(0, -22, -5))
	put("boat", 66, -56, -96, 1.7, turn(0, 40, 0))
	put("shark", -58, -62, -128, 1.25, turn(0, 24, 14))
	put("lighthouse", -150, -96, -340, 1.3, turn(0, 24, 0))
	put("ship", -118, 34, -420, 1, turn(0, 116, 0))

	-- What one does here: up through the wheels, star after star.
	for index, q in { { -33, -30, -80 }, { -30, 27, -96 }, { -34, 70, -146 } } do
		put("ring", q[1], q[2], q[3], 2.2, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -31, 42, -108 }, { -33, 55, -126 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero as one of the crew: red, cream and navy.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xFF7A3C,
		tip = 0xFFD05A,
		main = 0xE0384C,
		second = 0xFFF4DE,
		accent = 0x2C3A78,
		metal = 0xFFC22E,
		glow = 0x9FF4E6,
	}
	look.face = { eye = 0x1E9A98, eye2 = 0xC8FFF4, brow = 0xB04A1E, lash = 0x35203F, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-4.6, -3.4, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi + 0.32, 0))
	hero:Pose("hop")
	hero:Face("open") -- she has eyes for him alone
	hero:LookAt(body.Position)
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
