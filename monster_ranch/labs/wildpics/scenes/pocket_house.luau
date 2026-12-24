return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("fluff", 0)
	W.tufts()
	W.hills()
	W.looks()
	local put = W.put
	local function height(x, z) return W.soft(x, z, 90, 1) * 0.4 end
	W.meadow("toon/wp_ground", 900, 46, height, { z = -300, wave = 70 })
	W.meadow("toon/wp_front", 130, 60, function(x, z) return height(x, z) + 0.04 end, { z = 0, wave = 46 })
	local function up(x, z, turn) return W.on(height, x, z, turn) end

	local hero = W.hero(up(-8.6, 17, 196), "open", { look = W.fall })
	hero.Still = true
	W.run(1.2)
	local hands = (hero:At("leftwrist").Position + hero:At("rightwrist").Position) / 2
	local ahead = (hero:Feet() * CFrame.new(0, 0, -1)).Position - hero:Feet().Position
	print("hands", hands - hero:Feet().Position)
	local tiny = CFrame.lookAt(hands + ahead * 0.9 + V(0, 0.1, 0), V(3, hands.Y + 6, 60)) * CFrame.Angles(0, pi, 0)
	put("toon/cottage", tiny, nil, nil, nil, 0.092)
	local house = up(3.5, -12, -4)
	put("toon/cottage", house, nil, nil, nil, 0.8)
	put("toon/cottage", up(47, -74, -20), nil, nil, nil, 2.9)
	W.pet("staticat", 1, 4.4, house * CFrame.new(0.3, 1.1, 10.4) * CFrame.Angles(0, pi, 0)):LookAt(V(0, 5, 40))
	W.halo(house.Position + V(0, 8, 4), 12, 13.5, 3, 30, 150, 1.3)
	W.halo(V(47, 30, -60), 40, 47, 8, 0, 180, 3.4)
	for i, t in { { -40, -50, 1.3 }, { -30, -74, 1.6 }, { -14, -60, 1 }, { 84, -90, 1.6 }, { 25, -60, 1 }, { -62, -70, 1.8 } } do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i, h in { { -150, -190, 1.1 }, { -62, -250, 1.15 }, { 20, -330, 1.6 }, { 148, -230, 1 }, { 240, -260, 1.5 } } do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	for i = 1, 50 do
		put("toon/wp_tuft", up((i * 37.7) % 80 - 40, 26 - (i * 13.3) % 46, i * 77), nil, nil, nil, 0.45 + i % 4 * 0.12)
	end
	for i, f in { { -14, 14 }, { 4, 20 }, { 12, 12 }, { -20, 6 }, { 22, 4 } } do
		put(if i % 2 == 0 then "toon/daisies_pink" else "toon/daisies_blue", up(f[1], f[2], i * 50), nil, nil, nil, 0.7)
	end
	W.ready()
	W.cam(V(-3, 4.4, 33), V(8, 14.6, -10), 54)
	W.run(0.4)
	s:Shot("a")
end
