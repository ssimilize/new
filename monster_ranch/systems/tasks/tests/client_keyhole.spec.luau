-- Through the keyhole on a phone, in the real game with a real monster: played with one finger, and gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 30

	describe("Through the keyhole on a phone", function()
		it("a thing rides in on my back and is large again in its place", function()
			local r, c, _, p = phone(3, -204, -326)
			local place = r.Tasks:Place("mouse_house")
			local Fit = t.Shared("Tasks", "Fit")
			local Plan = t.Shared("Tasks", "Kinds.Keyhole")
			local plan = Plan.make(r:Now("mouse_house").seed)
			local stars = r:Stars()
			local function go(row)
				r:Go(Fit.out(place, row[1], row[2]))
				c:Advance(1.2, FRAME)
			end
			local rows = r:View("mouse_house").rows
			for n, row in plan.things do
				go({ row.out[1] + 14, row.out[2] })
				r:Slide(r:Now("mouse_house").things["a" .. n].key, 0)
				c:Advance(0.6, FRAME)
				go(row.out)
				expect({ rows[n].at, rows[n].thing.studs }).toEqual({ "back", 2 })
				go(row.spot)
				expect(rows[n].at).toBe("in")
				r:Slide(r:Now("mouse_house").things["a" .. n].key, 1)
				c:Advance(1, FRAME)
			end
			expect(r:Stars() - stars).toBe(100)
			expect(r.Mount:Busy(p)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
