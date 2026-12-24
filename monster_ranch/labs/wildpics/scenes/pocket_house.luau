return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("castle", 0)
	W.tufts()
	W.hills()
	W.looks()
	local put = W.put
	local function height(x, z)
		return W.soft(x, z, 90, 1) * 0.4
	end
	W.meadow("toon/wp_ground", 900, 46, height, { z = -300, wave = 70 })
	W.meadow("toon/wp_front", 130, 60, function(x, z)
		return height(x, z) + 0.04
	end, { z = 0, wave = 46 })
	local function up(x, z, turn)
		return W.on(height, x, z, turn)
	end

	local hero = W.hero(up(-6, 15, 200), "wave", { look = W.fall })
	hero.Still = true
	W.run(1.2)
	local house = up(4, -14, -4)
	put("toon/cottage", house, nil, nil, nil, 0.8)
	put("toon/cottage", up(70, -86, -24), nil, nil, nil, 3.5)
	W.pet("staticat", 1, 4.4, house * CFrame.new(0.3, 1.1, 10.4) * CFrame.Angles(0, pi, 0))
		:LookAt(V(0, 5, 40))
	W.halo(house.Position + V(0, 8, 4), 10.5, 14, 3, 38, 142, 1.2)
	W.halo(V(70, 36, -70), 44, 56, 8, 10, 158, 3.8)
	for i, t in
		{
			{ -40, -50, 1.3 },
			{ -30, -74, 1.6 },
			{ -14, -60, 1 },
			{ 84, -90, 1.6 },
			{ 25, -60, 1 },
			{ -62, -70, 1.8 },
		}
	do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i, h in
		{ { -150, -190, 1.1 }, { -62, -250, 1.15 }, { 20, -330, 1.6 }, { 148, -230, 1 }, { 240, -260, 1.5 } }
	do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	for i = 1, 50 do
		put(
			"toon/wp_tuft",
			up((i * 37.7) % 80 - 40, 26 - (i * 13.3) % 46, i * 77),
			nil,
			nil,
			nil,
			0.45 + i % 4 * 0.12
		)
	end
	for i, f in { { -14, 14 }, { 4, 20 }, { 12, 12 }, { -20, 6 }, { 22, 4 } } do
		put(
			if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies_blue",
			up(f[1], f[2], i * 50),
			nil,
			nil,
			nil,
			0.7
		)
	end
	W.ready()
	W.cam(V(-2, 4.2, 33), V(8.4, 14.4, -10), 54)
	-- the smallest house is put into the hand in the moment of the picture, so that it never floats
	local tiny = put("toon/cottage", up(-6, 60), nil, nil, nil, 0.08)
	W.ready()
	local function take(name, pose, where, size)
		hero:Pose(pose)
		W.run(1.6)
		W.Kit:Drop(tiny)
		local l, r, head = hero:At("leftwrist"), hero:At("rightwrist"), hero:At("head")
		local feet = hero:Feet().Position
		print(name, "left", l.Position - feet, "right", r.Position - feet, "head", head.Position - feet)
		tiny = put(
			"toon/cottage",
			CFrame.new(where(l.Position, r.Position, head.Position)) * CFrame.Angles(0, rad(8), 0),
			nil,
			nil,
			nil,
			size
		)
		s:Shot(name)
	end
	take("side", "wave", function(l, r)
		return r + V(-0.42, 0.2, 0.25)
	end, 0.055)
end
