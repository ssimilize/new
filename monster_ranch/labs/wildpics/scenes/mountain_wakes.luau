return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	W.tufts()
	W.hills()
	local put = W.put
	local GRASS, FRESH, DEEP = 0x63C945, 0x8FE055, 0x45AE40

	-- A cat as large as a hill, lying in the meadow like a loaf: head on the paws, back up behind it, tail around it.
	local PUFF = { { 0, 20, 0, 50 }, { -46, 34, -34, 62 }, { -104, 26, -44, 58 }, { -150, 8, -30, 44 } }
	local solid = W.Shape.puff(PUFF, { detail = 9, blend = 0.45, colour = GRASS }):Lumps(2.4, 40, 3)
	W.recipe("toon/wp_giant", function(make)
		local Shape, Craft = make.Shape, make.Craft
		local body = Shape.puff(PUFF, { detail = 9, blend = 0.45, colour = GRASS }):Lumps(2.4, 40, 3)
		for _, side in { -1, 1 } do
			local ear = Shape.lathe(
				{ { 0, 30 }, { 7, 20 }, { 15, 6 }, { 17, -4 }, { 0, -8 } },
				{ sides = 10, smooth = 2, colour = GRASS }
			)
			ear:Scale(1.15, 1.25, 0.7):Turn(8, 0, side * -16)
			local inner = Shape.lathe(
				{ { 0, 24 }, { 5, 16 }, { 10, 4 }, { 0, -2 } },
				{ sides = 10, smooth = 2, colour = 0xFFA9BC }
			)
			ear:Add(inner:Scale(1, 1.1, 0.5):Turn(8, 0, side * -16), 0, 2, 7)
			body:Add(ear, 27 * side + 2, if side < 0 then 70 else 64, 14)
		end
		local function away(x, y, z) -- nothing is painted over her face
			return sqrt((x * 0.8) ^ 2 + (y - 24) ^ 2 + (z - 46) ^ 2) / 44 - 1
		end
		body:Split(function(x, y, z)
			return min(W.soft(x + z * 0.4, y + z, 58, 2) - 0.2, away(x, y, z))
		end, FRESH)
		body:Split(function(x, y, z)
			return min(W.soft(x - z, y * 1.4, 46, 6) - 0.36, away(x, y, z))
		end, DEEP)
		body:Split(function(x, y, z)
			return if z < 20 then -1 else 1 - sqrt((x / 24) ^ 2 + ((y - 8) / 17) ^ 2)
		end, 0xE9F7B4)
		return Craft.toon(body, {
			unit = 80,
			line = 0.7,
			strokes = 0,
			shine = false,
			shade = 0.24,
			face = {
				x = 0,
				y = 31,
				size = 20,
				mouth = "laugh",
				teeth = 1,
				apart = 0.86,
				wide = 0.55,
				lip = 0xD9E89A,
				look = { -0.35, -0.3 },
				cute = true,
				lid = 0.12,
				one = { lid = 1 },
				nose = { colour = 0xFF8FA8 },
				cheeks = 0xFF9FB0,
				iris = 0xF2A21E,
				cell = 2,
			},
		})
	end)
	W.recipe("toon/wp_paw", function(make)
		local Shape = make.Shape
		local paw = Shape.ball(V(34, 22, 46), 5, 2.4):Paint(GRASS)
		for i = -1, 1 do
			paw:Add(Shape.ball(V(12, 13, 14), 4):Paint(FRESH), i * 10.5, -3, 18)
		end
		return make.Craft.toon(paw, { unit = 40, line = 0.6, strokes = 0, shine = false })
	end)
	W.recipe("toon/wp_tail", function(make)
		local Shape = make.Shape
		local tail = Shape.tube(
			{ { -60, 10, 0 }, { -30, 9, 26 }, { 10, 8, 36 }, { 44, 8, 26 }, { 58, 12, 6 } },
			function(t)
				return 12 - t * 4
			end,
			{ sides = 12, smooth = 4, colour = GRASS }
		)
		tail:Split(function(x)
			return sin(x * 0.16) - 0.35
		end, DEEP)
		return make.Craft.toon(tail, { unit = 40, line = 0.6, strokes = 0, shine = false })
	end)

	local function height(x, z)
		return W.soft(x, z, 90, 1) * 0.5
	end
	W.meadow("toon/wp_ground", 1200, 52, height, { z = -380, wave = 80 })
	W.meadow("toon/wp_front", 150, 60, function(x, z)
		return height(x, z) + 0.05
	end, { z = 60, wave = 46 })
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end
	local at = CFrame.new(26, 0, -70) * CFrame.Angles(0, rad(-10), 0)
	put("toon/wp_giant", at)
	put("toon/wp_paw", at * CFrame.new(-26, 8, 50) * CFrame.Angles(0, rad(-8), 0))
	put("toon/wp_paw", at * CFrame.new(24, 8, 52) * CFrame.Angles(0, rad(10), 0))
	put("toon/wp_tail", at * CFrame.new(-150, 0, 14) * CFrame.Angles(0, rad(-20), 0))
	-- What grew on her back in a hundred years
	local function back(x, z, turn, sink)
		return at
			* CFrame.new(x, (solid:Top(x, z) or 0) - (sink or 0.5), z)
			* CFrame.Angles(0, rad(turn or 0), 0)
	end
	for i, t in
		{
			{ -26, -20, 0.9 },
			{ -72, -24, 1.1 },
			{ -98, -10, 1 },
			{ -120, -22, 1.15 },
			{ -142, -8, 0.9 },
			{ -64, 6, 0.75 },
			{ -84, 0, 0.7 },
			{ -164, -10, 0.8 },
			{ 4, -12, 0.7 },
			{ -112, 4, 0.7 },
			{ -132, 12, 0.6 },
			{ -56, 22, 0.6 },
			{ -70, 20, 0.7 },
			{ -112, 14, 0.75 },
			{ -100, 20, 0.6 },
			{ -146, 8, 0.7 },
			{ 26, -8, 0.6 },
			{ -10, -34, 0.9 },
			{ -92, -34, 1.2 },
		}
	do
		put("toon/lolly", back(t[1], t[2], i * 67, 1), nil, nil, nil, t[3])
	end
	put("toon/cottage", back(-60, -12, 24, 4), nil, nil, nil, 0.72)
	put("toon/cottage", back(-88, 15, 6, 7), nil, nil, nil, 0.6)
	put("toon/treehouse", back(-134, -2, 10, 1), nil, nil, nil, 0.9)
	put("toon/mill", back(-74, -30, 12, -29), nil, nil, nil, 0.34)
	put("toon/mill_sails", back(-74, -30, 12, -29), nil, nil, nil, 0.34)
	-- three players who only wanted to pick flowers
	W.looks()
	W.hero(up(-24, 46, -28), "open", { look = W.fall }):LookAt((at * CFrame.new(-14, 32, 50)).Position)
	W.hero(up(-17, 44, -40), "wave", { look = W.storm }):LookAt((at * CFrame.new(-14, 32, 50)).Position)
	W.hero(up(-33, 40, -34), "stand", { look = W.mint }):LookAt((at * CFrame.new(-14, 32, 50)).Position)
	W.pet("staticat", 1, 2.5, up(-20.6, 47, -25)):LookAt((at * CFrame.new(-14, 32, 50)).Position)
	W.pet("budling", 1, 2.4, up(-28.5, 44, -20)):LookAt((at * CFrame.new(-14, 32, 50)).Position)
	for i = 1, 60 do
		put(
			"toon/wp_tuft",
			up((i * 37.7) % 110 - 66, 66 - (i * 13.3) % 60, i * 77),
			nil,
			nil,
			nil,
			0.5 + i % 4 * 0.15
		)
	end
	for i, f in { { -40, 52 }, { -8, 56 }, { 6, 48 }, { -52, 44 }, { 20, 52 }, { -30, 58 } } do
		put(
			if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies",
			up(f[1], f[2], i * 50),
			nil,
			nil,
			nil,
			0.9
		)
	end
	for i, h in { { -260, -260, 1.4 }, { 190, -260, 1.5 }, { 300, -330, 1.8 }, { -360, -330, 1.9 } } do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	-- the ground shakes: dust under her paws
	for i = 1, 14 do
		local p = (at * CFrame.new(-52 + i * 7.6, 1.5, 76 + sin(i * 2) * 3)).Position
		W.sprite(p, 7 + i % 3 * 2, "puff", 0xF3F0D8, 0.25, 0, i * 50)
	end
	W.ready()
	W.cam(V(-22, 4.5, 74), V(-13, 38, -60), 58)
	W.run(1.2)
	s:Shot("a")
end
