-- Twenty people round one hill share the time of a frame (src/client/Turns): I always have my turn, the nearest too, and nobody waits for ever.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function bench(count: number, cost: number)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, clients = { "hero" } })
		local Turns = c:require(c.systems.Hero.Turns)
		local b: any = { now = 0, walkers = {}, most = 0 }
		b.turns = Turns.new(function()
			return b.now
		end)
		for i = 0, count do
			local walker: any =
				{ Hero = { Own = i == 0 }, _far = i, wait = 0, steps = 0, longest = 0, late = 0, seen = 0 }
			function walker:Due()
				return self.wait <= 1
			end
			b.walkers["p" .. i] = walker
		end
		function b.frame(dt: number?, quality: number?)
			local spent = b.now
			b.turns:Step(dt or 1 / 60, b.walkers, quality or 2, function(walker, may)
				walker.seen += 1
				walker.late += 1
				if may then
					walker.steps += 1
					walker.longest = math.max(walker.longest, walker.late)
					walker.late = 0
					b.now += cost
				end
			end)
			b.most = math.max(b.most, b.now - spent)
		end
		return b
	end

	describe("Hero: turns", function()
		it("steps me and the two nearest in every frame, the others in turn within the purse", function()
			local b = bench(20, 0.00025)
			for _ = 1, 120 do
				b.frame()
			end
			expect(b.walkers.p0.steps).toBe(120)
			expect(b.walkers.p1.steps).toBe(120)
			expect(b.walkers.p2.steps).toBe(120)
			for i = 3, 20 do
				local walker = b.walkers["p" .. i]
				expect(walker.seen).toBe(120) -- whoever waits is still carried along
				assert(walker.longest <= 6, i .. " waits for " .. walker.longest .. " frames")
				assert(walker.steps >= 20, i .. " has had " .. walker.steps .. " turns")
			end
			-- Twenty-one full steps were 5.2 ms.
			assert(b.most < 0.0021, "a frame of " .. b.most * 1000 .. " ms")
			expect(b.turns.Full + b.turns.Waited).toBe(20)
		end)

		it("gives everybody a turn however dear one is, and all of them when there is time", function()
			local b = bench(6, 0.01)
			for _ = 1, 40 do
				b.frame(1 / 20, 1)
			end
			for i = 3, 6 do
				assert(b.walkers["p" .. i].longest <= 4, i .. " waits for ever")
			end
			local slow = bench(20, 0.002)
			for _ = 1, 60 do
				slow.frame(1 / 30, 1)
			end
			for i = 3, 20 do
				local longest = slow.walkers["p" .. i].longest
				assert(longest <= 6, i .. " waits for " .. longest .. " frames on a weak phone")
			end
			expect(slow.turns.Full).toBe(5)
			local few = bench(5, 0.0001)
			for _ = 1, 10 do
				few.frame()
			end
			for i = 0, 5 do
				expect(few.walkers["p" .. i].steps).toBe(10)
			end
		end)

		it("knows at once who has left and who has come", function()
			local b = bench(4, 0.0001)
			b.frame()
			local gone = b.walkers.p3
			b.walkers.p3 = nil
			b.walkers.new = b.walkers.p4
			b.walkers.p4 = gone
			b.walkers.new.name = "new"
			b.walkers.p4 = nil
			b.frame()
			expect(gone.steps).toBe(1)
			b.walkers.p9 = {
				Hero = {},
				steps = 0,
				longest = 0,
				late = 0,
				seen = 0,
				Due = function()
					return true
				end,
			}
			b.walkers.p2 = nil
			b.turns:Fresh()
			b.frame()
			expect(b.walkers.p9.steps).toBe(1)
		end)
	end)
end
