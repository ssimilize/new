-- The rope that hangs where a story has ended: it swings, it carries further whoever pumps, and it throws.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Swing = t.Shared("Story", "Swing")
	local Config = t.Shared("Story", "Config")

	local function run(swing: any, seconds: number, wish: (any) -> number): number
		local most = 0
		for _ = 1, seconds * 60 do
			swing:Step(1 / 60, wish(swing), 0)
			most = math.max(most, swing:Lean())
		end
		return most
	end

	describe("A rope to swing on", function()
		it("never grows longer, and calms down by itself", function()
			local swing = Swing.new(80)
			swing:Set(20, -76, 0, 40, 0, 10)
			for _ = 1, 600 do
				swing:Step(1 / 60, 0, 0)
				local long = math.sqrt(swing.x ^ 2 + swing.y ^ 2 + swing.z ^ 2)
				expect(math.abs(long - 80) < 0.01).toBe(true)
			end
			local early = Swing.new(80)
			early:Set(0, -80, 0, 60, 0, 0)
			local first = run(early, 5, function()
				return 0
			end)
			run(early, 40, function()
				return 0
			end)
			expect(run(early, 5, function()
				return 0
			end) < first * 0.6).toBe(true)
		end)

		it("goes higher with a thumb in time, but never over the top", function()
			local swing = Swing.new(80)
			swing:Set(0, -80, 0, 30, 0, 0)
			local low = swing:Lean()
			local high = run(swing, 25, function(s)
				return if s.vx > 0 then 1 else -1
			end)
			expect(high > low + 40).toBe(true)
			expect(high <= 68.01).toBe(true)
		end)

		it("is the same at any frame rate", function()
			local a, b = Swing.new(80), Swing.new(80)
			a:Set(0, -80, 0, 50, 0, 0)
			b:Set(0, -80, 0, 50, 0, 0)
			for _ = 1, 120 do
				a:Step(1 / 60, 0.5, 0)
			end
			for _ = 1, 30 do
				b:Step(1 / 15, 0.5, 0)
			end
			expect(math.abs(a.x - b.x) < 0.5).toBe(true)
		end)

		it("lets go upwards, and never too fast for the server", function()
			local swing = Swing.new(100)
			swing:Set(0, -100, 0, 130, 0, 0)
			run(swing, 0.3, function()
				return 1
			end)
			local vx, vy, vz = swing:Off()
			expect(vy > 26).toBe(true)
			expect(math.sqrt(vx * vx + vz * vz) < 150).toBe(true)
		end)

		it("hangs clear of the ground in both lands", function()
			for _, land in { "toon", "plush" } do
				local row = Config.SWINGS[land]
				expect(row.up - row.long >= 12).toBe(true)
			end
		end)
	end)
end
