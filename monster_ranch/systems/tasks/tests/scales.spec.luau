-- Honest scales: every sum can be laid, whoever stands on them weighs, and level for a moment is not enough.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Fit = t.Shared("Tasks", "Fit")
	local Plan = t.Shared("Tasks", "Kinds.Scales")
	local Config = t.Shared("Tasks", "Config")
	local ID = "snail_scale"

	describe("Honest scales", function()
		it("never begin level, and always can be", function()
			local birds, wants = 0, {}
			for seed = 1, 200 do
				local plan, sizes = Plan.make(seed), {}
				for n, row in plan.things do
					sizes[n] = row.natural
				end
				expect(Plan.weigh(sizes) ~= plan.want).toBe(true)
				expect(plan.want >= 2 and plan.want <= 5).toBe(true)
				birds += if plan.bird then 1 else 0
				wants[plan.want] = true
			end
			expect(birds > 50 and birds < 120).toBe(true)
			expect(wants).toEqual({ [2] = true, [3] = true, [4] = true, [5] = true })
		end)

		it("are solved by sliding, with three lights", function()
			for _ = 1, 4 do
				local w = World.new()
				local p, place = w:Join(3), w.Tasks:Place(ID)
				w:Go(p, Fit.out(place, 0, 24))
				w:Play(p, ID, 40)
				expect(w.paid.star).toBe(60)
				-- what lay in the weights is hers again before the feast is over, and it still lies level
				w.h:Advance(Config.HOME + 0.6)
				expect(w:State(ID).till ~= false).toBe(true)
				expect(w.Big:Free(p)).toBe(3)
			end
		end)

		it("feel whoever stands on them", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, Fit.out(place, 20, 0))
			w.h:Advance(1)
			local before = w:State(ID).now.right
			w:Size(p, 1)
			w.h:Advance(1)
			expect(w:State(ID).now.right).toBe(before + 1)
			w:Go(p, Fit.out(place, -20, 0))
			w.h:Advance(1)
			expect(w:State(ID).now.right).toBe(before)
		end)
	end)
end
