return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands = t.Content("Lands")
	-- With all nine lands open; in the game only some are (Lands.FIRST), and the others lie folded.
	local function nine(fn)
		return function()
			local Ground = t.Shared("Land", "Ground")
			Lands.choose()
			Ground.Forget()
			local ok, why = pcall(fn)
			Lands.choose(Lands.FIRST)
			Ground.Forget()
			if not ok then
				error(why, 0)
			end
		end
	end
	local KINDS = {
		"bath",
		"hill",
		"print",
		"champion",
		"hole",
		"gate",
		"seesaw",
		"bed",
		"place",
		"task",
		"door",
		"home",
		"square",
		"clear",
		"gap",
	}

	describe("Ground", function()
		local Ground = t.Shared("Land", "Ground")

		it(
			"reads the words of a land: a table is flat, a ring rises between flat ground, water lies below 0",
			function()
				local Words = t.Shared("Land", "Words")
				local field = Words.ground("base 10\ntable 0 0 50 30 20; mound 300 0 80 40")
				expect(field.Height(0, 0)).toBe(30)
				expect(field.Height(49, 0)).toBe(30)
				expect(math.abs(field.Height(200, 200) - 10) < 1).toBe(true) -- a meadow is never quite level
				expect(math.abs(field.Height(300, 0) - 50) < 1.5).toBe(true)
				expect(function()
					Words.ground("base 10\nvolcano 0 0 50")
				end).toThrow("volcano")
			end
		)

		it("is the same whoever asks, and goes straight between the corners of the terrain", function()
			for _, at in { { 0, 0 }, { 123.4, -345.6 }, { -649.9, 12 }, { 1200, 1200 }, { -1900, 700 } } do
				local h = Ground.Height(at[1], at[2])
				expect(Ground.Height(at[1], at[2])).toBe(h)
				expect(h == h and math.abs(h) < 400).toBe(true)
			end
			local a, b = Ground.Floor(102, 302), Ground.Floor(106, 302)
			expect(math.abs(Ground.Floor(104, 302) - (a + b) / 2) < 0.001).toBe(true)
			expect(math.abs(a - Ground.Fine(102, 302)) < 0.02).toBe(true)
		end)

		it(
			"has no step between two lands: everywhere on a seam both sides meet",
			nine(function()
				for _, seam in Lands.SEAMS do
					for along = -600, 600, 40 do
						local x = seam.x + (if seam.along == "x" then along else 0)
						local z = seam.z + (if seam.along == "z" then along else 0)
						local dx, dz = if seam.along == "z" then 2 else 0, if seam.along == "x" then 2 else 0
						expect(math.abs(Ground.Fine(x - dx, z - dz) - Ground.Fine(x + dx, z + dz)) < 5).toBe(
							true
						)
					end
				end
			end)
		)

		it("carries what lies on it: a top counts for feet, not for the terrain", function()
			Ground.RegisterTop("test", function(x, z)
				return if math.abs(x - 5000) < 10 and z == 0 then 77 else nil
			end)
			expect(Ground.Height(5000, 0)).toBe(77)
			expect(Ground.Floor(5000, 0) < 0).toBe(true)
			expect(Ground.Top(5020, 0)).toBeNil()
			-- one that hangs in the air: only for whoever is on it
			Ground.RegisterTop("test", function(x)
				if math.abs(x - 5000) < 10 then
					return 77, 40
				end
				return nil
			end)
			expect(Ground.Height(5000, 0) < 0).toBe(true)
			expect(Ground.Height(5000, 0, 3) < 0).toBe(true)
			expect(Ground.Height(5000, 0, 76)).toBe(77)
			Ground.RegisterTop("test", function()
				return nil
			end)
		end)

		it(
			"gives every place a look that the palette knows",
			nine(function()
				local Palette = t.Shared("Land", "Palette")
				local rng = t.Package("Rng").new(7)
				for _ = 1, 400 do
					local x, z = rng:Float(-1950, 1950), rng:Float(-1950, 1950)
					local h, road = Ground.Fine(x, z)
					expect(Palette.Slots[Ground.Look(x, z, h, Ground.Slope(x, z), road)] ~= nil).toBe(true)
				end
				local count = 0
				for slot in Palette.Slots do
					count += 1
					expect(slot >= 23 and slot <= 63).toBe(true)
				end
				expect(count <= 41).toBe(true)
			end)
		)
	end)

	describe("Drawn", function()
		it(
			"lays the roads and fields with a clean edge: seen from above, light, and without a crack between two tiles",
			function()
				local Drawn, Ground = t.Shared("Land", "Drawn"), t.Shared("Land", "Ground")
				local half, all, most = Drawn.SIZE / 2, 0, 0
				local east: { [string]: boolean } = {}
				for cx = 1, 2 do
					local tile = Drawn.tile(cx, -1)
					expect(#tile.places == #tile.normals and #tile.places == #tile.paints).toBe(true)
					all += #tile.faces
					most = math.max(most, #tile.faces)
					local under = 0
					for _, face in tile.faces do
						local a, b, c = tile.places[face[1]], tile.places[face[2]], tile.places[face[3]]
						if (b - a):Cross(c - a).Y < -0.01 then
							under += 1
						end
					end
					expect(under < 8).toBe(true) -- slivers where a line turns sharply
					local missing = 0
					for _, p in tile.places do
						expect(p.X >= -half - 1.5 and p.X <= half + 1.5).toBe(true)
						local x, z = p.X + cx * Drawn.SIZE + 2 + half, p.Z - Drawn.SIZE + 2 + half
						local over = p.Y - Ground.Floor(x, z)
						expect(over > -0.6 and over < 1.6).toBe(true)
						local key = string.format("%.2f %.2f", p.Y, p.Z)
						if cx == 1 and p.X == half then
							east[key] = true
						elseif cx == 2 and p.X == -half then
							missing += if east[key] then 0 else 1
						end
					end
					expect(missing).toBe(0)
				end
				expect(all > 200).toBe(true)
				expect(most < 6000).toBe(true)
			end
		)

		it("covers every place around her once: fine near her, coarser up to the horizon", function()
			local Drawn = t.Shared("Land", "Drawn")
			local function at(x: number, z: number, near: number, middle: number, far: number)
				local list = {}
				Drawn.around(x, z, near, middle, far, function(grain, cx, cz, d, open)
					expect(math.abs(d - Drawn.off(x, z, grain, cx, cz)) < 1e-6).toBe(true)
					if not open then
						table.insert(list, { grain, cx, cz })
					end
				end)
				local function many(px: number, pz: number): (number, number)
					local n, coarsest = 0, 0
					for _, one in list do
						local size = Drawn.SIZE * one[1]
						if (px - 2) // size == one[2] and (pz - 2) // size == one[3] then
							n += 1
							coarsest = math.max(coarsest, one[1])
						end
					end
					return n, coarsest
				end
				return many, list
			end
			local x, z = -317, 205
			local many = at(x, z, 150, 380, 900)
			for turn = 0, 350, 10 do
				for _, far in { 1, 80, 149, 300, 379, 700, 899 } do
					local px, pz = x + math.cos(math.rad(turn)) * far, z + math.sin(math.rad(turn)) * far
					local n, grain = many(px, pz)
					expect(n).toBe(1)
					expect(grain <= (if far < 150 then 1 elseif far < 380 then 2 else 4)).toBe(true)
				end
			end
			local only, list = at(x, z, 130, 0, 0) -- a weak phone
			expect((only(x + 129, z))).toBe(1)
			expect((only(x + 300, z))).toBe(0)
			for _, one in list do
				expect(one[1]).toBe(1)
			end
		end)

		it(
			"draws the distance with the same rule: over the ground, light, and no road is lost in the wide grid",
			function()
				local Drawn, Ground = t.Shared("Land", "Drawn"), t.Shared("Land", "Ground")
				local road, seen =
					t.Shared("Land", "Palette").Slots[t.Shared("Land", "Palette").Of.toon.road][3], 0
				for _, grain in { 2, 4 } do
					local size = Drawn.SIZE * grain
					for cx = -1, 0 do
						local tile = Drawn.tile(cx, 0, nil, grain)
						expect(#tile.faces < 7000).toBe(true)
						expect(#tile.places == #tile.normals and #tile.places == #tile.paints).toBe(true)
						for i, p in tile.places do
							expect(math.max(math.abs(p.X), math.abs(p.Z)) <= size / 2 + 2 * grain).toBe(true)
							if i % 7 == 0 then
								local over = p.Y
									- Ground.Floor(p.X + (cx + 0.5) * size + 2, p.Z + size / 2 + 2)
								expect(over > -14 and over < 14).toBe(true) -- between two corners a bank is cut short
							end
						end
						-- Wherever the ground is a road, sand is drawn near by.
						local sand = {}
						for i, p in tile.places do
							local c = tile.paints[i]
							if
								math.abs(c.R - road.R) + math.abs(c.G - road.G) + math.abs(c.B - road.B)
								< 0.25
							then
								table.insert(sand, p)
							end
						end
						for x = 20, size - 20, 13 do
							for z = 20, size - 20, 17 do
								local _, _, edge = Ground.Fine(cx * size + 2 + x, 2 + z)
								if edge < -3 then
									local best = 1e9
									for _, p in sand do
										best = math.min(
											best,
											math.abs(p.X + size / 2 - x) + math.abs(p.Z + size / 2 - z)
										)
									end
									expect(best < 14 * grain).toBe(true)
									seen += 1
								end
							end
						end
					end
				end
				expect(seen > 40).toBe(true)
			end
		)

		it(
			"lays ripples around the eye that come again after a step, light and with their faces up",
			function()
				local Ripple = t.Shared("Land", "Ripple")
				local seen = {}
				for which = 1, 2 do
					local sheet = Ripple.sheet(which)
					expect(#sheet.faces > 300 and #sheet.faces < 1600).toBe(true)
					for _, face in sheet.faces do
						local a, b, c = sheet.places[face[1]], sheet.places[face[2]], sheet.places[face[3]]
						expect((b - a):Cross(c - a).Y > 0).toBe(true)
					end
					for _, p in sheet.places do
						seen[string.format("%d %.2f %.2f", which, p.X, p.Z)] = true
					end
					for _, p in sheet.places do
						if p.X < Ripple.REACH - Ripple.STEP - 2 and math.abs(p.Z) < Ripple.REACH - 2 then
							local far = string.format("%d %.2f %.2f", which, p.X + Ripple.STEP, p.Z)
							expect(seen[far] or far).toBe(true)
						end
					end
				end
				local x, z = Ripple.under(100, -47)
				expect(math.abs(x - 100) <= 16 and math.abs(z + 47) <= 16 and x % Ripple.STEP == 0).toBe(true)
			end
		)

		it(
			"draws foam on the water along every shore and small waves out on it, and nothing of it on land",
			function()
				local Drawn, Ground = t.Shared("Land", "Drawn"), t.Shared("Land", "Ground")
				local lines, land, all = 0, 0, 0
				for _, home in { { 0, 0 }, { 0, 1300 } } do
					for cx = -2, 1 do
						local cz = home[2] // Drawn.SIZE
						local tile = Drawn.tile(cx, cz)
						for _, foam in tile and tile.foam or {} do
							lines += 1
							for _, face in foam.faces do
								local a, b, c =
									foam.places[face[1]], foam.places[face[2]], foam.places[face[3]]
								expect((b - a):Cross(c - a).Y > -0.01).toBe(true)
							end
							for _, p in foam.places do
								expect(p.Y > 0 and p.Y < 0.4).toBe(true) -- the waves of the water are 0.08 high
								all += 1
								local x = p.X + (cx + 0.5) * Drawn.SIZE + 2
								local z = p.Z + (cz + 0.5) * Drawn.SIZE + 2
								land += if Ground.Floor(x, z) > 0.35 then 1 else 0
							end
						end
					end
				end
				expect(lines > 5).toBe(true)
				expect(all > 500).toBe(true)
				expect(land / all < 0.03).toBe(true)
				local far = Drawn.tile(0, 1300 // (Drawn.SIZE * 4), nil, 4)
				expect(#far.foam).toBe(1)
			end
		)

		it(
			"sews the quilt with whole stitches, evenly, and none is torn where two tiles meet",
			nine(function()
				local Drawn = t.Shared("Land", "Drawn")
				local home = Lands.ById.plush
				local tile = Drawn.tile((home.x + 128) // Drawn.SIZE, (home.z + 256) // Drawn.SIZE).sewn
				expect(#tile.places % 6).toBe(0) -- nothing but threads
				local half, thread = Drawn.SIZE / 2, t.Roblox.Color3.fromRGB(0xFF, 0xF6, 0xE6)
				local many, whole, i = 0, 0, 1
				while i <= #tile.places - 5 do
					if tile.paints[i] == thread and tile.paints[i + 5] == thread then
						local from, to = tile.places[i], tile.places[i + 1]
						local long = ((to - from) * t.Roblox.Vector3.new(1, 0, 1)).Magnitude
						many += 1
						whole += if long > 2 and long < 2.8 then 1 else 0
						expect(
							math.max(math.abs(from.X), math.abs(from.Z), math.abs(to.X), math.abs(to.Z))
								<= half
						).toBe(true)
						i += 6
					else
						i += 1
					end
				end
				expect(many > 60).toBe(true)
				expect(whole / many > 0.9).toBe(true) -- around a sharp corner one is shorter
			end)
		)

		it(
			"never lays two skins of one height into each other: they would flicker",
			nine(function()
				local Ground = t.Shared("Land", "Ground")
				local wrong = {}
				for _, land in Lands.List do
					for x = land.x - 632, land.x + 632, 16 do
						for z = land.z - 632, land.z + 632, 16 do
							local h, _, edge = Ground.Fine(x, z)
							local slope = math.max(
								math.abs(Ground.Fine(x + 2, z) - h),
								math.abs(Ground.Fine(x, z + 2) - h)
							) / 2
							local over: { [number]: number } = {}
							Ground.Draw(x, z, h, slope, edge, function(key, value, slot)
								if value > 0 and slot ~= 0 then
									local height = if key == 12 or key >= 280 and key < 300
										then key
										else key // 100 -- as Drawn lifts them
									if over[height] and over[height] ~= key then
										table.insert(wrong, `{land.id} {x},{z}: {over[height]} and {key}`)
									end
									over[height] = key
								end
							end)
						end
					end
				end
				expect(table.concat(wrong, "; ", 1, math.min(#wrong, 5))).toBe("")
			end)
		)

		it(
			"agrees with the terrain: where the ground has the colour of a road, one is drawn",
			nine(function()
				local Ground = t.Shared("Land", "Ground")
				local wrong = {}
				for _, land in Lands.List do
					for x = -590, 590, 59 do
						for z = -590, 590, 59 do
							local wx, wz = land.x + x, land.z + z
							local h, road, edge = Ground.Fine(wx, wz)
							local drawn = false
							Ground.Draw(wx, wz, h, 0, edge, function(key, value)
								drawn = drawn or (key == 500 and value > 0)
							end)
							if road > 0.95 and not drawn then
								table.insert(wrong, land.id .. " " .. x .. "," .. z)
							end
						end
					end
				end
				expect(wrong).toEqual({})
			end)
		)
	end)

	describe("Things", function()
		it(
			"puts the same things in the same places every time, each in its own land",
			nine(function()
				local Things, Ground = t.Shared("Land", "Things"), t.Shared("Land", "Ground")
				for _, land in Lands.List do
					local numbers = {}
					for _, row in Things.of(land.id) do
						expect(Ground.At(row.x, row.z)).toBe(land.id)
						if row.key then
							expect(numbers[row.key]).toBeNil()
							numbers[row.key] = true
							expect(Things.get(row.key) == row).toBe(true)
						end
					end
					for _, kind in KINDS do
						for _, spot in Things and t.Shared("Land", "Spots").of(land.id, kind) do
							expect(Ground.At(spot.x, spot.z)).toBe(land.id)
						end
					end
				end
				expect(Things.get("t_nowhere_1")).toBeNil()
				expect(Things.get("t_toon_4000")).toBeNil()
				expect(Things.get("w_12")).toBeNil()
			end)
		)

		it("fills Toon Meadows with things of all four sizes", function()
			local Things = t.Shared("Land", "Things")
			local sizes = { 0, 0, 0, 0 }
			for _, row in Things.list("toon") do
				sizes[row.natural + 1] += 1
			end
			for size, least in { 40, 40, 20, 1 } do
				expect(sizes[size] >= least).toBe(true)
			end
			expect(#Things.near(0, 0, 200) > 0).toBe(true)
			expect(Things.natural("toon/cottage")).toBe(2)
			expect(Things.natural("toon/nothing")).toBeNil()
		end)

		it(
			"gives every land a bath as soon as there is a recipe for it, and it stands dry beside the road",
			function()
				local Things, Ground = t.Shared("Land", "Things"), t.Shared("Land", "Ground")
				local baths = {}
				for _, row in Things.seams() do
					local land = string.match(row.recipe, "^(%a+)/bath$")
					if land then
						baths[land .. if row.scale < 1 then " in " .. row.land else ""] = true
						expect(Ground.At(row.x, row.z)).toBe(row.land)
						expect(row.scale).toBe(if land == row.land then 1 else 0.5)
						expect(Ground.Height(row.x, row.z) > 0).toBe(true)
						expect(Ground.Road(row.x, row.z) < 0.5).toBe(true)
					end
				end
				expect(baths.jelly).toBe(true)
				-- At the open gates of Toon Meadows the neighbours leak.
				expect(baths["jelly in toon"]).toBe(true)
				expect(baths["plush in toon"]).toBe(true)
			end
		)

		it("prints the paws of the dog between the homes and the roads", function()
			local Ground = t.Shared("Land", "Ground")
			local pressed = 0
			for x = 170, 520, 5 do
				for z = -140, 0, 5 do
					if Ground.Paw(x, z) then
						pressed += 1
						for _, site in Lands.SITES do
							expect((x - site.x) ^ 2 + (z - site.z) ^ 2 > 54 * 54).toBe(true)
						end
					end
				end
			end
			expect(pressed > 150).toBe(true)
			expect(Ground.Paw(0, 0)).toBe(false)
		end)

		it(
			"shows from every road of a filled land something small, something of a house and something of a hill",
			function()
				local Things, Ground = t.Shared("Land", "Things"), t.Shared("Land", "Ground")
				local bare = {}
				for _, land in Lands.List do
					local rows = Things.of(land.id)
					if #rows > 100 then
						for x = -600, 600, 40 do
							for z = -600, 600, 40 do
								local wx, wz = land.x + x, land.z + z
								if Ground.Road(wx, wz) > 0.6 then
									local small, house, hill = false, false, false
									for _, row in rows do
										local d = (row.x - wx) ^ 2 + (row.z - wz) ^ 2
										local size = math.max(row.wide, row.tall)
										small = small or (size < 16 and d < 90 * 90)
										house = house or (size >= 14 and d < 260 * 260)
										hill = hill or (size >= 60 and d < 900 * 900)
									end
									if not (small and house and hill) then
										table.insert(bare, string.format("%s %d,%d", land.id, x, z))
									end
								end
							end
						end
					end
				end
				expect(bare).toEqual({})
			end
		)

		it("leaves the 24 homes free, flat, and each with a way to go", function()
			local Things, Ground = t.Shared("Land", "Things"), t.Shared("Land", "Ground")
			expect(#Lands.SITES).toBe(24)
			for n, site in Lands.SITES do
				local own = t.Shared("Land", "Spots").of("toon", "home")[n]
				expect({ own.x, own.z }).toEqual({ site.x, site.z })
				local h = Ground.Height(site.x, site.z)
				for a = 0, 330, 30 do
					local x, z = site.x + 46 * math.cos(math.rad(a)), site.z + 46 * math.sin(math.rad(a))
					expect(math.abs(Ground.Height(x, z) - h) < 1).toBe(true)
				end
				for _, row in Things.of("toon") do
					if not row.on and not row.up then
						expect((row.x - site.x) ^ 2 + (row.z - site.z) ^ 2 > 50 * 50).toBe(true)
					end
				end
			end
		end)

		it(
			"has level, dry, empty ground for every ranch that walks",
			nine(function()
				local Things, Ground = t.Shared("Land", "Things"), t.Shared("Land", "Ground")
				local many = {}
				for _, bed in Lands.BEDS do
					many[bed.land] = (many[bed.land] or 0) + 1
					expect(Lands.at(bed.x, bed.z)).toBe(bed.land)
					local h = Ground.Height(bed.x, bed.z)
					expect(h > 1).toBe(true)
					local wrong = {}
					for dx = -70, 70, 14 do
						for dz = -70, 70, 14 do
							local at, way = Ground.Fine(bed.x + dx, bed.z + dz)
							if math.abs(at - h) > 1.6 or way > 0.5 then
								table.insert(
									wrong,
									string.format(
										"%s %d,%d: %.1f of %.1f, way %.1f",
										bed.id,
										dx,
										dz,
										at,
										h,
										way
									)
								)
							end
						end
					end
					expect(wrong).toEqual({})
					for _, row in Things.of(bed.land) do
						if not row.on and not row.up then
							expect(
								math.max(math.abs(row.x - bed.x), math.abs(row.z - bed.z)) >= Lands.BED / 2
							).toBe(true)
						end
					end
					for _, other in Lands.BEDS do
						if other ~= bed and other.land == bed.land then
							expect(
								math.max(math.abs(other.x - bed.x), math.abs(other.z - bed.z)) >= Lands.BED
							).toBe(true)
						end
					end
				end
				expect(many).toEqual({
					jelly = 4,
					clay = 2,
					plush = 4,
					foil = 4,
					painted = 3,
					film = 4,
					fluff = 4,
					moon = 4,
				})
			end)
		)

		it("leaves a present on every home site, on the site and not beside it", function()
			local Things = t.Shared("Land", "Things")
			local many, first = {}, {}
			for _, row in Things.presents() do
				local site
				for _, one in Lands.SITES do
					site = if one.id == row.site then one else site
				end
				local at = Things.place(row).Position
				expect((at.X - site.x) ^ 2 + (at.Z - site.z) ^ 2 < 46 * 46).toBe(true)
				expect(row.key).toBe(false)
				first[row.site] = first[row.site] or row.recipe
			end
			for _, site in Lands.SITES do
				expect(first[site.id] ~= nil).toBe(true)
				many[first[site.id]] = (many[first[site.id]] or 0) + 1
			end
			expect(many["toon/pond"]).toBe(4)
			expect(many["toon/carpet_paw"]).toBe(1) -- each side has another carpet
		end)

		it(
			"puts a toy together as the ranch does: the mushroom has its cap, once",
			nine(function()
				local Things = t.Shared("Land", "Things")
				for _, land in Lands.List do
					local seen = {}
					for _, row in Things.of(land.id) do
						if row.on and string.find(row.recipe, "/decor_") then
							local name =
								string.format("%s %.2f %.2f %.2f", row.recipe, row.dx, row.dy, row.dz)
							seen[row.on] = seen[row.on] or {}
							expect(seen[row.on][name]).toBe(nil)
							seen[row.on][name] = true
						end
					end
				end
				for _, row in Things.of("toon") do
					if row.recipe == "toon/decor_bouncer" then
						expect(row.parts[1].recipe).toBe("toon/decor_bouncer_cap")
					end
				end
			end)
		)

		it("drives the Express over the dog without a jump, and back, always on his back", function()
			local Express, Dog = t.Shared("Land", "Express"), t.Shared("Land", "Dog")
			local last
			for step = 0, Express.ROUND * 10 do
				local now = step / 10
				local way, _, waits = Express.now(now)
				expect(waits >= 0).toBe(true)
				if last then
					expect(math.abs(way - last) <= Express.SPEED / 10 + 0.01).toBe(true)
				end
				last = way
				for i = 0, Express.CARS do
					local at = Express.car(now, i).Position
					local fur = Dog.top(at.X, at.Z)
					expect(fur ~= nil and at.Y > fur and at.Y < fur + 2).toBe(true)
				end
			end
			local a, b = Express.now(3), Express.now(3 + Express.ROUND)
			expect(a).toBe(b)
		end)

		it("leads the road over the bridge without a step", function()
			local Ground = t.Shared("Land", "Ground")
			local Things = t.Shared("Land", "Things")
			for _, row in Things.of("toon") do
				if row.recipe == "toon/bridge" then
					local dx, dz = math.sin(row.r), math.cos(row.r)
					local last
					for k = -34, 34 do
						local h = Ground.Height(row.x + dx * k, row.z + dz * k)
						expect(h > 7.5).toBe(true)
						if last then
							expect(math.abs(h - last) < 1.7).toBe(true)
						end
						last = h
					end
					return
				end
			end
			error("there is no bridge")
		end)

		it(
			"folds what is not open yet: nothing in it, and one hem all along the open lands that nobody rides through",
			function()
				local Ground, Fold = t.Shared("Land", "Ground"), t.Shared("Land", "Fold")
				local Things, Api = t.Shared("Land", "Things"), {}
				t.Shared("Land", "Api")(Api)
				local hems = 0
				for _, id in Lands.NEXT do
					expect(Lands.open(id)).toBe(false)
					expect(#Things.of(id)).toBe(0)
					expect(#Api:Spots(id, "seesaw")).toBe(0)
				end
				for _, id in Lands.FIRST do
					expect(#Things.of(id) > 200).toBe(true)
					expect(#Api:Spots(id, "seesaw") > 0).toBe(true)
				end
				for _, seam in Lands.SEAMS do
					local a, b = Lands.open(seam.a), Lands.open(seam.b)
					if a == b then
						continue
					end
					hems += 1
					local out = if a then 1 else -1
					for along = -588, 588, 12 do -- in a corner it is the hem of the other side
						local best = 0
						for d = 30, 80, 4 do
							best = math.max(
								best,
								Ground.Floor(
									seam.x + (if seam.along == "x" then along else d * out),
									seam.z + (if seam.along == "z" then along else d * out)
								)
							)
						end
						expect(best > Fold.BASE + 18).toBe(true)
					end
				end
				expect(hems).toBe(6)
			end
		)

		it(
			"sews the hem: every stitch lies on the cloth, every needle sticks in it, its loop lies before the gate",
			function()
				local Ground, Things = t.Shared("Land", "Ground"), t.Shared("Land", "Things")
				local needles, stitches = 0, 0
				for _, row in Things.seams() do
					local at = Things.place(row)
					if row.recipe == "toon/fold_stitch" then
						stitches += 1
						expect(math.abs(at.Y - Ground.Floor(at.X, at.Z)) < 1).toBe(true)
					elseif row.recipe == "toon/fold_needle" then
						needles += 1
						expect(math.abs(at.Y - Ground.Floor(at.X, at.Z)) < 2.5).toBe(true)
						local c, sn = math.cos(row.r), math.sin(row.r) -- the loop lies 66 to its left, 50 before it, 33 below
						local x, z = at.X - 66 * c + 50 * sn, at.Z + 66 * sn + 50 * c
						local above = at.Y - 33 - Ground.Floor(x, z)
						if math.abs(above) > 2 then
							error(
								string.format("the loop at %.0f, %.0f is %.1f over the ground", x, z, above)
							)
						end
					end
				end
				expect(needles).toBe(6)
				expect(stitches > 120).toBe(true)
			end
		)

		it(
			"has twelve kinds with a golden rim in each open land, and all of them stand there and can be sized",
			function()
				local Things, Twelve = t.Shared("Land", "Things"), t.Shared("Land", "Twelve")
				for _, id in Lands.FIRST do
					expect(#Twelve[id]).toBe(12)
					local there = {}
					for _, row in Things.list(id) do
						there[row.recipe] = true
					end
					for _, recipe in Twelve[id] do
						if not there[recipe] then
							error("nobody can size a " .. recipe .. " in " .. id)
						end
						expect(Twelve.has(recipe)).toBe(true)
					end
				end
				expect(Twelve.has("toon/fence_peep")).toBe(false)
			end
		)

		it(
			"throws whoever stands in the cloud back to an open land, and lets everybody climb the hem",
			function()
				local Fold = t.Shared("Land", "Fold")
				for _, at in
					{
						{ 1100, 200 },
						{ 0, -1500 },
						{ 1500, -1500 },
						{ -1000, 1000 },
						{ -1900, 1900 },
						{ 830, 1900 },
					}
				do
					local x, z = at[1], at[2]
					local hops = 0
					while true do
						local wx, wz = Fold.back(x, z)
						if not wx then
							break
						end
						x, z = x + wx * 60, z + wz * 60
						hops += 1
						assert(hops < 60, "never comes home")
					end
					expect(Fold.depth(x, z) < Fold.CLOUD).toBe(true)
					expect(hops > 0).toBe(true)
				end
				expect(Fold.back(0, 0)).toBeNil()
				expect(Fold.back(650 + Fold.CREST, 100)).toBeNil()
			end
		)

		it("takes the water out of the lagoon and lets it in again, and leaves the bay as it is", function()
			local Tide, Ebb = t.Shared("Land", "Tide"), t.Server("Land", "Ebb")
			local Ground = t.Shared("Land", "Ground")
			local calls, voxels = 0, {}
			local terrain = {
				WriteVoxelChannels = function(_, region, _, channels)
					expect(channels.SolidOccupancy).toBeNil() -- the ground stays as it is
					calls += 1
					local low = region.low
					for i, wall in channels.LiquidOccupancy do
						for y, line in wall do
							for j, share in line do
								voxels[string.format("%d,%d,%d", low.X + i * 4 - 2, y, low.Z + j * 4 - 2)] =
									share
							end
						end
					end
				end,
			}
			local ebb = Ebb.new(terrain, function(low, high)
				expect(high.Y).toBe(0)
				return { low = low }
			end)
			expect(ebb:Step(0)).toBe(0) -- nobody has given it a clock: nothing to do
			expect(Tide.at(0, 1500, 0)).toBe(0)
			local share = 0
			Tide.Register("lagoon", function()
				return share
			end)
			share = 1
			local ticks = 0
			while ebb:Step(0) > 0 do
				ticks += 1
			end
			expect(ticks < 15).toBe(true)
			expect(calls < 60).toBe(true)
			expect(Tide.at(0, 1500, 0)).toBe(-16)
			expect(Tide.at(0, 1800, 0)).toBe(0) -- the bay
			local dry, wet = 0, 0
			for place, full in voxels do
				local x, _, z = string.match(place, "^(%-?%d+),(%d+),(%-?%d+)$")
				local inside = Tide.In(Tide.List[1], tonumber(x), tonumber(z))
				if inside then
					expect(full).toBe(0)
					dry += 1
				elseif full > 0 then
					expect(Ground.Floor(tonumber(x), tonumber(z)) < 2).toBe(true)
					wet += 1
				end
			end
			expect(dry > 10000).toBe(true)
			expect(wet > 0).toBe(true)
			share = 0
			repeat
				local more = ebb:Step(0)
			until more == 0
			expect(voxels["2,4,1502"]).toBe(1)
			Tide.Register("lagoon", nil)
		end)

		it("calls things what they are: whatever has a size word is about as large as that body", function()
			local Things, SIZES = t.Shared("Land", "Things"), t.Content("Big").SIZES
			local wrong = {}
			for _, id in Lands.FIRST do
				for _, row in Things.list(id) do
					local times = math.max(row.wide, row.tall) / SIZES[row.natural + 1].studs
					if
						row.tall > 14 and row.natural == 0
						or row.natural > 0 and (times < 0.4 or times > 3.3)
					then
						table.insert(
							wrong,
							string.format(
								"%s %d,%d is %.0f x %.0f",
								row.recipe,
								row.x,
								row.z,
								row.wide,
								row.tall
							)
						)
					end
				end
			end
			expect(wrong).toEqual({})
		end)

		it("lets the dog get up when the wonder is his, softly, and lie down exactly as before", function()
			local Dog, Wonders, at = t.Shared("Land", "Dog"), t.Content("Wonders"), 86400 * 20800
			expect(Wonders.ById.toon.long).toBe(Dog.LONG)
			expect(Dog.since(at + 5)).toBe(nil)
			Wonders.Force("plush", at)
			expect(Dog.since(at + 5)).toBe(nil)
			Wonders.Force("toon", at)
			expect(Dog.next(at - 200)).toBe(at)
			expect(Dog.since(at - 1)).toBe(nil)
			expect(Dog.since(at + 5)).toBe(5)
			expect(Dog.since(at + Dog.LONG)).toBe(nil)
			Wonders.Force()
			local lift, turn, tilt = Dog.pose(0)
			for s = 0, Dog.LONG, 0.1 do
				local l, r, i = Dog.pose(s)
				if s < Dog.TURNS[2] then -- three times round is not at all
					expect(r - turn >= 0 and r - turn < 0.07).toBe(true)
					turn = r
				end
				expect(math.abs(l - lift) < 2.4 and math.abs(i - tilt) < 0.01).toBe(true)
				lift, tilt = l, i
			end
			expect(lift == 0 and tilt == 0).toBe(true)
		end)

		it(
			"carries who is on the dog, lets everybody else walk under him, and keeps his feet on the ground",
			function()
				local Dog, Ground = t.Shared("Land", "Dog"), t.Shared("Land", "Ground")
				t.Shared("Land", "Things")
				local function at(s, fn)
					Dog.Force = s
					Dog.set(0)
					local ok, why = pcall(fn)
					Dog.Force = nil
					Dog.set(0)
					assert(ok, why)
				end
				local x, _, z = Dog.skin(0.5, 0.5)
				local lies = Ground.Height(x, z)
				expect(lies > 50).toBe(true)
				at(300, function()
					expect(Ground.Height(x, z)).toBe(Ground.Floor(x, z)) -- a sheep that walks there
					expect(Ground.Height(x, z, Ground.Floor(x, z) + 6)).toBe(Ground.Floor(x, z))
					expect(math.abs(Ground.Height(x, z, lies + Dog.LIFT) - lies - Dog.LIFT) < 0.01).toBe(true)
				end)
				local y = lies
				for s = 0, 13, 1 / 30 do -- on his back while he gets up
					at(s, function()
						y = Ground.Height(x, z, y)
					end)
				end
				expect(math.abs(y - lies - Dog.LIFT) < 0.01).toBe(true)
				for s = 640, 700, 0.25 do
					local lift, turn = Dog.pose(s)
					for i = 1, 4 do
						local fx, fz, high = Dog.leg(i, lift, turn, s * 2)
						local far = math.sqrt((fx - Dog.X) ^ 2 + (fz - Dog.Z) ^ 2)
						expect(high >= 0 and high <= 18.01 and math.abs(far - Dog.RADIUS) < 31).toBe(true)
					end
				end
				expect(Ground.Height(x, z)).toBe(lies)
			end
		)

		it(
			"lets one stand on the dog as he is drawn: back, tongue, legs, paws, and nowhere in him",
			function()
				local Dog = t.Shared("Land", "Dog")
				local function between(x, z, low, high)
					local y = Dog.lying(x, z) or -1
					if y < low or y > high then
						error(
							string.format(
								"%d,%d: %.1f, not %.1f to %.1f (tools/skin -- write)",
								x,
								z,
								y,
								low,
								high
							)
						)
					end
				end
				between(-18, 225, 3.5, 5.5) -- his tongue
				between(-225, 20, 45, 65) -- his back
				between(-276, 87, 20, 34) -- the leg beside him
				between(-118, 291, 20, 34) -- a paw
				between(204, 240, 20, 34) -- his tail
				expect(Dog.lying(0, 20)).toBeNil() -- in the middle is the lake
				-- while he gets up nobody falls or jumps: his back is the same height lying and standing
				local x, _, z = Dog.skin(0.5, 0.5)
				expect(Dog.lying(x, z)).toBe(Dog.lying(x, z, true))
			end
		)

		it("hides what was lost under the dog: nothing looks out of him while he sleeps", function()
			local Dog, Things = t.Shared("Land", "Dog"), t.Shared("Land", "Things")
			local Ground = t.Shared("Land", "Ground")
			local many, out = 0, {}
			for _, row in Things.list("toon") do
				if row.lost then
					many += 1
					local r = row.wide / 2 * 0.8
					for _, d in { { 0, 0 }, { r, 0 }, { -r, 0 }, { 0, r }, { 0, -r } } do
						local c, s = math.cos(row.r), math.sin(row.r)
						local flat = if row.recipe == "toon/lost_bone" then 0.3 else 1 -- it is long, not deep
						local x, z = row.x + d[1] * c + d[2] * flat * s, row.z - d[1] * s + d[2] * flat * c
						local over = Dog.lying(x, z)
						if not over or over < Ground.Floor(row.x, row.z) + row.tall * 0.7 then
							table.insert(out, string.format("%s %d,%d", row.recipe, row.x, row.z))
						end
					end
				end
			end
			expect(many > 10).toBe(true)
			expect(out).toEqual({})
		end)
	end)
end
