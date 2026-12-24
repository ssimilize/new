-- There is always a way, it goes round what stands there, and it is short enough to be sent.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard, Rng = t.Shared("Night", "Yard"), t.Package("Rng")
	local BELL = { x = 100, z = -40 }

	local function gates(count)
		local list = {}
		for index = 1, count do
			local a = index / count * 2 * math.pi
			list[index] = { x = BELL.x + math.cos(a) * 58, z = BELL.z + math.sin(a) * 58 }
		end
		return list
	end
	local function clear(way, thing)
		local least = math.huge
		for d = 0, way.long, 0.5 do
			local x, z = Yard.at(way, d)
			least = math.min(least, math.sqrt((x - thing.x) ^ 2 + (z - thing.z) ^ 2))
		end
		return least
	end

	describe("Yard", function()
		it("goes straight over an empty yard", function()
			for _, both in Yard.new({ bell = BELL, gates = gates(6), things = {} }) do
				for _, way in both do
					expect(way.long >= 57.9 and way.long < 64).toBe(true)
					expect(way.knocks).toBe(false)
				end
			end
		end)

		it(
			"goes round a horse with small feet and over it with large ones, round a house with both",
			function()
				local gate = { { x = 158, z = -40 } }
				local horse = { x = 128, z = -40, size = 1, wide = 12 }
				local way = Yard.new({ bell = BELL, gates = gate, things = { horse } })[1]
				expect(clear(way.small, horse) > 5).toBe(true)
				expect(clear(way.large, horse) < 2).toBe(true)
				local house = { x = 128, z = -40, size = 2 }
				way = Yard.new({ bell = BELL, gates = gate, things = { house } })[1]
				expect(clear(way.small, house) > 8).toBe(true)
				expect(clear(way.large, house) > 11).toBe(true)
				expect(way.small.knocks or way.large.knocks).toBe(false)
			end
		)

		it("knocks politely when all is walled in", function()
			local wall = {}
			for index = 1, 24 do
				local a = index / 24 * 2 * math.pi
				wall[index] =
					{ x = BELL.x + math.cos(a) * 30, z = BELL.z + math.sin(a) * 30, size = 2, wide = 12 }
			end
			for _, both in Yard.new({ bell = BELL, gates = gates(3), things = wall }) do
				expect(both.small.knocks and both.large.knocks).toBe(true)
			end
		end)

		it("likes a path", function()
			local gate = { { x = 158, z = -40 } }
			local function path(x, z) -- a bow through z = -20
				return math.abs(z - (-40 + 20 * math.sin((x - 100) / 58 * math.pi))) < 4
			end
			local way = Yard.new({ bell = BELL, gates = gate, things = {}, path = path })[1].small
			local _, z = Yard.at(way, way.long / 2)
			expect(z > -30).toBe(true)
		end)

		it("holds in 60 full yards: 24 points at most, from the gate to the bell, never back", function()
			for seed = 1, 60 do
				local rng = Rng.new(Rng.seed("yard", seed))
				local things = {}
				for index = 1, 40 do
					things[index] = {
						x = BELL.x + rng:Float(-55, 55),
						z = BELL.z + rng:Float(-55, 55),
						size = rng:Int(0, 3),
						wide = rng:Float(4, 20),
					}
				end
				local list = gates(6)
				for index, both in Yard.new({ bell = BELL, gates = list, things = things }) do
					for _, way in both do
						local points = way.points
						expect(#points >= 2 and #points <= 24).toBe(true)
						local x, z = Yard.at(way, way.long)
						expect(math.abs(x - list[index].x) + math.abs(z - list[index].z) < 0.01).toBe(true)
						x, z = Yard.at(way, 0)
						expect(math.abs(x - BELL.x) + math.abs(z - BELL.z) < 0.01).toBe(true)
						for i = 2, #points do
							expect(points[i][3] < points[i - 1][3]).toBe(true)
						end
						local d = way.long * 0.4
						x, z = Yard.at(way, d)
						local _, off = Yard.near(way, x, z)
						expect(off < 0.01).toBe(true)
					end
				end
			end
		end)
	end)
end
