-- Crumbs: where they lie, how many one finds, and that they come by themselves on both sides.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Crumbs", "Rules"), t.Shared("Crumbs", "Config")
	local Lands, Big = t.Content("Lands"), t.Content("Big")
	local Land = t.Shared("Land", "Ground")

	local function some(day: number, fn: (any, number, number) -> ())
		for cx = -14, 13, 3 do
			for cz = -14, 13, 3 do
				local crumb = Rules.at(cx, cz, day)
				if crumb then
					fn(crumb, cx, cz)
				end
			end
		end
	end

	describe("where they lie", function()
		it("in its own cell, on dry open ground beside the roads, of the stuff of the land", function()
			local count = 0
			some(7, function(crumb, cx, cz)
				count += 1
				local x, z = Rules.cell(crumb.x, crumb.z)
				expect(x).toBe(cx)
				expect(z).toBe(cz)
				local h, road = Land.Fine(crumb.x, crumb.z)
				expect(h > 1 and road <= 0).toBe(true)
				expect(crumb.stuff).toBe(Lands.ById[crumb.land].stuff)
				expect(Lands.open(crumb.land)).toBe(true)
			end)
			expect(count > 30).toBe(true)
		end)

		it("somewhere else on the next game day, the same for whoever asks twice", function()
			local before, same, moved = {}, 0, 0
			some(7, function(crumb, cx, cz)
				before[Rules.id(cx, cz)] = crumb.x
			end)
			some(8, function(crumb, cx, cz)
				moved += if before[Rules.id(cx, cz)] ~= crumb.x then 1 else 0
			end)
			some(7, function(crumb, cx, cz)
				same += if before[Rules.id(cx, cz)] == crumb.x then 0 else 1
			end)
			expect(moved > 30).toBe(true)
			expect(same).toBe(0)
		end)

		it("never outside the map or in a land that is folded", function()
			expect(Rules.at(200, 0, 7)).toBeNil()
			for _, land in Lands.List do
				if not Lands.open(land.id) then
					local cx, cz = Rules.cell(land.x + 60, land.z + 60)
					expect(Rules.at(cx, cz, 7)).toBeNil()
				end
			end
		end)
	end)

	describe("how many", function()
		it("never more than twelve in any minute, whatever one does", function()
			for _, n in { 1, 2, 3 } do
				local purse, times = Rules.purse(0), {}
				for tick = 0, 2400 do
					local now = tick * 0.1
					if Rules.take(purse, now, n) then
						table.insert(times, now)
					end
				end
				for i, at in times do
					local sum = 0
					for k = i, #times do
						sum += if times[k] < at + 60 then n else 0
					end
					expect(sum <= Config.FULL + Config.BACK).toBe(true)
				end
				expect(#times * n > 25).toBe(true)
			end
		end)

		it("about five a minute for a kitten that walks straight on", function()
			local sum, minutes = 0, 0
			for _, way in { { -500, -100, 0.99, 0.13 }, { 100, -520, 0.2, 0.98 }, { -300, 500, 0.45, -0.89 } } do
				local x, z, purse, now, taken = way[1], way[2], Rules.purse(0), 0, {}
				while now < 50 do
					local ax, az = x, z
					x += way[3] * Big.SIZES[1].speed * 0.25
					z += way[4] * Big.SIZES[1].speed * 0.25
					now += 0.25
					Rules.around(ax, az, x, z, 0, function(cx, cz)
						local id, crumb = Rules.id(cx, cz), Rules.at(cx, cz, 7)
						if
							crumb
							and not taken[id]
							and Rules.meets(crumb, 0, ax, az, x, z, Config.EXTRA)
							and Rules.take(purse, now, 1)
						then
							taken[id] = true
							sum += 1
						end
					end)
				end
				minutes += now / 60
			end
			expect(sum / minutes > 3 and sum / minutes < 8).toBe(true)
		end)
	end)

	describe("in the game", function()
		local SYSTEMS = { "bag", "big", "land", "friends", "mount", "crumbs" }

		it("in golden light each counts three times, for every size, and the purse pays for one", function()
			local h = t.TestKernel.new({ systems = SYSTEMS })
			local p = h:Join()
			local Mount, Bag, Crumbs = h:System("Mount"), h:System("Bag"), h:System("Crumbs")
			h:System("Land"):SetWeather("toon", "golden", 600)
			h:Advance(12) -- the front has passed
			local found = 0
			for cx = -9, -2 do
				local crumb = Rules.at(cx, -2, Rules.day(h.adapters.Clock.Unix()))
				if crumb and crumb.land == "toon" then
					local had, left = Bag:Count(p, "stuff", "ink"), Crumbs:Left(p)
					Mount:Put(p, crumb.x, Land.Floor(crumb.x, crumb.z) + 0.5, crumb.z, "test")
					h:Advance(0.5)
					local got = Bag:Count(p, "stuff", "ink") - had
					if got > 0 then
						found += 1
						expect(got).toBe(3)
						expect(left - Crumbs:Left(p) <= 1).toBe(true)
					end
					h:Advance(10)
				end
			end
			expect(found > 0).toBe(true)
		end)

		it("lets four sizes find them, shows it, and forgets nothing", function()
			local h = t.TestKernel.new({ systems = SYSTEMS })
			local p = h:Join()
			local c = t.ClientHarness.new(h, p, { clients = SYSTEMS })
			local Mount, Bag, Bigs = h:System("Mount"), h:System("Bag"), h:System("Big")
			for _, land in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				Bigs:Grant(p, land)
			end
			c:Advance(1)
			local Crumbs = c.kernel:Get("Crumbs")
			local had = 0
			for size, n in Config.N do
				expect((Bigs:SetSize(p, Mount:Lead(p), size - 1))).toBe(true)
				had = Bag:Count(p, "stuff", "ink")
				Mount:Put(p, -330, Land.Floor(-330, -60) + 1, -60, "test")
				h:Advance(30) -- the purse is full again
				c:Advance(1.5)
				local lying = Crumbs:Lying()
				for k = 1, 6 do -- to where one lies (a hill finds it by itself)
					local one = lying[k]
					if one and Bag:Count(p, "stuff", "ink") == had then
						local at = if size == 3 and one.tree then one.tree else one
						Mount:Put(p, at.x, Land.Floor(at.x, at.z) + 0.5, at.z, "test")
						c:Advance(0.8)
					end
				end
				c:Advance(3)
				local got = Bag:Count(p, "stuff", "ink") - had
				expect(got >= n and got % n == 0).toBe(true)
			end
			expect(#c:Problems()).toBe(0)
		end)

		it("gives nothing in a fight, high up in the air, or for standing still", function()
			local h = t.TestKernel.new({ systems = SYSTEMS })
			local p = h:Join()
			local Mount, Bag = h:System("Mount"), h:System("Bag")
			h:Advance(1)
			local day = Rules.day(h.adapters.Clock.Unix())
			local list = {}
			some(day, function(crumb)
				table.insert(list, crumb)
			end)
			Mount:Take(p, "ring")
			Mount:Put(p, list[1].x, list[1].y, list[1].z, "test")
			h:Advance(2)
			expect(Bag:Count(p, "stuff")).toBe(0)
			Mount:Give(p, "ring")
			Mount:Put(p, list[2].x, list[2].y + 40, list[2].z, "test")
			h:Advance(2)
			expect(Bag:Count(p, "stuff")).toBe(0)
			Mount:Put(p, list[3].x, list[3].y, list[3].z, "test")
			h:Advance(20)
			expect(Bag:Count(p, "stuff")).toBe(1)
		end)
	end)
end
