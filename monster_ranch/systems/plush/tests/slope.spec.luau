-- The game is over: the quilt as a slope, as numbers.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Slope = t.Shared("Plush", "Config"), t.Shared("Plush", "Slope")
	local SLOPE, SEEK = Config.SLOPE, Config.SEEK

	local function run(size, from, hops)
		return { began = 0, size = size, from = from, lane = 3, kind = 1, hops = hops or {} }
	end

	describe("The great slope", function()
		it("stands for three minutes in the round of the week, and never in a small one", function()
			local week, small = { kind = "week", began = 0 }, { kind = "small", began = 0 }
			local laugh, long = SEEK.rounds.week[1], SEEK.rounds.week[2]
			expect(long).toBe(180)
			expect(Slope.up(nil, 0)).toBe(0)
			expect(Slope.up(week, laugh - 1)).toBe(0)
			expect(Slope.up(week, laugh + SLOPE.rises)).toBe(1)
			expect(Slope.up(week, laugh + long / 2)).toBe(1)
			expect(Slope.up(week, laugh + long + 1)).toBe(0)
			for now = 0, 120 do
				expect(Slope.up(small, now)).toBe(0)
			end
			expect(Slope.open(week, laugh + 1)).toBe(false)
			expect(Slope.open(week, laugh + 60)).toBe(true)
			expect(Slope.open(week, laugh + long - SLOPE.last + 1)).toBe(false)
		end)

		it("lies over the whole land and goes only down, but for its seams", function()
			-- The ground under it, as labs/plush/slope prints it.
			local ground = {
				[-360] = 78,
				[0] = 78,
				[80] = 51,
				[300] = 45,
				[440] = 16,
				[580] = 30,
				[660] = 23,
				[740] = 11,
			}
			for x, floor in ground do
				expect(Slope.line(x) > floor + 1.5).toBe(true)
			end
			local plain = 0
			for x = SLOPE.top.x, SLOPE.foot.x, 4 do
				plain += if Slope.line(x + 4) < Slope.line(x) then 1 else 0
			end
			expect(plain > 200).toBe(true)
			local land = {
				Floor = function()
					return 20
				end,
			}
			local wx, wz = Config.at(0, 0)
			local top, under = Slope.over(1, wx, wz, land)
			expect(math.abs(top - Slope.line(0)) < 0.01 and under < top).toBe(true)
			local half, none = Slope.over(0.5, wx, wz, land)
			expect(half > 20 and half < top and none == nil).toBe(true) -- on its way up it takes everybody along
			expect((Slope.over(1, wx, wz + SLOPE.wide, land))).toBe(nil)
		end)

		it(
			"pulls up, turns round in her lap and goes down without a jerk; everybody is down before it falls",
			function()
				for size = 0, 2 do
					local last = 0
					for _, from in { SLOPE.top.x + 5, 0, SLOPE.foot.x } do
						local one = run(size, from, { k1 = true, k4 = true })
						local pulled, all = Slope.long(one)
						expect(all < SLOPE.last - SLOPE.falls).toBe(true)
						local bx, by, bh, bt = Slope.at(one, 0)
						expect(math.abs(bx - from) < 0.01 and bt == 0).toBe(true)
						for i = 1, math.floor(all * 60) do
							local x, y, hop, turn = Slope.at(one, i / 60)
							local studs = math.sqrt((x - bx) ^ 2 + (y + hop - by - bh) ^ 2) * 60
							expect(studs < 340 and math.abs(turn - bt) < 0.05).toBe(true)
							if i / 60 > pulled + SLOPE.sits then
								expect(x >= bx).toBe(true)
							end
							bx, by, bh, bt = x, y, hop, turn
						end
						local x, y, hop, turn = Slope.at(one, all)
						expect(math.abs(x - SLOPE.foot.x) < 0.5 and hop == 0 and turn == 1).toBe(true)
						expect(math.abs(y - SLOPE.foot.up) < 0.5).toBe(true)
						last = all
					end
					expect(last > 12).toBe(true)
				end
			end
		)

		it("is a question of size: the heavy one is faster, the small one flies higher", function()
			local long, high = math.huge, math.huge
			for size = 0, 2 do
				local one = run(size, SLOPE.top.x, { k3 = true })
				local pulled, all = Slope.long(one)
				expect(all < long).toBe(true)
				local middle = pulled + SLOPE.sits + Slope.crest(size, 3) + SLOPE.high.seconds[size + 1] / 2
				local _, _, hop = Slope.at(one, middle)
				expect(hop < high and hop > SLOPE.low.studs[size + 1] * 1.5).toBe(true)
				long, high = all, hop
			end
		end)

		it(
			"throws high whoever taps just before a seam; she is down again before the next, and holding on to it wins nothing",
			function()
				for size = 0, 2 do
					local one = run(size, 100)
					local pulled = Slope.long(one)
					local start, hits = pulled + SLOPE.sits, 0
					for n = 1, #SLOPE.seams do
						local crest = start + Slope.crest(size, n)
						expect(Slope.tap(one, crest - 0.15)).toBe(n)
						expect(Slope.tap(one, crest - 0.6)).toBe(nil)
						expect(Slope.tap(one, crest + 0.2)).toBe(nil)
						if n > 1 then
							local gap = Slope.crest(size, n) - Slope.crest(size, n - 1)
							expect(gap > SLOPE.high.seconds[size + 1]).toBe(true)
						end
					end
					-- Whoever mashes hits some of them, but not by magic: the window is a third of the way at most.
					for i = 0, 400 do
						hits += if Slope.tap(one, start + i * 0.05) then 1 else 0
					end
					expect(hits / 401 < 0.34).toBe(true)
				end
			end
		)

		it("gives everybody a track of her own as long as there is one", function()
			local runs, seen = {}, {}
			for i = 1, #SLOPE.lanes do
				local lane = Slope.lane(2, runs)
				expect(seen[lane]).toBe(nil)
				seen[lane] = true
				runs[i] = run(0, 0)
				runs[i].lane = lane
			end
			expect(Slope.lane(-26, {})).toBe(1)
		end)
	end)
end
