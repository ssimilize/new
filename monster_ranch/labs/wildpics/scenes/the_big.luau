return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("shrine", 0)
	W.tufts()
	W.hills()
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

	local giant = W.pet("bubblin", 4, 35, up(-18, -30, 205), { mood = "excited" })
	local cat = W.pet("staticat", 2, 11.5, up(16.8, 0, 150))
	local hero = W.hero(up(5, 15, 152), "power")
	hero.Still = true
	W.run(1.6)
	giant:LookAt(V(4, 3, 30))
	cat:LookAt(V(-6, 9, 26))
	W.run(0.6)

	-- the ribbon: out of the belly of the big one, over the hero, into the small one
	local from, to = giant.place.Position + V(7.5, 13, 15), cat.place.Position + V(-1.2, 3.9, 3)
	local a, b = from + V(16, -4, 16), to + V(-15, 24, 4)
	local function curve(t)
		local u = 1 - t
		return from * u ^ 3 + a * 3 * u * u * t + b * 3 * u * t * t + to * t ^ 3
	end
	W.recipe("toon/wp_ribbon", function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for k = 1, 3 do
			local points = {}
			for i = 0, 26 do
				local t = i / 26
				local w = sin(t * pi) * 1.3 + 0.1
				local p = curve(t) + V(cos(t * 11 + k * 2.1) * w, sin(t * 11 + k * 2.1) * w, 0)
				points[i + 1] = { p.X, p.Y, p.Z }
			end
			all:Add(Shape.tube(points, function(t)
				return 0.05 + 0.26 * sin(t * pi) ^ 0.7
			end, { sides = 6, smooth = 2, colour = ({ 0xFFB52E, 0xFFD968, 0xFF8A2A })[k] }))
		end
		return { make.Craft.piece(all, "Neon", { light = true, transparency = 0.12 }) }
	end)
	put("toon/wp_ribbon", 0, 0, 0)
	for i = 1, 11 do
		local t = i / 12
		W.light(
			curve(t) + V(sin(i * 2.4) * 1.1, cos(i * 1.7) * 1.1, 0),
			0.8 + 0.7 * sin(t * pi),
			{ lamp = if i % 5 == 0 then 2 else nil }
		)
	end
	W.ring(hero:Feet().Position + V(0, 3.1, 0), 4.1, 7, 0.62, { turn = 0.55, wave = 0.42 })

	put("toon/cottage", up(-52, -34, 40), nil, nil, nil, 0.8)
	for i, t in
		{
			{ 44, -46, 1.2 },
			{ 24, -58, 1.1 },
			{ 38, -34, 1.1 },
			{ 58, -70, 1.6 },
			{ 10, -80, 1.2 },
			{ -76, -70, 1.8 },
		}
	do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i, h in
		{ { -150, -190, 1.1 }, { -62, -250, 1.15 }, { 20, -330, 1.6 }, { 118, -230, 1 }, { 210, -260, 1.5 } }
	do
		put("toon/wp_hill" .. (i % 3 + 1), h[1], -8, h[2], i * 40, h[3])
	end
	for i = 1, 50 do
		put(
			"toon/wp_tuft",
			up((i * 37.7) % 80 - 40, 32 - (i * 13.3) % 46, i * 77),
			nil,
			nil,
			nil,
			0.45 + i % 4 * 0.12
		)
	end
	W.sprite(to + V(0, 0, 1.5), 7, "glow", 0xFFA020, 0.5, 0.8)
	W.sprite(from, 12, "glow", 0xFF9A20, 0.3, 1)
	W.ready()
	W.ghost("staticat", 2, 14, cat.place * CFrame.new(0, 0, 1.5), 0.965, 0xFF9A20, V(-6, 9, 26))
	W.ghost(
		"bubblin",
		4,
		42,
		giant.place * CFrame.new(0, 0, 3),
		0.82,
		0x8FE6FF,
		V(4, 3, 30),
		Enum.Material.SmoothPlastic
	)
	W.cam(V(2, 2.6, 36), V(-0.5, 15, -10), 53)
	W.run(0.4)
	s:Shot("big")
end
