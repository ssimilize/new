--# selene: allow(unused_variable)
-- The pile with a slow and with a lossy server: no star twice, none lost.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Spots = t.Content("Ranch")
	local Vector3 = t.Roblox.Vector3
	local Yard = require("./Yard")(t)
	local world, stand, FRAME = Yard.world, Yard.stand, Yard.FRAME

	describe("Ranch client: the pile and the network", function()
		for _, net in { { "slow", { lag = 1.5 } }, { "lossy", { lag = 0.2, loss = 0.45, seed = 5 } } } do
			it("no star twice, none lost, with a " .. net[1] .. " server", function()
				local h, p, c, ranch =
					world({ wait = 2 * 3600, network = net[2], clients = { "ranch", "pets" } })
				c:Advance(4, FRAME)
				local pile = ranch:_parts().pile
				local paid, promised = 0, 0
				h.kernel.Bus:Subscribe("Ranch.Collected", function(_, detail)
					paid += detail.stars
				end)
				c.kernel:_cue("Ranch.PileBurst"):Connect(function(stars)
					promised += stars
				end)
				for round = 1, 3 do
					stand(c, Spots.PILE)
					c:Advance(0.1, FRAME)
					-- It is gone, and it stays gone while the answer is on its way.
					for _ = 1, 40 do
						expect(pile:Amount() <= 1).toBe(true)
						c:Advance(0.05, FRAME)
					end
					stand(c, Vector3.new(20, 0, 20))
					c:Advance(17, FRAME)
					expect(pile.stand == nil).toBe(true)
					expect(math.abs(pile:Amount() - h:System("Ranch"):Pile(p)) <= 1).toBe(true)
					if round < 3 then
						h:Advance(1800)
						c:Advance(4, FRAME)
					end
				end
				expect(promised > 0 and math.abs(paid - promised) <= 3).toBe(true)
				expect(h:System("Pets"):Stars(p)).toBe(paid)
				expect(c:Problems()).toEqual({})
			end)
		end
	end)
end
