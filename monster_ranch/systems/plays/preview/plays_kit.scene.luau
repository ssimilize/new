-- The things of plays by themselves, no land: quick.  python tools/shot.py plays_kit --strip 2 --size 1136x640
return function(s)
	local c = s:Play({ systems = {}, clients = {} })
	local Kit = s.Core.World.Kit
	local UP = CFrame.new(0, 400, 0)
	c.kernel.Core.UI.Hud:Mode("off")
	local names = {}
	for _, name in Kit:Names() do
		if string.find(name, "^plays/") then
			table.insert(names, name)
		end
	end
	Kit:Ready(names, 90)
	local function put(name, x, y, z, scale, turn)
		return Kit:Put(
			"plays/" .. name,
			UP * CFrame.new(x, y, z) * (turn or CFrame.new()),
			{ scale = scale or 1 }
		)
	end
	local function shot(name, eye, at, wide)
		s:Camera(UP * c.globals.CFrame.lookAt(eye, at), wide)
		s:Step(0.3)
		s:Shot(name)
	end
	put("lawn", 0, 0, 0)
	for n = 1, 8 do
		local a = (n - 0.5) * math.pi / 4
		put("cushion", math.sin(a) * 71, -1, math.cos(a) * 71)
	end
	for n = 1, 12 do
		local a = n * math.pi / 6
		put("lamp", math.sin(a) * 64, -0.5, math.cos(a) * 64)
		if n < 8 then
			put("lamp_on", math.sin(a) * 64, -0.5, math.cos(a) * 64)
		end
	end
	local function ball(name, x, z, scale, back)
		put(name, x, 0, z, scale)
		for side = -1, 1, 2 do
			put(
				"ear",
				x + side * 0.5 * scale,
				1.65 * scale,
				z,
				scale,
				CFrame.Angles(back and -1.25 or 0, 0, -side * (back and 0.5 or 0.38))
			)
		end
		put("flame", x, 1.8 * scale, z, scale * 0.8)
	end
	ball("ball", 0, 0, 12)
	shot("a lawn", Vector3.new(0, 62, 150), Vector3.new(0, 0, 0), 50)
	shot("the ball", Vector3.new(6, 16, 52), Vector3.new(0, 14, 0), 45)
	ball("ball", -4, 40, 3)
	ball("ball_ah", 4, 40, 3, true)
	put("rosette", 9.5, 4, 40, 3)
	put("crown", 9.5, 6, 40, 3)
	put("cushion", -14, 0, 38)
	put("lamp", 14, 0, 38)
	shot("small ones", Vector3.new(0, 7, 62), Vector3.new(0, 3.5, 40), 45)
end
