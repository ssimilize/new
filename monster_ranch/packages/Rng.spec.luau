-- Rng: the same seed gives the same run, and the numbers are fair.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rng = t.Package("Rng")

	describe("Rng", function()
		it("is deterministic for a seed", function()
			local a, b = Rng.new(42), Rng.new(42)
			for _ = 1, 50 do
				expect(a:Next()).toBe(b:Next())
			end
		end)
		it("stays in range and is roughly uniform", function()
			local r = Rng.new(7)
			local buckets = { 0, 0, 0, 0 }
			for _ = 1, 8000 do
				local v = r:Next()
				expect(v >= 0 and v < 1).toBe(true)
				local i = r:Int(1, 4)
				buckets[i] += 1
			end
			for _, n in buckets do
				expect(n).toBeGreaterThan(1800)
				expect(n).toBeLessThan(2200)
			end
		end)
		it("respects weights", function()
			local r = Rng.new(99)
			local hits = { 0, 0, 0 }
			for _ = 1, 10000 do
				local i = r:Weighted({ 75, 22, 3 })
				hits[i] += 1
			end
			expect(hits[1]).toBeGreaterThan(7200)
			expect(hits[3]).toBeGreaterThan(200)
			expect(hits[3]).toBeLessThan(420)
		end)
		it("hashes strings stably", function()
			expect(Rng.hash("meadow|1")).toBe(Rng.hash("meadow|1"))
			expect(Rng.hash("a") ~= Rng.hash("b")).toBe(true)
		end)
	end)
end
