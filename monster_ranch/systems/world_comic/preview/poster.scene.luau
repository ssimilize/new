-- The poster of Comic City: a hero with a fist up, and the masked comet a hundred studs tall behind them. One look must say it, at 256
-- pixels too. python tools/shot.py world_comic/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	s:Play({ systems = {}, clients = { "world_comic", "hero" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("comic", 0)
	Kit:Ready(Kit:Names("comic"), 60)
	s:Step(1)
	s:PaintedSky()

	-- Everything hangs in front of one lens: x right, y up, z towards it.
	local eye = CFrame.new(300, 1000, 60)
		* CFrame.Angles(0, math.rad(20), 0)
		* CFrame.Angles(math.rad(16), 0, 0)
	local function put(name: string, x: number, y: number, z: number, scale: number, turn: any?, colour: any?)
		local flat = CFrame.fromMatrix(
			(eye * CFrame.new(x, y, z)).Position,
			eye.XVector,
			Vector3.yAxis,
			eye.XVector:Cross(Vector3.yAxis)
		)
		return Kit:Put("comic/" .. name, flat * (turn or CFrame.identity), {
			scale = scale,
			shadow = false,
			colour = colour,
		})
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new((eye * CFrame.new(x, y, z)).Position) * eye.Rotation
	end
	local function turn(x: number, y: number, z: number): CFrame
		return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end

	-- The comet, whole, on its tower: one fist up, the cape in the wind.
	local BIG = 1.36
	local x, y, z = 44, -70, -215
	put("comet_cape", x, y + 60 * BIG, z, BIG, turn(6, -14, 4))
	put("comet_body", x, y, z, BIG)
	put("comet_head", x, y + 58 * BIG, z, BIG, turn(6, 0, 5))
	put("comet_arm", x + 14.5 * BIG, y + 54 * BIG, z, BIG, turn(0, 0, -6))
	put("storey_one", x, y - 60 * 1.5, z, 1.5, turn(6, -24, 0))

	-- The city: houses and bangs.
	put("block", -150, -205, -330, 2.2, turn(0, 24, 0))
	put("block", 190, -140, -330, 1.8, turn(0, -30, 0))
	put("bang_pow", -84, 84, -210, 1.9, turn(0, 10, 8))

	-- Two small ones: one reads and cheers, one flies along.
	put("book", 25, -28, -64, 0.7, turn(12, -10, 0))
	put("hero_bunny", 24, -27, -60, 1.6, turn(0, -16, 0))
	put("fly_bear", -46, -12, -84, 1.6, turn(0, 24, -24))

	-- What one does here: up through the rings, star after star.
	for index, p in { { -30, -30, -62 }, { -25, 14, -92 }, { -26, 58, -150 } } do
		put("ring", p[1], p[2], p[3], 2.6, turn(-24, 24, -28 + index * 6))
	end
	for _, p in { { -24, 28, -108 }, { -22, 41, -128 } } do
		put("star", p[1], p[2], p[3], 2.4, turn(0, 10, 12))
	end

	-- The hero, a fist up, in print colours.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0xFFB300,
		tip = 0xFF3B3F,
		main = 0xFF3B3F,
		second = 0x1B5FE0,
		accent = 0xFFD21F,
		metal = 0xFFD21F,
		glow = 0x1BB4FF,
	}
	look.face = { eye = 0x7A3DFF, eye2 = 0xFF8AE0, brow = 0x2C6E9F, lash = 0x2A1650, glow = 0x59F3FF }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	hero:Place(at(-3.7, -5.8, -10.9) * CFrame.Angles(0, 0, -0.42) * CFrame.Angles(0, math.pi - 0.25, 0))
	hero:Pose("hop")
	hero:Wind(eye:VectorToWorldSpace(Vector3.new(4, 10, -7)))
	s:Camera(eye, 62)
	for _ = 1, 40 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	s:Shot("poster")
end
