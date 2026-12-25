-- From which side one looks at a fight: never into the sun where another side is as good, and with something of the land behind the two.
return function(t)
	local it, expect = t.it, t.expect
	local Side, Places = t.Shared("Ring", "Side"), t.Shared("Ring", "Places")
	local Vector3 = t.Roblox.Vector3

	-- A land that is flat, with these things on it. height(x, z) -> studs
	local function land(things: { any }?, height: ((number, number) -> number)?)
		return {
			Height = function(_, x, z)
				return if height then height(x, z) else 1
			end,
			Things = function(_, x, z, reach)
				local list = {}
				for _, one in things or {} do
					if (one.x - x) ^ 2 + (one.z - z) ^ 2 <= reach * reach then
						table.insert(list, one)
					end
				end
				return list
			end,
		}
	end
	local function view(yaw: number): (number, number)
		return -math.sin(yaw), -math.cos(yaw)
	end

	it("the wild one stays where it stands, whatever side is taken", function()
		for size = 1, 3 do
			for hour = 0, 7 do
				local a = hour * math.pi / 4
				local sun = Vector3.new(math.cos(a) * 0.8, 0.6, math.sin(a) * 0.8)
				local x, z, yaw = Side.pick(land(), 200, -90, size, sun)
				local home = Places.home("it", 0, size)
				local s, c = math.sin(yaw), math.cos(yaw)
				expect(math.abs(x + home.X * c + home.Z * s - 200) < 1e-3).toBe(true)
				expect(math.abs(z + home.Z * c - home.X * s + 90) < 1e-3).toBe(true)
			end
		end
	end)

	it("on a flat field nobody looks into the sun, wherever it stands", function()
		for step = 0, 23 do
			local a = step * math.pi / 12
			local sun = Vector3.new(math.cos(a) * 0.9, 0.43, math.sin(a) * 0.9)
			local _, _, yaw, told = Side.pick(land(), 0, 0, 2, sun)
			local vx, vz = view(yaw)
			expect(vx * sun.X + vz * sun.Z < 1e-6).toBe(true)
			expect(told.sun < 1e-6).toBe(true)
		end
	end)

	it("where a village stands on one side only, it is behind the two", function()
		local village = {}
		for i = -4, 4 do -- in the east, 200 studs away
			table.insert(village, { x = 200, z = i * 30, tall = 24, wide = 24, natural = 2 })
		end
		local _, _, yaw, told = Side.pick(land(village), 0, 0, 2, Vector3.new(0, 1, 0))
		local vx = view(yaw)
		expect(vx > 0.8).toBe(true)
		expect(told.land > 0.5).toBe(true)
		-- With the evening sun right over it: rather another side, a dark fight is worse than an empty horizon.
		local _, _, other, less = Side.pick(land(village), 0, 0, 2, Vector3.new(0.95, 0.3, 0))
		expect(view(other) < 0.5).toBe(true)
		expect(less.sun < 0.5).toBe(true)
	end)

	it("dry and flat come before sun and view", function()
		-- Water everywhere but in the west, and the sun in the west.
		local shore = land(nil, function(x, _)
			return if x > 12 then -6 else 1
		end)
		local _, _, yaw, told = Side.pick(shore, 0, 0, 1, Vector3.new(-0.95, 0.3, 0))
		expect(told.wet).toBe(0)
		expect(view(yaw) < 0.5).toBe(true)
	end)

	it("a picture whose place is given turns away from a low sun, and no farther than it must", function()
		for step = 0, 23 do
			local yaw = step * math.pi / 12
			for hour = 0, 11 do
				local a = hour * math.pi / 6 + 0.1
				local low = Vector3.new(math.cos(a) * 0.9, 0.43, math.sin(a) * 0.9)
				local other = Side.turned(yaw, low)
				local vx, vz = view(other)
				expect((vx * low.X + vz * low.Z) / 0.9 < 0.18).toBe(true)
				local ox, oz = view(yaw)
				if ox * low.X + oz * low.Z <= 0 then
					expect(other).toBe(yaw)
				end
				expect(vx * ox + vz * oz > 0.17).toBe(true) -- 80 degrees at most
				expect(Side.turned(yaw, Vector3.new(math.cos(a) * 0.4, 0.92, 0))).toBe(yaw) -- at noon
			end
		end
	end)

	it("in the real lands: of a hundred fights hardly one looks into the light when it need not", function()
		local real = {}
		t.Shared("Land", "Api")(real)
		local Lands, rng = t.Content("Lands"), t.Package("Rng").new(11)
		local into, wet, all = 0, 0, 0
		for _, id in { "toon", "plush", "jelly" } do
			local L = Lands.ById[id]
			for _ = 1, 40 do
				local x, z
				repeat
					x = L.x + (rng:Next() - 0.5) * Lands.SIDE * 0.9
					z = L.z + (rng:Next() - 0.5) * Lands.SIDE * 0.9
				until real:Height(x, z) > 0.5 and #real:Things(x, z, 6) == 0
				local a = rng:Next() * 2 * math.pi
				local sun = Vector3.new(math.cos(a) * 0.85, 0.53, math.sin(a) * 0.85)
				local size = rng:Int(1, 3)
				local _, _, _, told = Side.pick(real, x, z, size, sun)
				all += 1
				into += if told.sun > 0.5 then 1 else 0
				wet += told.wet
			end
		end
		expect(all).toBe(120)
		if into > 14 then
			error(into .. " of 120 look into the light") -- it was a third of them before the light was asked
		end
		expect(wet / all < 0.3).toBe(true)
	end)
end
