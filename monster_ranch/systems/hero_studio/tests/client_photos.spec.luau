-- HeroStudio, client: every photo on the lines is taken, whatever piece it is.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start = require("./lib/Client")(t)

	describe("HeroStudio client, photos", function()
		it("the hair page: one photo after the other, none stays empty", function()
			local w = start()
			local Portrait = w.c:require(w.own.Portrait)
			Portrait.Budget = 5
			w.own:Open("hair")
			for _ = 1, 40 do
				w.c:Advance(0.2, 1 / 15)
				if Portrait.waiting() == 0 then
					break
				end
			end
			expect(Portrait.waiting()).toBe(0)
			local empty, full = 0, 0
			for _, thing in w.find("Line"):GetDescendants() do
				if thing:IsA("ViewportFrame") then
					empty += if thing.CurrentCamera then 0 else 1
					full += if thing.CurrentCamera then 1 else 0
				end
			end
			expect(empty).toBe(0)
			expect(full > 0).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
