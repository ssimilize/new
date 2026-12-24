-- Through the keyhole: solved by whoever thinks small, and no way around the door.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Fit = t.Shared("Tasks", "Fit")
	local Plan = t.Shared("Tasks", "Kinds.Keyhole")
	local ID = "mouse_house"

	local function here(lights)
		local w = World.new()
		local p = w:Join(lights)
		local place = w.Tasks:Place(ID)
		local now = w:State(ID).now
		return w, p, place, now, Plan.make(now.seed)
	end
	local function out(w, p, place, row)
		w:Go(p, Fit.out(place, row[1], row[2]))
		w.h:Advance(0.5)
	end
	local function slide(w, p, key, size)
		w.h:Advance(1)
		return w.h:Call(p, "Big.Size", { key = key, size = size })
	end

	describe("Through the keyhole", function()
		it("is solved with the things that lie there and one light", function()
			local w, p, place = here(1)
			w:Go(p, place.x, place.z + 60)
			w:Size(p, 0)
			w:Play(p, ID, 60)
			expect(w:State(ID).till ~= false).toBe(true)
			expect(w.paid.star).toBe(100)
		end)

		it("has one or two things, each with its own place inside", function()
			for seed = 1, 60 do
				local things = Plan.make(seed).things
				expect(#things >= 1 and #things <= 2).toBe(true)
				for _, row in things do
					expect(Plan.inside(row.spot[1], row.spot[2])).toBe(true)
					expect(Plan.inside(row.out[1], row.out[2])).toBe(false)
				end
				if things[2] then
					expect(things[1].spot ~= things[2].spot and things[1].recipe ~= things[2].recipe).toBe(
						true
					)
				end
			end
		end)

		it("shoots out whoever is a horse in there", function()
			local w, p, place = here(3)
			w:Go(p, place.x, place.z)
			w:Size(p, 1)
			w.h:Advance(1)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("cork")
			local at = w.Mount:Where(p)
			expect(Plan.inside(Fit.into(place, at.x, at.z))).toBe(false)
		end)

		it("shoots out a thing that grows on a back in there, and it lies where it lay", function()
			local w, p, place, now, plan = here(3)
			w:Size(p, 0)
			local thing = now.things.a1
			slide(w, p, thing.key, 0)
			out(w, p, place, plan.things[1].out)
			expect(w:State(ID).now.things.a1.at).toBe("back")
			w:Go(p, Fit.out(place, 0, 12))
			w.h:Advance(0.5)
			slide(w, p, thing.key, 1)
			w.h:Advance(0.5)
			local after = w:State(ID).now.things.a1
			expect(after.at).toBe("out")
			expect(Plan.inside(Fit.into(place, after.x, after.z))).toBe(false)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("cork")
			expect(w.paid.star).toBe(0)
		end)

		it("takes only small things on a back, and one at a time", function()
			local w, p, place, now, plan = here(3)
			out(w, p, place, plan.things[1].out)
			expect(now.things.a1.at).toBe("out") -- it is as large as a horse
			for n = 1, #plan.things do
				slide(w, p, now.things["a" .. n].key, 0)
				w:Size(p, 0)
				out(w, p, place, plan.things[n].out)
			end
			expect(w:State(ID).now.things.a1.at).toBe("back")
			if plan.things[2] then
				expect(w:State(ID).now.things.a2.at).toBe("out")
			end
		end)
	end)
end
