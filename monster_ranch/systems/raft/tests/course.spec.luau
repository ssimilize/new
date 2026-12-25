-- The way round the lagoon: the same on both sides, never a jump, never into anything.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Course, Config = t.Shared("Raft", "Course"), t.Shared("Raft", "Config")

	local function wrap(a)
		return (a + math.pi) % (2 * math.pi) - math.pi
	end

	describe("raft course", function()
		it("goes there and back in about twelve minutes, and touches nothing", function()
			local s = Course.start(0.3, 1, 0)
			local turns, last, worst, low, high = {}, s.way, math.huge, 1, 0
			while s.t < 3600 do
				Course.step(s, 0)
				worst = math.min(worst, Course.room(s))
				local share = Course.share(s.x, s.z)
				low, high = math.min(low, share), math.max(high, share)
				if s.way ~= last then
					last = s.way
					table.insert(turns, s.t)
				end
			end
			expect(worst > -0.5).toBe(true)
			expect(low < 0.06 and high > 0.94).toBe(true)
			local round = turns[4] - turns[2]
			expect(round > 11 * 60 and round < 15 * 60).toBe(true)
		end)

		it("whatever weighs and pulls: no jump, no wall, and home to the lane when they are gone", function()
			local rng = t.Package("Rng").new(7)
			for _ = 1, 6 do
				local s, worst = Course.start(rng:Float(0, 1), 1, 0), math.huge
				for n = 1, 4 * 900 do
					if n % 60 == 0 then
						s.side, s.sail = rng:Float(-1, 1), Config.SAIL[rng:Int(1, 4)]
					end
					local x, z, r = s.x, s.z, s.r
					Course.step(s, 0)
					worst = math.min(worst, Course.room(s))
					local far = math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2)
					expect(far < (Config.FAST * 3.2 + 2) * Config.STEP * 1.3).toBe(true)
					expect(math.abs(wrap(s.r - r)) < 0.04).toBe(true)
				end
				expect(worst > -3).toBe(true)
				s.side, s.sail = 0, 1
				for _ = 1, 4 * 240 do
					Course.step(s, 0)
				end
				expect(math.abs(math.sqrt(s.x ^ 2 + s.z ^ 2) - Config.LANE.r) < 26).toBe(true)
			end
		end)

		it("two who learn of it late and in another order still agree to a hair", function()
			local server, phone = Course.new(), Course.new()
			local rows = { Course.start(0.2, 1, 100) }
			server:Set(rows)
			phone:Set(rows)
			local rng, now, most, step = t.Package("Rng").new(3), 100, 0, 0
			local px, pz = server:At(100)
			for _ = 1, 40 do
				local at = server:State(now + Config.LEAD)
				local row = table.clone(at)
				row.side, row.sail = rng:Float(-1, 1), Config.SAIL[rng:Int(1, 4)]
				rows = { rows[#rows - 1] or rows[1], rows[#rows], row }
				server:Set(rows)
				for frame = 1, 5 * 30 do
					now += 1 / 30
					if frame == 9 then -- 0.3 s on its way
						phone:Set(rows)
					end
					local x, z, r = server:At(now)
					local a, b, c = phone:At(now)
					most = math.max(most, math.sqrt((x - a) ^ 2 + (z - b) ^ 2), math.abs(wrap(r - c)) * 60)
					step = math.max(step, math.sqrt((x - px) ^ 2 + (z - pz) ^ 2))
					px, pz = x, z
				end
			end
			expect(most < 0.01).toBe(true)
			expect(step < 8 / 30).toBe(true)
		end)

		it("who joins later counts the same way from the rows alone", function()
			local a, b = Course.new(), Course.new()
			local row = Course.start(0.5, -1, 0)
			a:Set({ row })
			for n = 1, 200 do
				a:At(n)
			end
			b:Set({ table.clone(row) })
			local x, z = a:At(333.3)
			local u, v = b:At(333.3)
			expect(math.abs(x - u) + math.abs(z - v) < 1e-9).toBe(true)
		end)

		it("in the dry hour he lies still", function()
			local track = Course.new(function(at)
				return math.clamp((at - 20) / 30, 0, 1)
			end)
			track:Set({ Course.start(0.5, 1, 0) })
			local x, z = track:At(80)
			local u, v = track:At(140)
			expect(math.abs(x - u) + math.abs(z - v) < 0.05).toBe(true)
		end)

		-- The longest time without headway in half an hour: five studs in five seconds is headway.
		local function still(side: number, share: number): number
			local row = Course.start(share, 1, 0)
			row.side = side
			local x, z, stands, most = row.x, row.z, 0, 0
			for _ = 1, 360 do
				for _ = 1, 5 / Config.STEP do
					Course.step(row, 0)
				end
				local far = math.sqrt((row.x - x) ^ 2 + (row.z - z) ^ 2)
				x, z = row.x, row.z
				stands = if far < 5 then stands + 5 else 0
				most = math.max(most, stands)
			end
			return most
		end

		it(
			"a heavy one who never leaves her side holds him up no longer than his own turn at the end takes",
			function()
				local own = still(0, 0.3)
				expect(own <= 90).toBe(true)
				for _, side in { 1, -1, 0.5, -0.5 } do
					for _, share in { 0.1, 0.3, 0.6, 0.9 } do
						local most = still(side, share)
						if most > own + 10 then
							error(
								string.format(
									"helm %.1f from %.1f: he stood still for %d s, alone %d",
									side,
									share,
									most,
									own
								)
							)
						end
					end
				end
			end
		)

		it("and she does draw him to her side, where there is room", function()
			local function widest(side: number): (number, number)
				local s, low, high = Course.start(0.02, 1, 0), math.huge, 0
				s.side = side
				while s.way == 1 do
					Course.step(s, 0)
					local far = math.sqrt(s.x ^ 2 + s.z ^ 2)
					low, high = math.min(low, far), math.max(high, far)
				end
				return low, high
			end
			local low, high = widest(0)
			local _, out = widest(1)
			local into = widest(-1)
			expect(out > high + 8).toBe(true)
			expect(into < low - 4).toBe(true)
		end)

		it("nothing of his body comes near an islet, whoever weighs where", function()
			local Body = t.Shared("Raft", "Body")
			for _, side in { 0, 1, -1 } do
				local s, least = Course.start(0.3, 1, 0), math.huge
				s.side = side
				for n = 1, 4 * 1500 do
					Course.step(s, 0)
					if n % 4 == 0 then
						local c, si = math.cos(-s.r), math.sin(-s.r)
						for _, at in Config.PLACES do
							for a = 0, 11 do
								local x = at[1] + math.cos(a / 6 * math.pi) * 12 - s.x
								local z = at[2] + math.sin(a / 6 * math.pi) * 12 - s.z
								least = math.min(least, Body.out(x * c + z * si, z * c - x * si))
							end
						end
					end
				end
				if least < 3 then
					error(string.format("helm %d: %.1f studs from an islet", side, least))
				end
			end
		end)
	end)
end
