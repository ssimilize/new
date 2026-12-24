return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	W.tufts()
	W.hills()
	local put = W.put
	local GRASS, FRESH, DEEP = 0x63C945, 0x8FE055, 0x45AE40

	-- A cat as large as a hill, lying in the meadow like a loaf: head on the paws, back up behind it, tail around it.
	W.recipe("toon/wp_giant", function(make)
		local Shape, Craft = make.Shape, make.Craft
		local body = Shape.puff({
			{ 0, 20, 0, 50 }, { -46, 34, -34, 62 }, { -104, 26, -44, 58 }, { -150, 8, -30, 44 },
		}, { detail = 6, blend = 0.45, colour = GRASS })
		for _, side in { -1, 1 } do
			local ear = Shape.lathe({ { 0, 30 }, { 7, 20 }, { 15, 6 }, { 17, -4 }, { 0, -8 } }, { sides = 10, smooth = 2, colour = GRASS })
			ear:Scale(1, 1.1, 0.7):Turn(4, 0, side * -20)
			body:Add(ear, 27 * side + 2, 60, 4)
		end
		body:Lumps(2.4, 40, 3)
		body:Split(function(x, y, z) return min(W.soft(x + z * 0.4, y + z, 58, 2) - 0.2, 60) end, FRESH)
		body:Split(function(x, y, z) return min(W.soft(x - z, y * 1.4, 46, 6) - 0.36, 60) end, DEEP)
		return Craft.toon(body, {
			unit = 80, line = 0.7, strokes = 0, shine = false, shade = 0.24,
			face = { x = 0, y = 26, size = 17, mouth = "smile", cute = true, lid = 0.12, one = { lid = 1 }, nose = { colour = 0xFF8FA8 }, cheeks = 0xFF9FB0, iris = 0xF2A21E, cell = 2 },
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
		local tail = Shape.tube({ { -60, 10, 0 }, { -30, 9, 26 }, { 10, 8, 36 }, { 44, 8, 26 }, { 58, 12, 6 } }, function(t) return 12 - t * 4 end, { sides = 12, smooth = 4, colour = GRASS })
		tail:Split(function(x) return sin(x * 0.16) - 0.35 end, DEEP)
		return make.Craft.toon(tail, { unit = 40, line = 0.6, strokes = 0, shine = false })
	end)

	local function height(x, z) return W.soft(x, z, 90, 1) * 0.5 end
	W.meadow("toon/wp_ground", 1200, 52, height, { z = -380, wave = 80 })
	W.meadow("toon/wp_front", 150, 60, function(x, z) return height(x, z) + 0.05 end, { z = 60, wave = 46 })
	local function up(x, z, turn) return W.on(height, x, z, turn) end
	local at = CFrame.new(26, 0, -70) * CFrame.Angles(0, rad(-10), 0)
	put("toon/wp_giant", at)
	put("toon/wp_paw", at * CFrame.new(-26, 8, 50) * CFrame.Angles(0, rad(-8), 0))
	put("toon/wp_paw", at * CFrame.new(24, 8, 52) * CFrame.Angles(0, rad(10), 0))
	put("toon/wp_tail", at * CFrame.new(-150, 0, 14) * CFrame.Angles(0, rad(-20), 0))
	W.ready()
	W.cam(V(-14, 5, 78), V(-12, 40, -60), 56)
	W.run(0.4)
	s:Shot("a")
end
