-- The pet that shows the way comes and is sent home ten times: nothing of her signs stays behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local later = require("./Later")(t)

	describe("Opening client, ten rounds", function()
		it("the guide leaves nothing in the world and nothing on the screen", function()
			local me = later({ pets = { { "staticat", 40 }, { "budling", 20 } } })
			local Hud = me.c.kernel.Core.UI.Hud
			local beats = me.c.kernel:Get("Opening"):_beats()
			local function round()
				for _ = 1, 120 do
					if beats.guide and beats.guide.there then
						break
					end
					me.wait(0.1)
				end
				expect(beats.guide ~= nil).toBe(true)
				me.wait(1)
				Hud:Mode("show") -- somebody needs the ranch
				me.wait(1)
				expect(beats.guide).toBeNil()
				local things = #me.c.playerGui:GetDescendants() + #me.c.world.workspace:GetDescendants()
				Hud:Mode("ranch")
				return things
			end
			round()
			local before = round()
			local after
			for _ = 1, 10 do
				after = round()
			end
			expect(after <= before + 12).toBe(true) -- a puff of dust more or less
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
