-- The hat thief: solved by the hat or by the head, in every order that can lie there, only by kittens, and nobody is kept.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")
	local Plan = t.Shared("Tasks", "Kinds.Hat")
	local ID = "hat_den"

	local function inside(lights: number)
		local w = World.new()
		local p, place = w:Join(lights), w.Tasks:Place(ID)
		w:Go(p, place.x, place.z)
		w:Size(p, 0)
		w.h:Call(p, "Tasks.Begin", { task = ID })
		return w, p
	end

	describe("The hat thief", function()
		it("begins with a hat that is too large, and never with one that fits", function()
			for seed = 1, 60 do
				local plan = Plan.make(seed)
				expect({ #plan.rounds, #plan.lost, plan.rounds[1].hat, plan.rounds[1].head }).toEqual({
					3,
					4,
					1,
					0,
				})
				local seen = {}
				for _, round in plan.rounds do
					expect(round.hat ~= round.head).toBe(true)
					expect(seen[round.recipe]).toBeNil()
					seen[round.recipe] = true
				end
			end
		end)

		it("is done without a light of one's own, and she stands in the sun again", function()
			local w, p = inside(0)
			expect(w.where[p].y).toBe(Config.UNDER)
			w:Play(p, ID, 40)
			expect(w.paid.star).toBe(100)
			expect(w.where[p].y > -20).toBe(true)
			expect(w:State(ID).till ~= false).toBe(true)
		end)

		it("takes a larger head as well as a smaller hat", function()
			local w, p = inside(1)
			local now = w:State(ID).now
			w.h:Call(p, "Big.Size", { key = now.head, size = 1 })
			w.h:Advance(0.4)
			expect(w:State(ID).now.fit ~= false).toBe(true)
			w.h:Advance(Plan.SPOON + 0.4)
			expect({ w:State(ID).now.round, w:State(ID).now.fit }).toEqual({ 2, false })
		end)

		it("lets no horse in, and nobody outside may touch its hat", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w:Size(p, 1)
			expect(w.h:Call(p, "Tasks.Begin", { task = ID }).fit).toBe("big")
			w.h:Advance(1)
			w.h:Reject(p, "Big.Size", { key = w:State(ID).now.hat, size = 0 })
			w.h:Advance(3)
			expect({ w:State(ID).now.fit, w.paid.star }).toEqual({ false, 0 })
		end)

		it("keeps nobody, and whoever leaves finds it as it was", function()
			local w, p = inside(1)
			w.h:Call(p, "Big.Size", { key = w:State(ID).now.hat, size = 0 })
			w.h:Advance(Plan.SPOON + 1)
			expect(w:State(ID).now.round).toBe(2)
			w.h:Call(p, "Tasks.Leave")
			w.h:Advance(0.4)
			expect({ w:State(ID).now.round, w.h:Session(p, "Tasks").now }).toEqual({ 1, false })
			expect(w.where[p].y > -20).toBe(true)
			w.h:Advance(1)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			w.h:Advance(Config.LOST + 2)
			expect({ w.h:Session(p, "Tasks").now, w.where[p].y > -20, w.paid.star }).toEqual({
				false,
				true,
				0,
			})
		end)
	end)
end
