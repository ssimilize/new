-- The footprint trail: print after print, in the right body only, for everybody who helped, and never on a road's worth of nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Trail")
	local ID = "lost_prints"

	describe("The footprint trail", function()
		it("wanders on dry ground, another way every time", function()
			local w = World.new()
			local place, Land, seen, n = w.Tasks:Place(ID), w.h:System("Land"), {}, 0
			for seed = 1, 30 do
				local words = ""
				for i, print in Plan.make(seed, place).prints do
					expect({ seed, i, Land:Height(print.x, print.z) > 1 }).toEqual({ seed, i, true })
					words ..= math.floor(print.x / 40) .. print.size
				end
				n += if seen[words] then 0 else 1
				seen[words] = true
			end
			expect(n > 25).toBe(true)
		end)

		it("is followed print by print and pays whoever followed it", function()
			local w = World.new()
			local p, lazy = w:Join(3), w:Join(3)
			local plan = Plan.make(w:State(ID).now.seed, w.Tasks:Place(ID))
			local first = plan.prints[1]
			w:Go(p, first.x, first.z)
			w:Size(p, (first.size + 1) % 3)
			w.h:Advance(2)
			expect(w:State(ID).now.n).toBe(1) -- the wrong body
			local last = plan.prints[#plan.prints]
			w:Go(lazy, last.x + 20, last.z)
			w:Play(p, ID, 60)
			expect(w.paid.star).toBe(150) -- only one of the two
			expect({ w:State(ID).x, w:State(ID).z }).toEqual({ last.x, last.z })
		end)

		it("pays all who run along, not only who is first in the print", function()
			local w = World.new()
			local p, friend = w:Join(3), w:Join(3)
			local plan = Plan.make(w:State(ID).now.seed, w.Tasks:Place(ID))
			for _, print in plan.prints do
				w:Go(friend, print.x + 25, print.z)
				w:Go(p, print.x, print.z)
				w:Size(p, print.size)
				w.h:Advance(1)
			end
			expect(w.paid.star).toBe(300)
		end)

		it("is half as long for whoever has followed one today", function()
			local w = World.new()
			local p = w:Join(3)
			local plan = Plan.make(w:State(ID).now.seed, w.Tasks:Place(ID))
			w.h:Section(p, "Tasks").done.another = 1 -- nothing one knows: it does not count
			w.h:Section(p, "Tasks").done[ID] = t.Shared("Tasks", "Rules").day(w.h.adapters.Clock.Unix())
			w:Play(p, ID, 40)
			local state, last = w:State(ID), plan.prints[Plan.SHORT]
			expect({ state.till ~= false, state.now.n }).toEqual({ true, Plan.SHORT })
			expect({ state.x, state.z }).toEqual({ last.x, last.z })
		end)

		it("is blown away when nobody goes on", function()
			local w = World.new()
			local p = w:Join(3)
			local first = Plan.make(w:State(ID).now.seed, w.Tasks:Place(ID)).prints[1]
			w:Go(p, first.x, first.z)
			w:Size(p, first.size)
			w.h:Advance(2)
			expect(w:State(ID).now.n).toBe(2)
			w:Go(p, 9000, 9000)
			w.h:Advance(Plan.IDLE + 5)
			expect(w:State(ID).now.n).toBe(1)
			expect(w:State(ID).x).toBe(-140)
		end)
	end)
end
