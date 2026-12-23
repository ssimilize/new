-- Together on a phone: every word in Spanish and Portuguese.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local FRAME = Phone.FRAME

	describe("Together on a phone", function()
		it("speaks Spanish and Portuguese", function()
			for _, language in { "es-mx", "pt-br" } do
				local _, _, c = Phone.world(2, Phone.QUARTER - 15, { localeId = language })
				c:Open("Together.Plaza")
				for _, tab in { "course", "great", "ranches", "hearts" } do
					c:Advance(0.3, FRAME)
					local found = Phone.button(c, "Tab_" .. tab)
					if found then
						c:Click(found)
					end
				end
				c:Advance(1, FRAME)
				local gaps
				c.world:Run(function()
					gaps = c.kernel.Core.UI.Gaps()
				end)
				expect(gaps).toEqual({})
				expect(c:Problems()).toEqual({})
			end
		end)
	end)
end
