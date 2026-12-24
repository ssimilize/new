-- The cork: pulled with his breath he comes out, against it he never does; three horses are a house; a kitten at his nose helps.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Fit = t.Shared("Tasks", "Fit")
	local Plan = t.Shared("Tasks", "Kinds.Cork")
	local ID = "stuck_giant"

	local function near(w, p, size: number)
		local place = w.Tasks:Place(ID)
		w:Go(p, Fit.out(place, 0, Plan.STAND))
		w:Size(p, size)
		w.h:Advance(0.4)
		w.h:Call(p, "Tasks.Begin", { task = ID })
		return place
	end
	local function hand(w, p, on: boolean)
		w.h:Call(p, "Tasks.Act", { task = ID, what = if on then "hold" else "loose" })
	end
	-- Everybody pulls as his breath wants it.
	local function pull(w, all, seconds: number)
		for _ = 0, seconds, 0.2 do
			if w:State(ID).till then
				return
			end
			for _, p in all do
				local hint = w.Tasks:Hint(p, ID)
				if hint and hint.what then
					w.h:Call(p, "Tasks.Act", { task = ID, what = hint.what })
				end
			end
			w.h:Advance(0.2)
		end
	end

	describe("The cork", function()
		it("breathes: thin, thick, thin, and is never thin too shortly to pull once", function()
			for seed = 1, 50 do
				local plan, last, was = Plan.make(seed), 0, nil
				for _, breath in plan.breaths do
					expect(breath.out > Plan.WORK + 0.4 and breath.into > Plan.GRACE + 0.4).toBe(true)
				end
				for s = 0, plan.total * 2.5, 0.05 do
					local n, out = Plan.at(plan, s)
					expect(n == last or n == last + 1 and out and was ~= true).toBe(true)
					last, was = n, out
				end
			end
		end)

		it("comes out for whoever pulls with his breath", function()
			local w = World.new()
			local p = w:Join(3)
			near(w, p, 2)
			w:Play(p, ID, 60)
			expect(w:State(ID).now.out).toBe(Plan.NOTCHES)
			expect(w.paid.star).toBe(100)
			expect(w.Mount:Busy(p)).toBeNil()
		end)

		it("never comes out for whoever only holds on", function()
			local w = World.new()
			local p = w:Join(3)
			near(w, p, 2)
			local most = 0
			for _ = 1, 150 do
				hand(w, p, true)
				w.h:Advance(0.4)
				most = math.max(most, w:State(ID).now.out)
			end
			expect(most <= 1).toBe(true)
			expect({ w:State(ID).till, w.paid.star }).toEqual({ false, 0 })
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("bump")
		end)

		it("does not notice a horse, but three of them", function()
			local w = World.new()
			local one = w:Join(3)
			near(w, one, 1)
			pull(w, { one }, 12)
			expect(w:State(ID).now.out).toBe(0)
			local two, three = w:Join(3), w:Join(3)
			near(w, two, 1)
			near(w, three, 1)
			pull(w, { one, two, three }, 60)
			expect(w:State(ID).till ~= false).toBe(true)
			expect(w.paid.star).toBe(300)
		end)

		it("goes twice as fast while a kitten tickles his nose", function()
			local w = World.new()
			local p, friend = w:Join(3), w:Join(1)
			local place = near(w, p, 2)
			w:Go(friend, Fit.out(place, 4, Plan.HILL - 30))
			w:Size(friend, 0)
			w.h:Advance(0.4)
			expect(w:State(ID).now.tickled).toBe(true)
			local before = w.h.adapters.Clock.Unix()
			pull(w, { p }, 60)
			expect(w:State(ID).till ~= false).toBe(true)
			expect(w.h.adapters.Clock.Unix() - before < 14).toBe(true)
		end)

		it("lets her go when she has forgotten the rope", function()
			local w = World.new()
			local p = w:Join(3)
			near(w, p, 2)
			w.h:Advance(Plan.IDLE + 1)
			expect(w.h:Session(p, "Tasks").now).toBe(false)
			expect(w:State(ID).now.rope).toEqual({})
			expect(w.h:Reject(p, "Tasks.Act", { task = ID, what = "hold" })).toBe("Not just now.")
		end)
	end)
end
