-- The herd crossing: it comes along with one size, runs from two, and can always be brought home with three lights.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Herd")
	local ID = "goose_crossing"

	local function run(plan, at, size, x, z)
		local mood
		for i = 1, 20 do
			mood = Plan.step(plan, at, { { x = x, z = z, size = size } }, i * 0.2, 0.2)
		end
		return mood
	end

	describe("The herd crossing", function()
		it("follows one size bigger, flees from two, and does not care for the rest", function()
			local place = World.new().Tasks:Place(ID)
			for seed = 1, 20 do
				local plan = Plan.make(seed, place)
				local at = { x = 0, z = 0, r = 0, till = 0 }
				expect(run(plan, at, plan.size, 20, 0)).toBe("graze")
				expect(at.x).toBe(0)
				expect(run(plan, at, plan.size + 1, 36, 0)).toBe("follow")
				expect(at.x > 5).toBe(true)
				local before = at.x
				run(plan, at, plan.size + 2, at.x + 30, 0)
				expect(at.x < before - 5).toBe(true)
			end
		end)

		it("walks into the pen by itself behind somebody who stops in it", function()
			local place = World.new().Tasks:Place(ID)
			for seed = 1, 20 do
				local plan = Plan.make(seed, place)
				local at = { x = plan.pen.x + 60, z = plan.pen.z, r = 0, till = 0 }
				local lead = { x = plan.pen.x + 25, z = plan.pen.z, size = plan.size + 1 }
				for step = 1, 100 do
					lead.x = math.max(plan.pen.x, lead.x - 1)
					Plan.step(plan, at, { lead }, step * 0.2, 0.2)
				end
				expect(Plan.home(plan, at)).toBe(true)
			end
		end)

		it("is led home and pays", function()
			for _, id in { ID, "rug_herd", "gummy_herd" } do
				local w = World.new()
				local p, place = w:Join(3), w.Tasks:Place(id)
				w:Go(p, place.x, place.z)
				w:Play(p, id, 150)
				expect({ w.paid.star, w.paid.memories.herd }).toEqual({ 150, 1 })
			end
		end)

		it("comes back to its meadow when somebody chases it away", function()
			local w = World.new()
			local p, place = w:Join(8), w.Tasks:Place(ID)
			w:Size(p, 3)
			local far = 0
			for _ = 1, 400 do
				local now = w:State(ID).now
				local dx, dz = now.x - place.x, now.z - place.z
				far = math.max(far, math.sqrt(dx * dx + dz * dz))
				w:Go(p, now.x - 30, now.z - 5)
				w.h:Advance(0.2)
			end
			expect(far < 430).toBe(true)
		end)
	end)
end
