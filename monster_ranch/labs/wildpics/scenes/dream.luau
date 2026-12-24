return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("moon", 0)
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

	local big = W.pet("bubblin", 3, 12, up(-1.5, -2.5, 186))
	local fox = W.pet("cindlet", 2, 6, up(5.4, 5, 160))
	local cat = W.pet("staticat", 1, 4.4, up(-4.4, 6.6, 200))
	for _, pet in { big, fox, cat } do
		pet:Do("sleep")
	end

	-- the bubble: a frame of cloud, a sky of its own, a land of its own
	local at = V(-3, 28.5, -10)
	W.recipe("toon/wp_bubble", function(make)
		local Shape = make.Shape
		local ring = Shape.new()
		for i = 1, 24 do
			local a = i / 24 * 2 * pi
			ring:Add(
				Shape.ball(V(1, 0.94, 0.9) * (5.6 + (i * 0.37 % 1) * 2.6), 3):Paint(0xFFFFFF),
				cos(a) * 18,
				sin(a) * 13,
				(i % 2) * 0.5
			)
		end
		return make.Craft.toon(ring, { unit = 14, line = 0.22, strokes = 0, shine = false, ink = 0x6A5BB8 })
	end)
	W.recipe("toon/wp_sky", function(make)
		local Shape = make.Shape
		local d = Shape.ball(V(35, 25.4, 5), 10):Move(0, 0, -5)
		d:Paint(function(x, y)
			return Shape.Colour.mix(0xE8609C, 0x4C8FD8, max(0, min(1, (y + 9) / 18)))
		end)
		return { make.Craft.piece(d, "Neon", { light = true }) }
	end)
	put("toon/wp_bubble", CFrame.new(at))
	put("toon/wp_sky", CFrame.new(at))
	W.recipe("toon/wp_isle", function(make)
		local Shape = make.Shape
		local b = Shape.ball(V(31, 9, 9), 7):Paint(0xFFB3D4)
		b:Split(function(x, y)
			return y - 2.4 - sin(x * 1.1) * 0.7
		end, 0xFFF3F8)
		return make.Craft.toon(b, { unit = 14, line = 0.16, strokes = 0, shine = false, ink = 0x8A3D78 })
	end)
	put("toon/wp_isle", CFrame.new(at + V(0, -9.6, 0)))
	put("sugar/hill", CFrame.new(at + V(-9.5, -6.4, 0)), nil, nil, nil, 0.12)
	put("sugar/castle", CFrame.new(at + V(1, -5.2, 0)) * CFrame.Angles(0, 0.2, 0), nil, nil, nil, 0.135)
	put("sugar/cupcake", CFrame.new(at + V(-4.8, -3.6, 4)), nil, nil, nil, 0.24)
	put("sugar/cake", CFrame.new(at + V(10, -6.2, 0.5)), nil, nil, nil, 0.11)
	put("toon/rainbow", CFrame.new(at + V(0, -3.4, -3)), nil, nil, nil, 0.75)
	W.sprite(at, 60, "glow", 0xFF9FE0, 0.75, 1)
	for i, b in { { 9.4, 9.6, -2, 0.55 }, { 9.8, 12, -3, 0.9 }, { 8.4, 14.8, -4, 1.35 } } do
		W.part(
			V(1, 1, 1) * b[4] * 2,
			CFrame.new(b[1], b[2], b[3]),
			W.hex(0xFFFFFF),
			Enum.Material.SmoothPlastic,
			{ Shape = Enum.PartType.Ball, CastShadow = false }
		)
	end
	for _, l in { { at + V(0, -14, 14), 0xFFB0E8, 46, 2.2 }, { at + V(0, 2, 16), 0xFFFFFF, 40, 2 } } do
		local p = W.part(
			V(0.1, 0.1, 0.1),
			CFrame.new(l[1]),
			W.hex(0xFFFFFF),
			nil,
			{ Transparency = 1, CastShadow = false }
		)
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness = W.hex(l[2]), l[3], l[4]
		lamp.Parent = p
	end
	for i, t in { { -34, -40, 1.2 }, { 34, -44, 1.3 }, { -50, -60, 1.6 }, { 52, -70, 1.7 } } do
		put("toon/lolly", up(t[1], t[2], i * 70), nil, nil, nil, t[3])
	end
	for i, h in { { -150, -190, 1.1 }, { -62, -250, 1.15 }, { 60, -330, 1.6 }, { 148, -230, 1 } } do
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
	for i, z in { { -7.4, 6.2, 7, 1.3 }, { -8.6, 8.2, 6.4, 1.8 }, { -10.2, 10.8, 6, 2.4 } } do
		W.sprite(V(z[1], z[2], z[3]), z[4], "z", 0xE8F0FF, 0, 0.3, -12 + i * 8)
	end
	W.ready()
	W.run(3)
	W.cam(V(0, 6.4, 35), V(0.5, 17, -6), 59)
	W.run(0.4)
	s:Shot("a")
end
