-- Rides speak Spanish and Portuguese.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phones = require("./Phones")(t)
	local Spots, Config = t.Shared("Rides", "Spots"), t.Shared("Rides", "Config")
	local Sky = t.Content("Sky")
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 15

	describe("Rides, the words", function()
		it("speaks Spanish and Portuguese", function()
			for _, language in { "es-mx", "pt-br" } do
				local h, players, phones = Phones.world(1, 1, { localeId = language })
				local c = phones[1]
				local plot = Sky.plot(h:System("Ranch"):PlotOf(players[1]))
				Phones.stand(c, plot * CFrame.new(Spots.SIGN + t.Roblox.Vector3.new(3, 3, 3)))
				c:Advance(0.6, FRAME)
				Phones.press(c, "Race")
				c:Advance(Config.READY + Config.LONGEST, 1 / 15)
				local owl = Phones.body(c, "aurowl")
				Phones.stand(c, owl.place * CFrame.new(5, 3, -4))
				c:Advance(0.6, FRAME)
				Phones.press(c, "Ride")
				c:Advance(1.5, FRAME)
				Phones.press(c, "Nap")
				c:Advance(0.5, FRAME)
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
