-- The way and the walk (home/TOGETHER.md 3). The times land by land: lune run systems/walk/preview/times
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands = t.Content("Lands")
	local Line, Walk = t.Shared("Walk", "Line"), t.Shared("Walk", "Walk")
	local function flat()
		return 5
	end
	local function hilly(x, z)
		return 12 * math.sin(x / 70) + 9 * math.cos(z / 55)
	end

	local function each(fn)
		for _, bed in Lands.BEDS do
			for _, site in Lands.SITES do
				fn(site.id .. ">" .. bed.id, bed, site)
			end
		end
	end

	describe("The line", function()
		it("leads from every ranch to every bed and back, as long both ways", function()
			each(function(path, bed, site)
				local way = Line.of(path)
				local x, z = Line.smooth(way, 0)
				expect(math.abs(x - site.x) + math.abs(z - site.z) < 0.01).toBe(true)
				x, z = Line.smooth(way, way.length)
				expect(math.abs(x - bed.x) + math.abs(z - bed.z) < 0.01).toBe(true)
				local back = Line.of(bed.id .. ">" .. site.id)
				expect(math.abs(back.length - way.length) < 0.01).toBe(true)
			end)
			expect(Line.of("s1>s1")).toBe(nil)
			expect(Line.of("s1>nowhere")).toBe(nil)
		end)

		it("takes from forty seconds to six minutes", function()
			local times = {}
			each(function(path, bed)
				local s = Walk.till(Walk.row(path, 0))
				local row = times[bed.land] or { math.huge, 0 }
				times[bed.land] = { math.min(row[1], s), math.max(row[2], s) }
			end)
			for _, row in times do
				expect(row[1] >= 30).toBe(true)
				expect(row[2] <= 360).toBe(true)
			end
		end)

		it("goes round the ranches of Toon and past those who sleep", function()
			local least = 2 * 52 - 3 -- two of them side by side; round a corner their fur may touch
			each(function(path, bed, site)
				local way = Line.of(path)
				for s = 100, way.length - 160, 20 do
					local x, z = Line.smooth(way, s)
					for _, list in { Lands.SITES, Lands.BEDS } do
						for _, other in list do
							if other ~= bed and other ~= site then
								local d = math.max(math.abs(x - other.x), math.abs(z - other.z))
								if d < least then
									error(string.format("%s passes %s at %d studs", path, other.id, d))
								end
							end
						end
					end
				end
			end)
		end)
	end)

	describe("The walk", function()
		it("never jumps, however the pace changes, and ends in the bed looking out", function()
			local row = Walk.row("s20>b_foil_1", 1000)
			Walk.pace(row, 1040, Walk.HUM)
			Walk.pace(row, 1070, 0)
			Walk.pace(row, 1095, Walk.PACE)
			expect(#row.set).toBe(4)
			local till = Walk.till(row)
			local last = Walk.pose(row, 1000, hilly)
			local most, turned = 0, 0
			for now = 1000.1, till + 1, 0.1 do
				local pose = Walk.pose(row, now, hilly)
				most = math.max(most, (pose.Position - last.Position).Magnitude)
				turned = math.max(turned, math.acos(math.clamp(pose.LookVector:Dot(last.LookVector), -1, 1)))
				last = pose
			end
			expect(most < 2.6).toBe(true)
			expect(math.deg(turned) < 24).toBe(true)
			local bed = Line.place("b_foil_1")
			expect(Walk.when(row, till + 0.1).act).toBe("done")
			expect(math.abs(last.X - bed.x) + math.abs(last.Z - bed.z) < 0.01).toBe(true)
			local out = Line.out(bed)
			expect(last.LookVector.X * -math.sin(out) + last.LookVector.Z * -math.cos(out) > 0.999).toBe(true)
		end)

		it("stands while he stands, and says so", function()
			local row = Walk.row("s1>b_fluff_1", 0)
			Walk.pace(row, 30, 0)
			expect(Walk.till(row)).toBe(nil)
			local a, b = Walk.pose(row, 40, flat), Walk.pose(row, 400, flat)
			expect((a.Position - b.Position).Magnitude < 1e-6).toBe(true)
			Walk.pace(row, 400, Walk.PACE)
			expect(Walk.till(row) > 400).toBe(true)
		end)

		it("puts each foot down and leaves it there, three of them always on the ground", function()
			local row = Walk.row("s1>b_fluff_1", 0)
			local before
			for now = 20, 60, 0.05 do
				local feet, air = Walk.feet(row, now, hilly), 0
				for i, foot in feet do
					if foot[4] > 1e-3 then
						air += 1
					end
					if before and before[i][4] == 0 and foot[4] == 0 then
						expect(math.abs(foot[1] - before[i][1]) + math.abs(foot[3] - before[i][3]) < 1e-6).toBe(
							true
						)
					end
					local deck = Walk.pose(row, now, hilly).Position
					local far = math.sqrt((foot[1] - deck.X) ^ 2 + (foot[3] - deck.Z) ^ 2)
					expect(far < 80).toBe(true) -- under him, not left behind
				end
				expect(air <= 1).toBe(true)
				before = feet
			end
		end)

		it("throws whoever touches his tail onto his back, in every size he can carry", function()
			local Motion = t.Shared("Mount", "Motion")
			local Vector3, CFrame = t.Roblox.Vector3, t.Roblox.CFrame
			local function sea()
				return 0
			end
			local row = Walk.row("s3>b_jelly_1", 0)
			local now = Walk.RISE + 20
			for size = 0, 2 do
				local deck = Walk.deck(row, now, sea)
				-- The tip of his tail, where he drags it; and a little beside it.
				for _, side in { -9, 0, 9 } do
					local from = deck * CFrame.new(side, 0, -138)
					local to = Walk.deck(row, now + Walk.FLY, sea) * CFrame.new(0, 0, Walk.LAND)
					local me = Motion.new(from.X, 0, from.Z, 0, size)
					local vy, vx, vz = Walk.toss(size, to.X - from.X, to.Z - from.Z, Walk.DECK)
					Motion.fling(me, vy, vx, vz)
					local t_, landed = 0, false
					while t_ < 4 and not landed do
						t_ += 1 / 60
						local at = Walk.deck(row, now + t_, sea)
						Motion.step(me, { x = 0, z = 0 }, 1 / 60, {
							ground = function(x, z, feet)
								local p = at:PointToObjectSpace(Vector3.new(x, at.Y, z))
								return if Walk.back(p.X, p.Z) and (feet or 0) > Walk.DECK - 3
									then Walk.DECK
									else 0
							end,
							floor = function()
								return nil
							end,
							push = function(x, z)
								return x, z, nil, 0
							end,
							roof = function()
								return math.huge
							end,
						})
						landed = not me.air
					end
					local p = Walk.deck(row, now + t_, sea):PointToObjectSpace(Vector3.new(me.x, me.y, me.z))
					if math.abs(p.Y) > 1 or not Walk.back(p.X * 1.15, p.Z * 1.15) then
						error(string.format("size %d: %.0f %.0f %.0f after %.2f s", size, p.X, p.Y, p.Z, t_))
					end
				end
			end
		end)
	end)
end
