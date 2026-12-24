-- HeroStudio in the open world speaks Spanish and Portuguese.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start, FRAME = require("./lib/Wild")(t), 1 / 15

	describe("HeroStudio client in the open world", function()
		it("speaks Spanish and Portuguese", function()
			for _, language in { "es-mx", "pt-br" } do
				local w = start({ known = true, localeId = language })
				for _, page in { "face", "hair", "outfit", "back", "motion", "sets" } do
					w.own:Open(page)
					w.c:Advance(0.3, FRAME)
				end
				local gaps
				w.c.world:Run(function()
					gaps = w.c.kernel.Core.UI.Gaps()
				end)
				expect(gaps).toEqual({})
			end
		end)
	end)
end
