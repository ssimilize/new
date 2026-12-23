-- The poster of the Lost Halls: the shadow of a monster on the wall, the shy sock that throws it, and a hero who flies up
-- to it. One look must say it, at 256 pixels too. python tools/shot.py world_halls/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	s:Play({ systems = {}, clients = { "world_halls", "hero" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("halls", 0)
	Kit:Ready(Kit:Names("halls"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(82), 0)
		* CFrame.Angles(math.rad(16), 0, 0)
	local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?): any
		local flat = CFrame.fromMatrix(
			(eye * CFrame.new(x, y, z)).Position,
			eye.XVector,
			Vector3.yAxis,
			eye.XVector:Cross(Vector3.yAxis)
		)
		return Kit:Put("halls/" .. name, flat * (turn or CFrame.identity), { scale = scale, shadow = false })
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new((eye * CFrame.new(x, y, z)).Position) * eye.Rotation
	end
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end

	-- The wall, the shadow on it, and before it who throws it.
	local wall = put("corner", 24, -4, -300, 2.05, turn(0, -6, 0))
	Kit:Put("halls/shadow", wall:GetPivot() * CFrame.new(12, -96, 13.5), { scale = 2.15, shadow = false })
	put("sock_left", 84, -94, -205, 5.6, turn(4, -16, 5))

	-- The land: pools below, a door, a plant.
	put("pool_ring", -70, -150, -230, 1)
	put("pool_smile", 40, -160, -190, 1)
	put("frame", -120, 10, -330, 1.3, turn(0, 24, 0))

	-- A small one that looks out of a laundry basket.
	put("sock_lagoon", 4, -38, -62, 0.8, turn(4, -4, -5))
	put("nest", 4, -38.5, -61, 1.6, turn(4, -4, 0))

	-- What one does here: up through the rings, star after star.
	for index, q in { { -27, -28, -76 }, { -30, 20, -92 }, { -34, 66, -150 } } do
		put("ring", q[1], q[2], q[3], 2.4, turn(-24, 24, -28 + index * 6))
	end
	for _, q in { { -30, 35, -108 }, { -30, 50, -128 } } do
		put("star", q[1], q[2], q[3], 2.4, turn(0, 10, 12))
	end

	-- The hero in white, gold and sky blue.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xFFC93A,
		tip = 0xFF9A3C,
		main = 0x2F7BE6,
		second = 0xFFF7E8,
		accent = 0xFFC22E,
		metal = 0xFFC22E,
		glow = 0x7FD4FF,
	}
	look.face = { eye = 0x2F7BE6, eye2 = 0x9FE8FF, brow = 0xB5762A, lash = 0x2E2A5E, glow = 0xFFE27A }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-3.5, -4.9, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi - 0.25, 0))
	hero:Pose("hop")
	hero:Wind(eye:VectorToWorldSpace(Vector3.new(4, 10, -7)))
	s:Camera(eye, 62)
	for _ = 1, 40 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	s:Shot("poster")
end
