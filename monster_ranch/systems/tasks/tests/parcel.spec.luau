-- The parcel throw: how far a parcel flies, that he can be met for good and for ever, that a wrong size pays nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Plan = t.Shared("Tasks", "Kinds.Parcel")
	local ID = "drop_post"

	describe("The parcel throw", function()
		it("throws further the larger she is beside it", function()
			expect({ Plan.band(0, 0), Plan.band(1, 0), Plan.band(2, 0), Plan.band(3, 0) }).toEqual({
				1,
				2,
				3,
				3,
			})
			expect({ Plan.band(0, 1), Plan.band(1, 1), Plan.band(2, 1) }).toEqual({ 0, 1, 2 })
		end)

		it("has him run without a jump, through every mat, and both wishes come", function()
			for seed = 1, 60 do
				local plan = Plan.make(seed)
				local last: number?, mats, wishes = nil, {}, {}
				for step = 0, math.ceil(plan.all * 20) do
					local z, band = Plan.at(plan, step / 10)
					expect(last == nil or math.abs(z - last) < 3).toBe(true)
					last = z
					if band then
						mats[band] = true
					end
				end
				for n = 1, Plan.GOAL do
					wishes[plan.wishes[n]] = true
				end
				expect({ seed, mats, wishes[0], wishes[1] }).toEqual({
					seed,
					{ true, true, true },
					true,
					true,
				})
			end
		end)

		it("is played by its hints and pays once", function()
			local w = World.new()
			local p = w:Join(3)
			w:Play(p, ID, 120)
			expect(w:State(ID).now.got).toBe(Plan.GOAL)
			expect(w.paid.star).toBe(t.Shared("Tasks", "Config").KINDS.parcel.stars)
		end)

		it("has him run to a friend who stands on a mat, and pays both", function()
			local w = World.new()
			local p, pal, place = w:Join(3), w:Join(3), w.Tasks:Place(ID)
			w:Go(pal, t.Shared("Tasks", "Fit").out(place, 0, Plan.far(1))) -- three lights reach her there with both sizes
			w:Go(p, t.Shared("Tasks", "Fit").out(place, 0, Plan.STAND))
			w.h:Advance(1)
			expect(w:State(ID).now.mate).toBe(1)
			expect({ Plan.at(Plan.make(w:State(ID).now.seed), 7, 1) }).toEqual({ Plan.far(1), 1, 99 })
			local seconds = w:Play(p, ID, 60)
			expect(seconds < 40).toBe(true)
			expect(w.paid.star).toBe(2 * t.Shared("Tasks", "Config").KINDS.parcel.stars)
			w:Go(pal, place.x, place.z + 200)
		end)

		it("refuses a jump from afar and pays nothing for a throw that goes wrong", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z - 60)
			w.h:Advance(1)
			expect(w.h:Reject(p, "Tasks.Act", { task = ID, what = "jump" })).toBe("Not just now.")
			-- a parcel as large as a house under a kitten: it plumps down
			w:Go(p, place.x, place.z + 14)
			w:Size(p, 0)
			w.h:Call(p, "Big.Size", { key = w:State(ID).now.key, size = 1 })
			for _ = 1, 6 do
				w.h:Advance(4)
				w.h:Call(p, "Tasks.Act", { task = ID, what = "jump" })
			end
			w.h:Advance(4)
			expect(w:State(ID).now.got).toBe(0)
			expect(w.paid.star).toBe(0)
		end)
	end)
end
