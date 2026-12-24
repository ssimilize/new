-- The poster of the Dragon Castles: a dragon before the full moon, on a castle that is too small for him, and a hero who flies up to
-- him. One look must say it, at 256 pixels too. python tools/shot.py world_castle/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	local out = s:Play({ systems = {}, clients = { "world_castle", "hero" } }, function() end)
	local Castle = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.WorldCastle
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("castle", 0)
	-- The sun stands behind the left shoulder of the lens: nobody on a poster has his face in the shade.
	s.Core.Stage.Light:Push("poster", { clock = 14.8, latitude = 10 }, 0)
	Kit:Ready(Kit:Names("castle"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(-78), 0)
		* CFrame.Angles(math.rad(17), 0, 0)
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
			"castle/" .. name,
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

	-- The moon. Without her face: two eyes behind one head confuse.
	local moon = CFrame.new((eye * CFrame.new(150, 150, -900)).Position) * eye.Rotation
	Kit:Put("castle/moon", moon, { scale = 6.4, shadow = false })

	-- The castle, and the dragon upright on it, his wings wide open.
	put("storey_gate", 62, -196, -250, 1.5, turn(0, -10, 0))
	put("hoard", 62, -112, -250, 1.5, turn(0, -14, 0))
	local Dragon = out:require(Castle.Dragon)
	local dragon = Dragon.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 2.6)
	local face = (eye * CFrame.new(38, 34, -190)).Position
	Dragon.Pose(
		dragon,
		upright(62, -44, -252) * turn(-68, 0, 0),
		CFrame.lookAt(face, face * 2 - (eye * CFrame.new(96, 6, -60)).Position),
		0.55,
		{ open = 1, angry = 1, flap = 0.6 }
	)

	-- The land.
	put("castle", -120, -96, -330, 1.3, turn(0, 24, 0))
	put("puff", 128, -104, -200, 2.4)
	put("puff", -14, -112, -190, 2)

	-- A knight on the wall, with what he came for.
	put("knight_cat", 80, -69, -216, 3.4, turn(4, -22, 0))
	put("lance", 93, -47, -205, 2.9, turn(6, 0, 4))
	put("mallow_done", 90, 5, -194, 8, turn(0, -20, 4))
	-- One breath, and it is done: the joke of this world in one look.
	local mouth = (eye * CFrame.new(50, 25, -182)).Position
	local goal = (eye * CFrame.new(94, 9, -214)).Position
	Kit:Put(
		"castle/jet",
		CFrame.lookAt(mouth, mouth * 2 - goal) * CFrame.Angles(0, 0, 0.6),
		{ scale = 0.95, shadow = false }
	)
	for _, q in { { 74, 26, 30 }, { 108, 26, -24 }, { 114, 6, -60 } } do
		put("flame", q[1], q[2], -216, 3, turn(0, 0, q[3])) -- behind it: nothing before its laughing face
	end

	-- A baby dragon, right behind the hero through the first ring.
	local Drakes = out:require(Castle.Drakes)
	local drake = Drakes.New({
		Put = function(_, name: string, cframe: CFrame, options: any)
			return Kit:Put(name, cframe, options)
		end,
		At = function()
			return eye
		end,
	}, 1.15)
	Drakes.Step(drake, upright(-29.5, -30.5, -64) * turn(-8, 16, -12), 0.3)

	-- What one does here: up through the rings, star after star.
	for index, q in { { -27, -28, -76 }, { -30, 20, -92 }, { -34, 66, -150 } } do
		put("ring", q[1], q[2], q[3], 2.4, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -30, 35, -108 }, { -30, 50, -128 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero in teal, white and gold.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xFFF1C8,
		tip = 0xFFC23A,
		main = 0x1FB5A8,
		second = 0xFFF7E8,
		accent = 0xFFC22E,
		metal = 0xFFC22E,
		glow = 0x7FFFE0,
	}
	look.face = { eye = 0x12968C, eye2 = 0x9FFFE8, brow = 0xB5762A, lash = 0x2E2A5E, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-3.5, -4.9, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi - 0.25, 0))
	hero:Pose("hop")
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
