-- The dash: the sack that runs. Where it is by the clock, what gets something out of it, and that it gets away from who only stands there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Dash")
	local ID = "runaway_sack"

	describe("The dash", function()
		it("runs another way every time, on dry ground, never twice to the same body", function()
			local w = World.new()
			local place, Land, seen, n = w.Tasks:Place(ID), w.h:System("Land"), {}, 0
			for seed = 1, 40 do
				local words, last = "", nil
				for i, stop in Plan.make(seed, place).stops do
					expect({ seed, i, Land:Height(stop.x, stop.z) > 1, stop.size ~= last }).toEqual({
						seed,
						i,
						true,
						true,
					})
					last = stop.size
					words ..= math.floor(stop.x / 40) .. stop.size
				end
				n += if seen[words] then 0 else 1
				seen[words] = true
			end
			expect(n > 35).toBe(true)
		end)

		it("is by the clock where everybody sees it", function()
			local plan = { stops = { { x = 100, z = 0, size = 1 } } }
			local now = { n = 1, at = 10, x = 0, z = 0 }
			local x, _, runs = Plan.where(now, plan, 11)
			expect({ x, runs }).toEqual({ Plan.SPEED, true })
			x, _, runs = Plan.where(now, plan, 99)
			expect({ x, runs }).toEqual({ 100, false })
			expect(Plan.arrives(now, plan)).toBe(12)
		end)

		it("waits until somebody comes, loses four things to the right bodies, and pays", function()
			local w = World.new()
			local p, lazy = w:Join(3), w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(lazy, place.x + 120, place.z)
			w.h:Advance(5)
			expect(w:State(ID).now.n).toBe(0)
			local seconds = w:Play(p, ID, 90)
			expect(w:State(ID).now.left).toBe(0)
			expect(seconds > 4).toBe(true)
			expect(w.paid.star).toBe(120)
		end)

		it("laughs at the wrong body, and gets away from it", function()
			local w = World.new()
			local p = w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w:Size(p, 1)
			w.h:Advance(0.5)
			local now = w:State(ID).now
			local plan = Plan.make(now.seed, place)
			w:Size(p, 0) -- the first stop wants a horse
			w:Go(p, plan.stops[1].x, plan.stops[1].z)
			w.h:Advance(6)
			expect({ now.n, now.left }).toEqual({ 1, Plan.THINGS })
			expect(w.h:LastEvent(p, "Tasks.Oops") ~= nil).toBe(true)
			w.h:Advance(Plan.STAY + 4)
			expect(now.n).toBe(2)
			w.h:Advance(Plan.STAY * Plan.STOPS + 40)
			expect(w:State(ID).now.n).toBe(0) -- a full sack at its old place
			expect(w.paid.star).toBe(0)
		end)

		it("goes home when nobody is after it any more", function()
			local w = World.new()
			local p = w:Join(3)
			local place = w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w.h:Advance(1)
			expect(w:State(ID).now.n).toBe(1)
			w:Go(p, 9000, 9000)
			w.h:Advance(1)
			expect(w:State(ID).now.n).toBe(0)
			expect(w:State(ID).x).toBe(place.x)
		end)
	end)
end
