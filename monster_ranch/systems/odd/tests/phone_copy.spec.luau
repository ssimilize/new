-- Way 16 on a phone, in the real lands.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")

	describe("One player too many, on a phone", function()
		it("three sizes in three beats, it falls over, and one is mine", function()
			local r = Phone.boot(t)
			local x0, z0 = r:Meadow()
			r:Go(x0, z0)
			r:Tap(1) -- she comes as a kitten: three sizes have to be three changes
			r.c:Advance(1, 1 / 30)
			expect(r:Begin("extraPlayer")).toBe(true)
			local run = r.Odd:Now(r.p, "extraPlayer")
			r:Go(run.x + 22, run.z)
			expect(r:Until(function()
				return r:There("odd/tail") == 1
			end, 4)).toBe(true)
			expect(r.Big:Size(r.Mount:Lead(r.p))).toBe(1)
			for _, size in { 0, 1, 2 } do
				r:Tap(size)
				r.c:Advance(0.45, 1 / 30)
			end
			local mine = r:Until(function()
				return r:Friends().extraPlayer ~= nil
			end, 8)
			expect(if mine then "mine" else r:Seen("odd/tail")).toBe("mine")
			expect(r:Friends().extraPlayer).toBe("inklet")
			r.c:Advance(1, 1 / 30)
			expect(r:There("odd/tail")).toBe(0)
			expect(r:Wrong()).toEqual({})
		end)
	end)
end
