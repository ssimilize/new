-- Eggs, the phone: nothing is said that is not there in Spanish and Portuguese.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local nest = require("./Nest")(t)
	local start, draw, land, till = nest.start, nest.draw, nest.land, nest.till

	describe("Eggs client, words", function()
		it("every word is there in Spanish and Portuguese", function()
			for _, locale in { "es-mx", "pt-br" } do
				local w = start({ localeId = locale })
				for rarity = 1, 4 do
					land(w, true)(draw(w, { new = true, rarity = rarity, nest = 2 * rarity }))
					till(w, nil)
					land(w, true)(
						draw(w, { new = false, rarity = rarity, nest = 2 * rarity, coat = "frost" })
					)
					till(w, nil)
				end
				expect(w.c.kernel.Core.UI.Gaps()).toEqual({})
			end
		end)
	end)
end
