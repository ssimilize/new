-- Ten visits leave nothing behind, and a closed studio costs nothing worth a word.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start, FRAME = require("./lib/Client")(t)

	describe("HeroStudio client, rounds", function()
		it("ten visits leave nothing behind", function()
			local w = start({})
			w.save.first = true
			local function round(index: number)
				w.own:Open(if index % 2 == 0 then "outfit" else "sets")
				w.c:Advance(0.5, FRAME)
				if index % 2 == 0 then
					w.click("Tool_Dice", 0.3)
				end
				w.click("Close", 1)
			end
			-- Without the pool of small effects: it grows to what played at the same time, and stays.
			local function count(): number
				local pool = w.c.world.workspace:FindFirstChild("StageFx", true)
				return #w.c.playerGui:GetDescendants()
					+ #w.c.world.workspace:GetDescendants()
					- (if pool then #pool:GetDescendants() else 0)
			end
			round(1)
			round(2)
			w.c:Advance(2, FRAME)
			local before = count()
			for index = 1, 10 do
				round(index)
			end
			w.c:Advance(2, FRAME)
			expect(count() <= before + 2).toBe(true)
			local costs = w.c:Costs(2)
			for name, cost in costs do
				if string.find(name, "HeroStudio", 1, true) then
					expect(cost.average < 0.3).toBe(true)
				end
			end
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("somebody who leaves in the middle keeps what was put on", function()
			local w = start({})
			w.save.first = true
			local look = w.h:System("HeroStudio"):Code(w.p)
			w.own:Open("outfit")
			w.c:Advance(0.4, FRAME)
			w.click("Tool_Dice", 1.2)
			w.h:Leave(w.p)
			w.p = w.h:Rejoin(w.p, 60)
			local save = w.h:Section(w.p, "HeroStudio")
			expect(save.on).toBe(1)
			expect(type(w.h:System("HeroStudio"):Code(w.p))).toBe("string")
			expect(#look > 0).toBe(true)
		end)
	end)
end
