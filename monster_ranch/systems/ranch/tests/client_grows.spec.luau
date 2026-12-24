--# selene: allow(unused_variable)
-- Ranch, the client: what comes with a growing family, and the weather over it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local FRAME = Yard.FRAME

	describe("Growth", function()
		it("stands there at once for who has it, and falls from the sky when it is new", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 2 })
			local growth = parts.growth
			expect(next(growth.has) == nil).toBe(true)
			Yard.inside(c, function()
				growth:Count(6, 0)
			end)
			c:Advance(0.1, FRAME)
			expect(#growth.falling).toBe(2)
			c:Advance(2, FRAME)
			expect(#growth.falling).toBe(0)
			Yard.inside(c, function()
				growth:Count(36, 9)
				growth:Count(36, 9)
			end)
			c:Advance(3, FRAME)
			local count = 0
			for _, things in growth.has do
				count += #things
			end
			expect(count).toBe(9)
			-- Everything there is, on one plot: still inside the budget.
			local partCount = 0
			for _, thing in parts.own.Folder:GetDescendants() do
				partCount += if thing:IsA("BasePart") then 1 else 0
			end
			expect(partCount <= 160).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("Sky over the ranch", function()
		it("rain fills prints and turns the socks; every coat comes and goes without a rest", function()
			local h, p, c, ranch, parts = Yard.world({ settle = 3 })
			local air = parts.air
			Yard.inside(c, function()
				air:Hour("day")
				air:Weather(false)
			end)
			c:Advance(10, 1 / 20)
			local before = Yard.count(c)
			for _, coat in
				{
					"thunder",
					"frost",
					"rainbow",
					"golden",
					"shadow",
					"candy",
					"comet",
					"aurora",
					"ember",
					"prism",
				}
			do
				Yard.inside(c, function()
					air:Weather(coat)
				end)
				c:Advance(3, 1 / 20)
				expect(air.coat).toBe(coat)
				if coat == "thunder" then
					expect(parts.small.wet).toBe(1)
					expect(math.abs(parts.own.gust) > 0.2).toBe(true)
				end
			end
			Yard.inside(c, function()
				air:Weather(false)
			end)
			c:Advance(14, 1 / 20)
			expect(parts.small.wet).toBe(0)
			expect(Yard.count(c) <= before).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
