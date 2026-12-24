return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	W.tufts()
	local function height(x, z)
		local far = max(0, -z - 60) / 100
		return W.soft(x, z, 90, 1) * 0.5 + W.soft(x, z, 170, 5) * 2 * min(1.5, far * far)
	end
	W.meadow("toon/wp_ground", 900, 46, height, { z = -300, wave = 70 })
	W.meadow("toon/wp_front", 130, 60, function(x, z)
		return height(x, z) + 0.04
	end, {
		z = 0,
		wave = 46,
		after = function(g)
			-- a path of sand that winds past everybody to the house
			g:Split(function(x, _, z)
				local way = 6 * sin(z / 17 + 0.6) - 9 + z * 0.35
				return 2.6 + z * 0.02 - abs(x - way)
			end, 0xF6DB9B)
		end,
	})
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end
	W.recipe("toon/wp_saddle", function(make)
		local Shape = make.Shape
		local pad = Shape.box(V(1.5, 0.35, 1.9), { round = 0.16, steps = 2, cells = 3, colour = 0xE8403F })
		pad:Warp(function(x, y, z)
			return x, y - x * x * 0.42 + z * z * 0.16, z
		end)
		pad:Add(
			Shape.tube({ { 0, 0.1, -1 }, { 0, 0.75, -1.1 } }, 0.16, { sides = 8, colour = 0xFFC93C }),
			0,
			0,
			0
		)
		pad:Add(Shape.ball(V(0.42, 0.42, 0.42), 3):Paint(0xFFC93C), 0, 0.85, -1.1)
		return make.Craft.toon(pad, { unit = 2.4, strokes = 0 })
	end)
	local kitten = W.pet("staticat", 1, 2.5, CFrame.new())
	local horse = W.pet("staticat", 2, 7, up(-3.6, 7, 128))
	local house = W.pet("staticat", 3, 17, up(7.5, -14, 172))
	local hill = W.pet("staticat", 4, 42, up(35, -64, 165))
	kitten:Mood("excited")
	horse:LookAt(V(0, 6, 46))
	house:LookAt(V(0, 6, 46))
	hill:LookAt(V(0, 6, 46))
	local saddle = W.put("toon/wp_saddle", 0, 0, 0, 0, 1.1)
	local hero = W.hero(up(-13.2, 19, 168), "carry")
	W.run(1.5)
	local hands = (hero:At("leftwrist").Position + hero:At("rightwrist").Position) / 2
	print("hands", hands - hero:Feet().Position)
	kitten:Place(CFrame.new(hands + V(0, 1.75, 0)) * CFrame.Angles(0, rad(176), 0))
	local back = horse:Anchor("back").WorldCFrame
	print("back", back)
	saddle:PivotTo(CFrame.new(back.Position) * horse.place.Rotation * CFrame.new(0, 0.05, 0.1))
	W.halo(horse.place.Position + V(0, 6, 0), 3.6, 4.4, 1, 20, 40, 0.7)
	W.halo(house.place.Position + V(0, 9, 2), 9.5, 13, 3, 25, 155, 1.3)
	W.halo(hill.place.Position + V(-1, 22, 6), 27, 32, 8, -8, 188, 2.7)
	local put = W.put
	put("toon/cottage", up(-22, -34, 24), nil, nil, nil, 0.8)
	for i, t in
		{
			{ -46, -50, 1.5 },
			{ -36, -72, 1.9 },
			{ 58, -40, 1.1 },
			{ 12, -48, 1 },
			{ 66, -62, 1.5 },
			{ -70, -84, 2 },
			{ 4, -96, 1.8 },
			{ -8, -120, 2.1 },
			{ 78, -110, 2 },
		}
	do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i = 1, 60 do
		local x, z = (i * 37.7) % 90 - 45, 30 - (i * 13.3) % 50
		put("toon/wp_tuft", up(x, z, i * 77), nil, nil, nil, 0.5 + i % 4 * 0.12)
	end
	for i, f in { { -16.5, 24 }, { 3, 18 }, { 13, 12 }, { -9, 22 }, { 22, 6 }, { -27, 4 } } do
		put(
			if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies",
			up(f[1], f[2], i * 50),
			nil,
			nil,
			nil,
			0.8
		)
	end
	W.hills()
	for i, h in
		{
			{ -150, -190, 1.1 },
			{ -62, -250, 1.15 },
			{ 20, -330, 1.6 },
			{ 118, -230, 1 },
			{ 210, -260, 1.5 },
			{ -260, -300, 1.9 },
		}
	do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	put("toon/mill", -62, 32 + 34, -250, 12, 0.4)
	put("toon/mill_sails", -62, 32 + 34, -250, 12, 0.4)
	for i, t in
		{ { -165, 28, -186 }, { -140, 29, -190 }, { 112, 26, -230 }, { 135, 24, -226 }, { 10, 46, -330 } }
	do
		put("toon/lolly", t[1], t[2], t[3], i * 60, 1.2)
	end
	W.ready()
	W.run(1.5)
	W.cam(V(0, 6, 46), V(3.5, 16.5, -20), 45)
	W.run(0.5)
	s:Shot("four")
end
