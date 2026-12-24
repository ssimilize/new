return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("shrine", 0)
	W.tufts()
	W.hills()
	W.looks()
	local put = W.put
	local FUR, BELLY, GRASS = 0xEFC48A, 0xFFF1D8, 0x6CCB46
	local function height(x, z)
		return W.soft(x, z, 90, 1) * 0.5
	end
	W.meadow("toon/wp_ground", 1200, 52, height, { z = -380, wave = 80 })
	W.meadow("toon/wp_front", 220, 60, function(x, z)
		return height(x, z) + 0.05
	end, { z = 40, wave = 50 })
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end

	local PUFF = { { -30, 12, 0, 25 }, { -8, 14, -4, 27 }, { 16, 14, -4, 27 }, { 38, 12, -2, 24 } }
	local function press(shape)
		return shape:Warp(function(x, y, z)
			return x, if y > 27 then 27 + (y - 27) * 0.22 else y, z
		end)
	end
	local solid = press(W.Shape.puff(PUFF, { detail = 10, blend = 0.5 }))
	-- A great dog who has been asleep for so long that a ranch stands on him.
	W.recipe("toon/wp_dog", function(make)
		local Shape = make.Shape
		local body = press(Shape.puff(PUFF, { detail = 10, blend = 0.5, colour = FUR }))
		body:Split(function(x, y, z)
			return y - 23.4 - 1.6 * sin(x * 0.5) - 1.1 * sin(x * 0.23 + z)
		end, GRASS)
		body:Split(function(x, y, z)
			return if y < 26 then -1 else W.soft(x, z, 26, 4) - 0.2
		end, 0x8FDD58)
		return make.Craft.toon(body, { unit = 50, line = 0.4, strokes = 0, shine = false, shade = 0.22 })
	end)
	W.recipe("toon/wp_doghead", function(make)
		local Shape = make.Shape
		local head = Shape.ball(V(42, 33, 34), 9, 2.3):Paint(FUR)
		head:Split(function(x, y, z)
			return if z < 4 then -1 else 1 - sqrt((x / 11) ^ 2 + ((y + 7) / 10) ^ 2)
		end, BELLY)
		for _, side in { -1, 1 } do
			local ear = Shape.ball(V(11, 27, 8), 6, 2.2):Paint(0xB86A2E)
			head:Add(ear:Turn(0, 0, side * 16), side * 20.5, -1, -1)
		end
		return make.Craft.toon(head, {
			unit = 34,
			line = 0.4,
			strokes = 0,
			shine = false,
			shade = 0.2,
			face = {
				x = 0,
				y = 3,
				size = 10,
				mouth = "smile",
				lid = 1,
				cute = true,
				nose = { colour = 0x5A3030 },
				cheeks = 0xFF9A8A,
				cell = 1.2,
				apart = 0.95,
				wide = 0.7,
			},
		})
	end)
	W.recipe("toon/wp_dogpaw", function(make)
		local Shape = make.Shape
		local paw = Shape.ball(V(17, 11, 24), 5, 2.4):Paint(FUR)
		for i = -1, 1 do
			paw:Add(Shape.ball(V(6, 6.6, 7), 4):Paint(BELLY), i * 5.2, -1.6, 9.5)
		end
		return make.Craft.toon(paw, { unit = 22, line = 0.35, strokes = 0, shine = false })
	end)
	W.recipe("toon/wp_dogtail", function(make)
		local Shape = make.Shape
		local tail = Shape.tube(
			{ { 0, 6, 0 }, { 12, 7, 6 }, { 23, 15, 8 }, { 25, 26, 6 }, { 19, 33, 5 } },
			function(t)
				return 5 + 2.6 * sin(t * 2.6) - t * 2
			end,
			{ sides = 14, smooth = 5, colour = FUR }
		)
		tail:Split(function(x, y)
			return y - 24 - sin(x * 1.3)
		end, BELLY)
		return make.Craft.toon(tail, { unit = 22, line = 0.35, strokes = 0, shine = false })
	end)
	local at = CFrame.new(4, -2, 0)
	put("toon/wp_dog", at)
	put("toon/wp_doghead", at * CFrame.new(-55, 17, 13) * CFrame.Angles(0, rad(10), 0))
	put("toon/wp_dogpaw", at * CFrame.new(-70, 7, 28) * CFrame.Angles(0, rad(-4), 0))
	put("toon/wp_dogpaw", at * CFrame.new(-39, 7, 27) * CFrame.Angles(0, rad(12), 0))
	put("toon/wp_dogpaw", at * CFrame.new(44, 6, 25) * CFrame.Angles(0, rad(24), 0))
	put("toon/wp_dogtail", at * CFrame.new(47, 3, 0))

	local function on(x, z, turn, sink)
		return at
			* CFrame.new(x, (solid:Top(x, z) or 27) - (sink or 0.15), z)
			* CFrame.Angles(0, rad(turn or 0), 0)
	end
	-- the ranch
	put("toon/cottage", on(-4, -8, 6, 0.4), nil, nil, nil, 1.12)
	put("toon/treehouse", on(39, -9, -10, 0.3), nil, nil, nil, 1.3)
	put("toon/pond", on(18, 6, 0, 0.3), nil, nil, nil, 1.05)
	for r = 0, 2 do
		for k = 0, 4 do
			put(
				if r == 1 then "toon/daisies_pink" else "toon/carrot",
				on(-30 + k * 3, 3 + r * 3.4, k * 40),
				nil,
				nil,
				nil,
				if r == 1 then 0.8 else 2.1
			)
		end
	end
	put("toon/scarecrow", on(-31, -3, 10), nil, nil, nil, 1.3)
	put("toon/lantern", on(8, 12, 0), nil, nil, nil, 1.35)
	put("toon/lantern", on(-14, 11, 180), nil, nil, nil, 1.35)
	put("toon/lolly", on(-26, -13, 0, 1), nil, nil, nil, 0.95)
	put("toon/lolly", on(21, -15, 90, 1), nil, nil, nil, 1)
	-- who works, who rests
	W.pet("budling", 2, 9, on(-19, 14, 160))
	W.pet("staticat", 2, 7.5, on(-8.5, 13, 200))
	W.pet("mudpuff", 2, 8, on(31, 13, 170))
	W.pet("cindlet", 2, 6.4, on(42, 8, 160)):Do("sleep")
	W.hero(on(0, 14, 184), "wave", { look = W.storm })
	-- smoke
	local chimney = on(-9, -10).Position + V(-1, 25.5, 0)
	for i = 0, 6 do
		W.sprite(
			chimney + V(i * 1.7 + sin(i * 1.3), i * 3.1, -i * 0.5),
			2.6 + i * 0.95,
			"smoke",
			0xFFF0E4,
			0.12 + i * 0.09,
			0,
			i * 47
		)
	end
	for _, l in
		{
			on(8, 12).Position + V(0, 8, 1),
			on(-14, 11).Position + V(0, 8, 1),
			on(-4, 1).Position + V(0, 4, 4),
		}
	do
		local p = W.part(
			V(0.1, 0.1, 0.1),
			CFrame.new(l),
			W.hex(0xFFFFFF),
			nil,
			{ Transparency = 1, CastShadow = false }
		)
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness = W.hex(0xFFB050), 20, 2.2
		lamp.Parent = p
	end
	-- somebody small below, for the size
	for i, t in
		{
			{ -110, -60, 1.3 },
			{ 112, -50, 1.2 },
			{ 92, -80, 1.5 },
			{ -84, -90, 1.6 },
			{ 100, 20, 0.8 },
			{ -104, 6, 0.9 },
		}
	do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i, h in { { -230, -230, 1.3 }, { -80, -300, 1.3 }, { 80, -330, 1.6 }, { 210, -230, 1.2 } } do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	for i = 1, 60 do
		put(
			"toon/wp_tuft",
			up((i * 37.7) % 150 - 75, 74 - (i * 13.3) % 40, i * 77),
			nil,
			nil,
			nil,
			0.7 + i % 4 * 0.2
		)
	end
	W.ready()
	W.cam(V(-9, 34, 146), V(-5, 28, 0), 36)
	W.run(1.4)
	s:Shot("a")
end
