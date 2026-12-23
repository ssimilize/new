-- HeroStudio, client: everything on outfit, effects and motion can be tapped.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local tap = require("./lib/Pages")(t)

	describe("HeroStudio client, outfit, effects and motion", function()
		it("every slot and every piece can be tapped", function()
			local tapped, problems = tap({ "effects", "motion", "outfit" })
			expect(tapped > 2).toBe(true)
			expect(problems).toEqual({})
		end)
	end)
end
