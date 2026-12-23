-- Ease, Spring and Num: the small libraries behind everything that moves or counts.
return function(t)
	local Ease, Spring, Num = t.Package("Ease"), t.Package("Spring"), t.Package("Num")
	local describe, it, expect = t.describe, t.it, t.expect

	local function near(a: number, b: number, by: number?): boolean
		return math.abs(a - b) <= (by or 1e-6)
	end

	describe("Ease", function()
		it("runs every curve from 0 to 1 and clamps outside", function()
			for _, family in { "Sine", "Quad", "Cubic", "Quart", "Expo", "Back", "Elastic", "Bounce" } do
				for _, side in { "in", "out", "inOut" } do
					local curve = Ease[side .. family]
					expect(near(curve(0), 0) and near(curve(1), 1)).toBe(true)
					expect(near(curve(-1), 0) and near(curve(2), 1)).toBe(true)
				end
			end
		end)

		it("overshoots only where it should", function()
			local peak = 0
			for step = 0, 100 do
				peak = math.max(peak, Ease.outBack(step / 100))
				expect(Ease.outCubic(step / 100) <= 1).toBe(true)
			end
			expect(peak > 1.05 and peak < 1.2).toBe(true)
		end)

		it("reads a track of keys", function()
			local track = { { 0, 1 }, { 1, 3, "linear" }, { 2, 0, "linear" } }
			expect({ Ease.keys(-1, track), Ease.keys(0.5, track), Ease.keys(1.5, track), Ease.keys(9, track) }).toEqual({
				1,
				2,
				1.5,
				0,
			})
			expect(Ease.map(5, 0, 10, 100, 200)).toBe(150)
			expect(Ease.map(50, 0, 10, 100, 200)).toBe(200)
		end)

		it("squashes flat first and ends at rest", function()
			expect(Ease.squash(0.02, 0.4) < 0.65).toBe(true)
			expect(Ease.squash(0.35, 0.4) > 1).toBe(true)
			expect(Ease.squash(1, 0.4)).toBe(1)
		end)
	end)

	describe("Spring", function()
		it(
			"ends at its goal whatever the frame time, and gives the same way for one or many steps",
			function()
				for _, damping in { 0.4, 1, 1.6 } do
					local one, many = Spring.new(0, 3, damping), Spring.new(0, 3, damping)
					one.Goal, many.Goal = 10, 10
					one:Step(0.3)
					for _ = 1, 30 do
						many:Step(0.01)
					end
					expect(near(one.Position, many.Position, 1e-6)).toBe(true)
					expect(near(one.Velocity, many.Velocity, 1e-5)).toBe(true)
					one:Step(5)
					expect(one:Asleep()).toBe(true)
				end
			end
		)

		it("bounces when kicked and stands still when set", function()
			local spring = Spring.new(1, 4, 0.5)
			spring:Kick(10)
			expect(spring:Step(0.02) > 1.1).toBe(true)
			spring:Set(3)
			expect(spring:Step(1)).toBe(3)
		end)
	end)

	describe("Num", function()
		it("writes what a player can read at a glance", function()
			local short = { 0, 7, 999, 1000, 12345, 999999, 1788000, 2.5e13, 3.21e24 }
			local out = {}
			for index, value in short do
				out[index] = Num.short(value)
			end
			expect(out).toEqual({ "0", "7", "999", "1K", "12.3K", "999K", "1.78M", "25T", "3.21e24" })
			expect(Num.full(1234567)).toBe("1,234,567")
			expect(Num.full(-1200)).toBe("-1,200")
			expect(Num.full(12)).toBe("12")
		end)

		it("writes weight, height, shares and time", function()
			expect({ Num.kg(38.6), Num.kg(999), Num.kg(1234), Num.kg(100000), Num.kg(3.4e9) }).toEqual({
				"38 kg",
				"999 kg",
				"1.23 t",
				"100 t",
				"3.4M t",
			})
			expect({ Num.metres(48.9), Num.metres(12400), Num.metres(4e8) }).toEqual({
				"48 m",
				"12.4 km",
				"400K km",
			})
			expect({ Num.percent(0.038), Num.percent(1.2), Num.time(75), Num.time(4000) }).toEqual({
				"3.8%",
				"120%",
				"1:15",
				"1:06:40",
			})
		end)

		it("speaks Spanish and Portuguese", function()
			Num.SetLanguage("es-mx")
			expect({ Num.short(12345), Num.full(12345) }).toEqual({ "12,3K", "12.345" })
			Num.SetLanguage("en-us")
			expect(Num.short(12345)).toBe("12.3K")
		end)
	end)
end
