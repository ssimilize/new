-- The poster of Neon Stage: who sings, and who sings along a hundred studs tall behind them. One look must say it, at 256
-- pixels too. python tools/shot.py world_neon/poster --strip 0 --size 1024x1024 --scale 1
return function(s)
	s:Play({ systems = {}, clients = { "world_neon", "hero" } }, function() end)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("neon", 0)
	Kit:Ready(Kit:Names("neon"), 60)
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
		return Kit:Put("neon/" .. name, flat * (turn or CFrame.identity), {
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

	-- She, whole, from the shoes to the ears: the microphone at her mouth, the other hand up.
	local BIG = 1.42
	local x, y, z = 48, -66, -215
	put("idol_body", x, y, z, BIG)
	local neck = turn(4, 0, 5)
	put("idol_head", x, y + 48 * BIG, z, BIG, neck)
	put("idol_hair", x, y + 48 * BIG, z, BIG, neck)
	put("idol_arm", x + 10.5 * BIG, y + 45 * BIG, z, BIG, turn(0, 0, 8))
	put("idol_arm_left", x - 10.5 * BIG, y + 45 * BIG, z, BIG)
	for side = -1, 1, 2 do
		-- The tails hang from the head: from its middle to the bow, then out.
		local half = if side < 0 then turn(0, 180, 0) else CFrame.identity
		local bow = neck * CFrame.new(side * 20 * BIG, 33 * BIG, -7 * BIG)
		put("idol_tail", x, y + 48 * BIG, z, BIG, bow * half * turn(0, 0, 10))
	end
	put("record", x, y, z, 3.1, turn(4, 0, 0))

	-- The show: beams from behind her, screens with our pets, stands full of lights.
	local pink, cyan = Color3.fromRGB(255, 60, 160), Color3.fromRGB(50, 225, 255)
	put("beam", -60, -120, -300, 2.6, turn(0, 0, 24), pink)
	put("beam", 60, -120, -300, 2.6, turn(0, 0, -24), cyan)
	put("beam", -120, -130, -300, 2.6, turn(0, 0, 40), cyan)
	put("beam", 120, -130, -300, 2.6, turn(0, 0, -40), pink)
	put("screen_frog", -158, 62, -280, 2.1, turn(12, 26, 4))
	put("screen_chick", 158, 62, -280, 2.1, turn(12, -26, -4))
	for side = -1, 1, 2 do
		for row = 0, 1 do
			local lean = turn(28, -side * (30 - row * 6), 0)
			local px, py, pz = side * (128 + row * 8), -58 - row * 50, -230 + row * 40
			put("stand", px, py, pz, 1.5, lean)
			put("stand_sticks", px, py, pz, 1.5, lean)
		end
	end

	-- Two who cheer, on a record at the right hand.
	put("record", 25, -29, -64, 0.72, turn(10, 0, 0))
	put("fan_bunny", 29.5, -28.4, -60, 1.5, turn(0, -18, 0))
	put("fan_cat", 20, -28.6, -58, 1.4, turn(0, -8, 0))

	-- What one does here: up through the notes, star after star.
	for index, p in { { -30, -30, -62 }, { -27, 8, -92 }, { -36, 58, -150 } } do
		put("ring", p[1], p[2], p[3], 2.6, turn(-24, 24, -28 + index * 6))
	end
	for _, p in { { -31, -10, -72 }, { -29, 24, -108 }, { -30, 41, -128 } } do
		put("star", p[1], p[2], p[3], 2.4, turn(0, 10, 12))
	end

	-- The hero, a fist up, in the colours of the star choir.
	local Hero = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(s.game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local look = table.clone(Looks.fall)
	look.colours = {
		skin = 0xFFE0C8,
		hair = 0x35D8FF,
		tip = 0xFF5FB4,
		main = 0xFFFFFF,
		second = 0x3A2AA8,
		accent = 0xFF3D9E,
		metal = 0xFFD84A,
		glow = 0x59F3FF,
	}
	look.face = { eye = 0x7A3DFF, eye2 = 0xFF8AE0, brow = 0x2C6E9F, lash = 0x2A1650, glow = 0x59F3FF }
	local hero = Hero.New({ look = look, now = true, own = true, stage = s.Core.Stage })
	-- She comes out of the first note, on her way up.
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
