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

	-- She, behind the hero, over everything.
	local BIG = 1.75
	local x, y, z = 0, -82, -215
	put("idol_body", x, y, z, BIG)
	local neck = turn(6, 0, 5)
	put("idol_head", x, y + 48 * BIG, z, BIG, neck)
	put("idol_hair", x, y + 48 * BIG, z, BIG, neck)
	put("idol_arm", x + 10.5 * BIG, y + 45 * BIG, z, BIG, turn(0, 0, 4))
	put("idol_arm", x - 10.5 * BIG, y + 45 * BIG, z, BIG, turn(0, -128, 0))
	put("storey_look", x, y - 60 * 2.6, z, 2.6)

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

	-- Three small ones on a record at each hand.
	for side = -1, 1, 2 do
		put("record", side * 31, -25, -64, 0.72, turn(10, 0, 0))
		put(if side < 0 then "fan_cat" else "fan_bunny", side * 35, -24.4, -60, 1.5, turn(0, -side * 22, 0))
		put(if side < 0 then "fan_bear" else "fan_cat", side * 24, -24.6, -58, 1.3, turn(0, -side * 14, 0))
	end
	-- The light sticks of the first row, out of the dark at the lower edge.
	for index, name in { "pink", "cyan", "gold", "cyan", "pink", "gold", "cyan" } do
		local px = (index - 4) * 9.4
		if index ~= 4 then
			put(
				"stick_" .. name,
				px,
				-27 + math.abs(index - 4) * 0.8,
				-36,
				0.42,
				turn(0, 0, -(index - 4) * 5)
			)
		end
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
