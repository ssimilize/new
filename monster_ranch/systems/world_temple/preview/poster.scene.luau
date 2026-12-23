-- The poster of the Temple of the Winds: the god of thunder on his throne, and a hero who flies up to him. One look must say it, at 256
-- pixels too. python tools/shot.py world_temple/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	s:Play({ systems = {}, clients = { "world_temple", "hero" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("temple", 0)
	Kit:Ready(Kit:Names("temple"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(-6), 0)
		* CFrame.Angles(math.rad(16), 0, 0)
	local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?): any
		local flat = CFrame.fromMatrix(
			(eye * CFrame.new(x, y, z)).Position,
			eye.XVector,
			Vector3.yAxis,
			eye.XVector:Cross(Vector3.yAxis)
		)
		return Kit:Put("temple/" .. name, flat * (turn or CFrame.identity), { scale = scale, shadow = false })
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new((eye * CFrame.new(x, y, z)).Position) * eye.Rotation
	end
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end

	-- The god, whole, on his throne on the tower, and the cloud he makes of himself behind him.
	local BIG = 1.25
	local x, y, z = 45, -101, -215
	local HUGE = 2.05
	for _, half in { "storm_left", "storm_right" } do
		put(half, 34, -60, -360, HUGE, turn(6, -4, 0))
	end
	put("throne", x, y, z, BIG)
	put("storey_look", x, y - 60 * 1.5, z, 1.5, turn(0, 11, 0))
	put("hamster", x - 1, y + 47 * BIG, z + 16, 5.4, turn(4, -12, 0))
	put("thunder", x - 1, y + 47 * BIG + 5.2 * 5.4, z + 16, 5.4, turn(4, -12, 0))

	-- The land: a long temple, clouds, a paw.
	put("puff", -96, -112, -210, 3)
	put("puff", 104, -98, -190, 2.4)

	-- Two small ones: a pony that flies along, a statue that was just caught.
	local p = turn(8, -34, 6)
	put("pony", 29, -29, -62, 1, p)
	put("wing", 29 + 1.15, -27.2, -62, 1.16, p * turn(0, 0, 40))
	put("wing", 29 - 1.15, -27.2, -62, 1.16, p * turn(0, 0, 140))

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
