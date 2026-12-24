return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("toon", 0)
	local put = W.put
	local SIZE = 100 -- one land
	local lands = {
		-- column, row (north is away from us), colour, second, third
		toon = { 0, 0, 0x6ED24A, 0x95E560, 0x4DB843 },
		fluff = { 0, -1, 0xCFE9F7, 0xFFFFFF, 0xB6D8F2 },
		moon = { 1, -1, 0x8F86C9, 0xB3ABE4, 0x6E64AE },
		painted = { 1, 0, 0xF2B33D, 0xFFD968, 0xE8783A },
		film = { 1, 1, 0x4A4A55, 0xE9E6DC, 0x2F2F38 },
		jelly = { 0, 1, 0xFF8FC4, 0xFFB8DB, 0x54D2E8 },
		clay = { -1, 1, 0xD9824A, 0xF0A768, 0xB8623A },
		plush = { -1, 0, 0xF7C9D4, 0xFFF1D6, 0xA9C7F2 },
		foil = { -1, -1, 0x7A3FD0, 0xF2C53D, 0xE23F9B },
	}
	local function centre(id)
		return lands[id][1] * SIZE, lands[id][2] * SIZE
	end
	-- each land a stuffed square of a quilt
	local function swell(x, z)
		local e = max(abs(x), abs(z)) / (SIZE / 2)
		local q = sqrt(x * x + z * z) / (SIZE / 2)
		return 7 * (1 - min(1, e) ^ 7) * (1 - 0.12 * q) + W.soft(x, z, 60, 2) * 0.9
	end
	for id, l in lands do
		W.recipe("toon/wp_land_" .. id, function(make)
			local Shape = make.Shape
			local g = Shape.sheet(SIZE, SIZE, {
				cells = { 44, 44 },
				at = function(u, v)
					local x, z = (u - 0.5) * SIZE, (v - 0.5) * SIZE
					return x, swell(x, z), z
				end,
				colour = l[3],
				soft = 180,
			})
			local cut
			if id == "film" then
				cut = function(x, _, z)
					return 0.4 - ((x + 60) % 25) / 25
				end
			elseif id == "plush" then
				cut = function(x, _, z)
					return if ((x + 60) // 20 + (z + 60) // 20) % 2 == 0 then 1 else -1
				end
			elseif id == "foil" then
				cut = function(x, _, z)
					return sin(math.atan2(z, x) * 8)
				end
			elseif id == "painted" then
				cut = function(x, _, z)
					return sin(x * 0.16 + sin(z * 0.1) * 2.2) - 0.25
				end
			else
				cut = function(x, _, z)
					return W.soft(x + l[1] * 40, z, 44, 3) - 0.14
				end
			end
			g:Split(cut, l[4])
			if id ~= "plush" and id ~= "film" and id ~= "foil" then
				g:Split(function(x, _, z)
					return W.soft(x, z + l[2] * 30, 38, 8) - 0.26
				end, l[5])
			end
			return { make.Craft.piece(g, "SmoothPlastic", { tile = false }) }
		end)
		local x, z = centre(id)
		put("toon/wp_land_" .. id, x, 0, z)
	end
	-- the seams: a cord between the lands and thick stitches across it
	W.recipe("toon/wp_stitch", function(make)
		local Shape = make.Shape
		return make.Craft.toon(
			Shape.tube(
				{ { -6, -0.6, 0 }, { -4.6, 2.2, 0 }, { 0, 3.1, 0 }, { 4.6, 2.2, 0 }, { 6, -0.6, 0 } },
				1.15,
				{ sides = 8, smooth = 3, colour = 0xFFF4D6 }
			),
			{ unit = 9, line = 0.22, strokes = 0, shine = false, ink = 0x7A5A48 }
		)
	end)
	W.recipe("toon/wp_cord", function(make)
		return {
			make.Craft.piece(
				make.Shape.box(V(300, 2.4, 5)):Paint(0xE8A85A),
				"SmoothPlastic",
				{ tile = false }
			),
		}
	end)
	for k = -1, 1, 2 do
		put("toon/wp_cord", 0, 0, k * 50, 0)
		put("toon/wp_cord", k * 50, 0, 0, 90)
		for i = -12, 12 do
			if abs(abs(i * 12) - 50) > 5 then
				put(
					"toon/wp_stitch",
					CFrame.new(i * 12, 0.6, k * 50) * CFrame.Angles(0, rad(90 + (i % 3 - 1) * 7), 0)
				)
				put(
					"toon/wp_stitch",
					CFrame.new(k * 50, 0.6, i * 12) * CFrame.Angles(0, rad((i % 3 - 1) * 7), 0)
				)
			end
		end
	end
	-- a padded hem on all four sides
	W.recipe("toon/wp_hem", function(make)
		local hem = make.Shape.tube(
			{ { -152, 0, 0 }, { 152, 0, 0 } },
			4.6,
			{ sides = 10, smooth = 24, colour = 0xE0534F }
		)
		hem:Split(function(x)
			return sin(x * 0.3) - 0.1
		end, 0xFFF4D6)
		return make.Craft.toon(hem, { unit = 30, line = 0.3, strokes = 0, shine = false })
	end)
	for k = -1, 1, 2 do
		put("toon/wp_hem", 0, 0, k * 152, 0)
		put("toon/wp_hem", k * 152, 0, 0, 90)
	end

	-- the sleeping hills: one body, nine coats
	local function sleeper(name, colour, second, ears, cheeks)
		W.recipe("toon/wp_sleep_" .. name, function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 0, 0, 0, 12 }, { -13, 3, -5, 14 }, { -26, 0, -3, 10 } },
				{ detail = 7, blend = 0.4, colour = colour }
			)
			for _, side in { -1, 1 } do
				local ear
				if ears == "cat" then
					ear = Shape.lathe(
						{ { 0, 9 }, { 2.6, 5 }, { 4.6, 0 }, { 0, -1 } },
						{ sides = 8, smooth = 2, colour = colour }
					):Turn(0, 0, side * -18)
				elseif ears == "bunny" then
					ear = Shape.ball(V(4.4, 15, 3), 5):Paint(colour):Turn(0, 0, side * -24)
				else
					ear = Shape.ball(V(7, 7, 4), 5):Paint(second)
				end
				body:Add(ear, side * 7, 10.5, 1)
			end
			body:Split(function(x, y, z)
				return if z > 6 then -1 else W.soft(x * 1.2, z + y, 15, 3) - 0.2
			end, second)
			return make.Craft.toon(body, {
				unit = 20,
				line = 0.3,
				strokes = 0,
				shine = false,
				shade = 0.2,
				face = {
					x = 0,
					y = 2.5,
					size = 4.6,
					mouth = "smile",
					lid = 1,
					cute = true,
					cheeks = cheeks or 0xFF9FB0,
					cell = 0.8,
					sides = 12,
					apart = 0.95,
					nose = { colour = 0xF27A93 },
				},
			})
		end)
	end
	sleeper("toon", 0x4FB53F, 0x86DD55, "cat")
	sleeper("fluff", 0xF7FBFF, 0xD2E6F7, "bear")
	sleeper("moon", 0x9D92DA, 0x7568BE, "bunny")
	sleeper("painted", 0xE8703A, 0xF7C245, "cat")
	sleeper("film", 0xEDEAE0, 0x33333C, "bear", 0xB5B0A6)
	sleeper("jelly", 0x59D6E6, 0x9DF0EE, "bunny")
	sleeper("clay", 0xC46A3C, 0xE9A05E, "bear")
	sleeper("plush", 0xF29DB8, 0xFFD9E2, "bunny")
	sleeper("foil", 0xF0BE35, 0xFF7ABF, "cat")

	-- landmarks: x, z in the land, scale, turn
	local things = {
		toon = {
			{ "toon/wp_sleep_toon", 14, 8, 1.1, -8 },
			{ "toon/cottage", -26, 20, 0.55, 20 },
			{ "toon/cottage", -14, 30, 0.42, -10 },
			{ "toon/mill", -30, -22, 0.3, 12, 28.5 },
			{ "toon/mill_sails", -30, -22, 0.3, 12, 28.5 },
			{ "toon/lolly", 34, 22, 0.6 },
			{ "toon/lolly", 38, 6, 0.7 },
			{ "toon/lolly", -36, 2, 0.6 },
			{ "toon/lolly", -6, -32, 0.7 },
			{ "toon/lolly", 6, -36, 0.55 },
			{ "toon/lolly", 26, -28, 0.7 },
		},
		fluff = {
			{ "fluff/knoll", -28, -16, 1, 0, 14 },
			{ "fluff/tree", -30, 20, 0.8 },
			{ "fluff/tree", 32, 22, 0.7, 60 },
			{ "fluff/tree", -8, -30, 0.9, 120 },
			{ "fluff/decor_igloo", 30, -8, 1.7, -14 },
			{ "toon/wp_sleep_fluff", 10, 12, 1, 0 },
			{ "fluff/tree", 34, -32, 0.9, 80 },
		},
		moon = {
			{ "moon/station", 2, -26, 0.5, 0, 12 },
			{ "moon/crystals", -30, 14, 1.4 },
			{ "moon/crystals", 34, 24, 1.1, 60 },
			{ "moon/rock", -20, 32, 1.4 },
			{ "moon/rock", 30, -6, 1.6, 90 },
			{ "moon/decor_rocket", -30, -14, 2.4 },
			{ "toon/wp_sleep_moon", 14, 18, 1, -10 },
			{ "moon/decor_ufo", 24, -30, 1.8, 0, 16 },
		},
		painted = {
			{ "painted/tree", -26, -20, 0.75 },
			{ "painted/tree", 30, -26, 0.8, 70 },
			{ "painted/tree", 6, -34, 0.65, 140 },
			{ "painted/decor_sunflower", -30, 24, 2.6 },
			{ "painted/decor_sunflower", -18, 32, 2, 20 },
			{ "painted/decor_easel", 32, 20, 2.2, -20 },
			{ "toon/wp_sleep_painted", 14, 6, 1, -10 },
			{ "painted/decor_can", -34, 4, 1.6 },
		},
		film = {
			{ "film/house_cinema", 20, -22, 0.25, -10, 1 },
			{ "film/house_clock", -20, -22, 0.24, 10 },
			{ "film/hut", 36, 14, 1.2, -20 },
			{ "film/projector", -34, 14, 0.5, 30, 14 },
			{ "toon/wp_sleep_film", 10, 22, 0.95, -6 },
		},
		jelly = {
			{ "jelly/pudding", -24, -16, 0.28, 10, 8 },
			{ "jelly/lolly", 30, -20, 1.1 },
			{ "jelly/lolly", 20, -30, 0.8, 20 },
			{ "jelly/cane", -34, 18, 1 },
			{ "jelly/cane", 34, 10, 0.9, 40 },
			{ "jelly/bear", -18, 26, 0.32, 10, 9 },
			{ "jelly/medusa", 0, -30, 1.2, 0, 14 },
			{ "toon/wp_sleep_jelly", 18, 16, 1, -6 },
			{ "jelly/decor_gumball", -2, 34, 1.8 },
		},
		clay = {
			{ "clay/mesa", -20, -18, 0.4, 14, 16 },
			{ "clay/hoodoo", 8, -28, 0.8 },
			{ "clay/hoodoo", 32, -22, 0.65, 60 },
			{ "clay/cactus", -32, 20, 0.9, 10 },
			{ "clay/cactus", 34, 16, 0.75, -20 },
			{ "clay/pots", -8, 32, 1 },
			{ "toon/wp_sleep_clay", 18, 12, 1, -4 },
		},
		plush = {
			{ "plush/tree", -30, -24, 0.9 },
			{ "plush/tree", 24, -30, 0.8, 40 },
			{ "plush/spool", -26, 18, 0.55, 20 },
			{ "plush/decor_fort", 32, 16, 1.6, -10 },
			{ "plush/tree", -6, -34, 0.8, 100 },
			{ "plush/decor_yarn", -4, 32, 2 },
			{ "toon/wp_sleep_plush", 14, 4, 1, -4 },
			{ "plush/decor_clock", -36, 0, 1.6, 20 },
		},
		foil = {
			{ "foil/decor_ferris", 22, -22, 3.4, 0 },
			{ "foil/decor_ferris_wheel", 22, -22, 3.4, 0, 0 },
			{ "foil/isle_tent", -22, -14, 0.6, 0, 7 },
			{ "foil/lion", 32, 18, 1, -20 },
			{ "foil/balloon", -34, 22, 2.2, 0, 14 },
			{ "foil/balloon", -28, 28, 1.8, 0, 11 },
			{ "toon/wp_sleep_foil", 10, 18, 0.95, 0 },
		},
	}
	local all = W.Kit:_all()
	for id, list in things do
		local cx, cz = centre(id)
		for i, t in list do
			local ground = swell(t[2], t[3])
			if string.find(t[1], "wp_sleep") then
				-- the head leans back, so that the sleeping face looks up at us
				put(
					t[1],
					CFrame.new(cx + t[2], ground + 4, cz + t[3])
						* CFrame.Angles(0, rad(t[5]), 0)
						* CFrame.Angles(rad(-36), 0, 0),
					nil,
					nil,
					nil,
					t[4]
				)
			elseif all[t[1]] then
				put(t[1], cx + t[2], ground - 0.4 + (t[6] or 0), cz + t[3], t[5] or i * 40, t[4])
			else
				print("no", t[1])
			end
		end
	end
	W.ready()
	W.cam(V(18, 198, 276), V(3, -6, 27), 44)
	W.run(0.5)
	s:Shot("a")
end
