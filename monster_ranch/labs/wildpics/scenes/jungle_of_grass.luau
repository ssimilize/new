return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	W.hills()
	W.looks()
	local put = W.put
	local function height(x, z)
		return W.soft(x, z, 40, 1) * 0.9 + max(0, abs(x) - 14) * 0.08
	end
	W.meadow("toon/wp_ground", 260, 70, height, {
		z = -70,
		wave = 40,
		grass = 0x4FAF3C,
		light = 0x74CC48,
		dark = 0x3A9440,
		after = function(g)
			g:Split(function(x, _, z)
				local way = 5 * sin(z / 15 + 0.4) + 1
				return 4.6 + sin(z * 0.7) * 0.4 - abs(x - way)
			end, 0xC98F58)
		end,
	})
	-- blades as tall as trees, four of them
	for k = 1, 4 do
		W.recipe("toon/wp_blade" .. k, function(make)
			local Shape = make.Shape
			local all = Shape.new()
			for j = 1, 3 do
				local tall, lean = 26 + (j * k * 7) % 16, 5 + (j * 3 + k * 2) % 7
				local b = Shape.tube(
					{
						{ 0, -1, 0 },
						{ lean * 0.12, tall * 0.4, 0 },
						{ lean * 0.5, tall * 0.8, 0 },
						{ lean * 1.5, tall, 0 },
					},
					function(t)
						return 1.5 * (1 - t) ^ 0.7 + 0.05
					end,
					{
						sides = 6,
						smooth = 4,
						cap = "point",
						flat = 0.32,
						colour = ({ 0x57BE3C, 0x3FA341, 0x79D348, 0x2F8F45 })[(j + k) % 4 + 1],
					}
				)
				all:Add(b:Turn(0, j * 125 + k * 40, 0), cos(j * 2.1) * 1.8, 0, sin(j * 2.1) * 1.8)
			end
			return make.Craft.toon(all, { unit = 16, line = 0.14, strokes = 0, shine = false })
		end)
	end
	W.recipe("toon/wp_root", function(make)
		local Shape = make.Shape
		local BARK = 0x9C6238
		local root = Shape.tube(
			{ { -46, -6, -8 }, { -28, 9, -3 }, { -8, 15, 0 }, { 12, 11, 3 }, { 30, 2, 10 }, { 38, -6, 14 } },
			function(t)
				return 7.5 + 4 * sin(t * pi)
			end,
			{ sides = 14, smooth = 5, colour = BARK }
		)
		root:Add(Shape.tube({ { -34, 6, -6 }, { -38, 30, -14 }, { -34, 70, -20 } }, function(t)
			return 13 + 6 * (1 - t)
		end, { sides = 14, smooth = 4, colour = BARK }))
		root:Lumps(1.1, 9, 2)
		root:Split(function(x, y, z)
			return sin(x * 0.7 + y * 0.35 + sin(y * 0.3) * 2) - 0.72
		end, 0x7C4A2A)
		root:Split(function(x, y, z)
			return if x < -24 and y > 26 then -1 else y - 20 - W.soft(x, z, 13, 2) * 3
		end, 0x63B944)
		return make.Craft.toon(root, { unit = 40, line = 0.25, strokes = 0, shine = false })
	end)
	W.recipe("toon/wp_door", function(make)
		local Shape = make.Shape
		local function arch(w, h, thick, colour)
			local line = {}
			for i = 0, 10 do
				local a = i / 10 * pi
				table.insert(line, { cos(a) * w, h + sin(a) * w })
			end
			table.insert(line, { -w, 0 })
			table.insert(line, { w, 0 })
			return Shape.slab(line, thick, { colour = colour })
		end
		local door = arch(3.1, 4.2, 1, 0xF6D79B)
		door:Add(arch(2.4, 4, 1.1, 0xE0483F), 0, 0, 0.3)
		for _, x in { -1.2, 0, 1.2 } do
			door:Add(Shape.box(V(0.12, 5, 0.1)):Paint(0xA62F34), x, 2.6, 0.9)
		end
		door:Add(Shape.ball(V(0.7, 0.7, 0.7), 3):Paint(0xFFC93C), 1.5, 2.8, 1.1)
		door:Add(Shape.ball(V(7.4, 0.8, 3.4), 4, 3):Paint(0xC9C2D6), 0, 0, 1.4)
		return make.Craft.toon(door, { unit = 7, line = 0.12, strokes = 0, shine = false })
	end)
	W.recipe("toon/wp_pane", function(make)
		local Shape = make.Shape
		return { make.Craft.piece(Shape.ball(V(1.7, 1.7, 0.5), 5):Paint(0xC97A14), "Neon", { light = true }) }
	end)
	W.recipe("toon/wp_drop", function(make)
		return {
			make.Craft.piece(
				make.Shape.ball(V(1.7, 1.6, 1.7), 5):Paint(0xBFF0FF),
				"SmoothPlastic",
				{ transparency = 0.25, reflectance = 0.2, tile = false }
			),
		}
	end)
	W.recipe("toon/wp_shroom", function(make)
		local Shape = make.Shape
		local stem = Shape.lathe(
			{ { 1.7, 0 }, { 1.1, 3 }, { 1.4, 7.5 } },
			{ sides = 12, smooth = 2, colour = 0xFFF3DC }
		)
		local cap = Shape.lathe(
			{ { 0, 5 }, { 3.6, 4 }, { 6, 0.9 }, { 5.4, -0.6 }, { 0, 0.2 } },
			{ sides = 20, smooth = 3, colour = 0xF0483F }
		)
		cap:Scatter(Shape.ball(V(1.9, 0.7, 1.9), 3):Paint(0xFFFFFF), 9, 4, {
			apart = 2.4,
			where = function(_, y)
				return y > 1.4
			end,
		})
		return make.Craft.toon(stem:Add(cap, 0, 7, 0):Bend(12, 30), { unit = 9, line = 0.16, strokes = 0 })
	end)
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end

	local ride = W.pet("staticat", 1, 9, up(3, 9, 258))
	W.run(0.6)
	local seat = ride:Anchor("back").WorldCFrame.Position
	local hero =
		W.hero(CFrame.new(seat + V(-0.9, 0.5, 0.5)) * CFrame.Angles(0, rad(222), 0), "sit", { floor = false })
	hero.Still = true
	ride:LookAt(V(5, 6, 34))
	hero:LookAt(V(4, 7, 34))
	print("seat", seat - ride.place.Position)
	put("toon/wp_root", -17, 0, -20, 8)
	local door = CFrame.new(-15.5, 0.4, -8.4) * CFrame.Angles(0, rad(12), 0)
	put("toon/wp_door", door)
	put("toon/wp_pane", door * CFrame.new(0, 4.9, 0.95), nil, nil, nil, 0.8)
	put("toon/decor_snail", up(17, -6, -38), nil, nil, nil, 1.35)
	put("toon/wp_shroom", up(27, -17, 0), nil, nil, nil, 1.5)
	put("toon/wp_shroom", up(32, -9, 60), nil, nil, nil, 0.9)
	put("toon/wp_shroom", up(-7, -30, 10), nil, nil, nil, 0.8)
	local blades = {
		{ -30, 6, 1 },
		{ -36, -6, 1.1 },
		{ 34, 4, 1.05 },
		{ 30, 12, 0.9 },
		{ 40, -18, 1.2 },
		{ 14, -34, 1 },
		{ 24, -40, 1.1 },
		{ 4, -52, 1.1 },
		{ -6, -60, 1.2 },
		{ 34, -48, 1.2 },
		{ -18, -56, 1.2 },
		{ 46, -40, 1.3 },
		{ 14, -66, 1.3 },
		{ -30, -70, 1.4 },
		{ 30, -76, 1.4 },
		{ -44, -50, 1.4 },
		{ 52, -8, 1.1 },
		{ -24, 16, 0.7 },
	}
	for i, b in blades do
		put("toon/wp_blade" .. (i % 4 + 1), up(b[1], b[2], i * 83), nil, nil, nil, b[3])
	end
	for i, f in { { 21, 8, 5 }, { -25, -2, 6 }, { 9, -24, 6 }, { 40, -28, 7 } } do
		put(
			if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies",
			up(f[1], f[2], i * 50),
			nil,
			nil,
			nil,
			f[3]
		)
	end
	for i, d in { { -9.5, 1, 5, 1 }, { 11, 1.1, 10, 1.3 }, { 13, 0.9, 8.6, 0.8 }, { -12.5, 0.9, 8, 0.7 } } do
		put("toon/wp_drop", CFrame.new(d[1], height(d[1], d[3]) + d[4] * 0.7, d[3]), nil, nil, nil, d[4])
	end
	for i = 1, 16 do
		W.sprite(
			V((i * 13.7) % 50 - 25, 6 + (i * 7.3) % 18, -4 - (i * 5.1) % 30),
			0.7 + i % 3 * 0.35,
			"glow",
			0xFFF2A0,
			0.15,
			1
		)
	end
	local p = W.part(
		V(0.1, 0.1, 0.1),
		door * CFrame.new(3, 6, 6),
		W.hex(0xFFFFFF),
		nil,
		{ Transparency = 1, CastShadow = false }
	)
	local lamp = Instance.new("PointLight")
	lamp.Color, lamp.Range, lamp.Brightness = W.hex(0xFFC070), 16, 1.4
	lamp.Parent = p
	W.ready()
	W.cam(V(1, 3.8, 30), V(1.4, 8.4, -8), 50)
	W.run(1.35)
	s:Shot("a")
end
