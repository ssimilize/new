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

	-- The comet, behind the hero, over everything: one fist up, the cape across the sky.
	local BIG = 1.75
	local x, y, z = 6, -84, -215
	put("comet_cape", x, y + 60 * BIG, z, BIG, turn(6, 0, 4))
	put("comet_body", x, y, z, BIG)
	put("comet_head", x, y + 58 * BIG, z, BIG, turn(8, 0, 5))
	put("comet_arm", x + 14.5 * BIG, y + 54 * BIG, z, BIG, turn(0, 0, -6))
	put("storey_one", x, y - 60 * 2.2, z, 2.2)

	-- The city: houses, a page, bangs.
	put("block", -150, -120, -330, 1.7, turn(0, 24, 0))
	put("block", 160, -130, -330, 1.8, turn(0, -30, 0))
	put("bang_pow", -86, 66, -210, 2.1, turn(0, 10, 8))
	put("bang_zap", 88, -10, -200, 1.7, turn(0, -12, -6))

	-- Two small ones on a book at each hand.
	for side = -1, 1, 2 do
		put("book", side * 34, -27, -64, 0.8, turn(12, side * -10, 0))
		put(if side < 0 then "hero_cat" else "hero_bunny", side * 33, -26, -60, 1.6, turn(0, -side * 20, 0))
	end
	put("fly_bear", -44, 6, -84, 1.7, turn(0, 24, -24))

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
	hero:Place(at(0, -5.6, -9.4) * CFrame.Angles(0, math.pi - 0.3, 0))
	hero:Pose("hop")
	hero:Wind(eye:VectorToWorldSpace(Vector3.new(4, 10, -7)))
	s:Camera(eye, 62)
	for _ = 1, 40 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	s:Shot("poster")
end
