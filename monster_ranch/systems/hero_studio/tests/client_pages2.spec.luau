-- HeroStudio, client: everything on the last pages can be tapped.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local tap = require("./lib/Pages")(t)

	describe("HeroStudio client, the last pages", function()
		it("every slot and every piece can be tapped", function()
			local tapped, problems = tap({ "back", "effects", "motion" })
			expect(tapped > 2).toBe(true)
			expect(problems).toEqual({})
		end)
	end)
end
