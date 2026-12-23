-- HeroStudio, client: everything on the wings page can be tapped.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local tap = require("./lib/Pages")(t)

	describe("HeroStudio client, the wings page", function()
		it("every slot and every piece can be tapped", function()
			local tapped, problems = tap({ "back" })
			expect(tapped > 2).toBe(true)
			expect(problems).toEqual({})
		end)
	end)
end
