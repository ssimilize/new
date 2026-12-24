return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands = t.Content("Lands")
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
				expect(math.abs(field.Height(300, 0) - 50) < 0.01).toBe(true)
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

		it("has no step between two lands: everywhere on a seam both sides meet", function()
			for _, seam in Lands.SEAMS do
				for along = -600, 600, 40 do
					local x = seam.x + (if seam.along == "x" then along else 0)
					local z = seam.z + (if seam.along == "z" then along else 0)
					local dx, dz = if seam.along == "z" then 2 else 0, if seam.along == "x" then 2 else 0
					expect(math.abs(Ground.Fine(x - dx, z - dz) - Ground.Fine(x + dx, z + dz)) < 5).toBe(true)
				end
			end
		end)

		it("carries what lies on it: a top counts for feet, not for the terrain", function()
			Ground.RegisterTop("test", function(x, z)
				return if math.abs(x - 5000) < 10 and z == 0 then 77 else nil
			end)
			expect(Ground.Height(5000, 0)).toBe(77)
			expect(Ground.Floor(5000, 0) < 0).toBe(true)
			expect(Ground.Top(5020, 0)).toBeNil()
		end)

		it("gives every place a look that the palette knows", function()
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
	end)

	describe("Things", function()
		it("puts the same things in the same places every time, each in its own land", function()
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
	end)
end
