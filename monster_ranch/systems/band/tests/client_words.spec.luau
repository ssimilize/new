-- The band speaks Spanish and Portuguese.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)

	describe("Band on a phone", function()
		it("has every word in three languages", function()
			for _, language in { "es-mx", "pt-br" } do
				local h, players, c = Phone.world(1, { localeId = language })
				h:Call(players[1], "Band.Sit", { line = "budling" })
				c:Open("Band.Stage")
				c:Advance(0.5, Phone.FRAME)
				Phone.click(c, "Tab_songs")
				Phone.click(c, "Tab_tape")
				Phone.click(c, "GoStage")
				c:Advance(3, Phone.FRAME)
				c:Open("Band.Stage")
				c:Advance(0.5, Phone.FRAME)
				Phone.click(c, "Conduct")
				c:Advance(0.5, Phone.FRAME)
				Phone.click(c, "Record")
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
