-- Way 9 on a phone, in the real lands, late in the day.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")

	describe("The shadow without an owner, on a phone", function()
		it("three sizes at its feet, it stands up, and is mine as large as it was", function()
			local r = Phone.boot(t)
			local x0, z0 = r:Meadow()
			r:Go(x0, z0)
			r.h:Advance(((17.2 - r.Land:Hour()) % 24) * t.Content("Lands").DAY / 24)
			r.c:Advance(1, 1 / 30)
			expect(r:Begin("shadow")).toBe(true)
			local run = r.Odd:Now(r.p, "shadow")
			run.sizes = { 2, 0, 1 } -- from a house at once down to a kitten: the longest way
			for step = 1, 3 do
				r:Go(run.x, run.z)
				r.c:Advance(0.6, 1 / 30)
				expect(r:There("odd/shade6")).toBe(1)
				r:Tap(run.sizes[step])
				local on = r:Until(function()
					return run.step > step or run.over ~= nil
				end, 6)
				local size = run.sizes[run.step]
				local why = string.format(
					"feet %.0f %.0f size %d fit %s tries %d",
					run.x,
					run.z,
					size,
					tostring(run.fit),
					run.tries
				)
				expect(if on then "on" else why .. ": " .. r:Seen("odd/shade6")).toBe("on")
			end
			expect(r:Until(function()
				return r:Friends().shadow ~= nil
			end, 6)).toBe(true)
			expect(r:Friends().shadow).toBe("nullkit")
			r.c:Advance(1, 1 / 30)
			expect(r:There("odd/shade6")).toBe(0)
			expect(r:Wrong()).toEqual({})
		end)
	end)
end
