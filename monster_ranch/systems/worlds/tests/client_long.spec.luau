-- Ten flights leave nothing behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fly = require("./Flights")(t)
	local world, way, climb, dive, FRAME = fly.world, fly.way, fly.climb, fly.dive, fly.FRAME

	describe("Worlds client, ten flights", function()
		it("leaves nothing behind after ten flights", function()
			local c, Worlds = world({ save = { open = 3 } })
			local function count(): number
				return #c.world.workspace:GetDescendants() + #c.playerGui:GetDescendants()
			end
			local after = {}
			for round = 1, 10 do
				local path = way(c, 1.6)
				climb(c, Worlds, path, {})
				dive(c, Worlds, path, 1.7)
				c:Advance(1, FRAME)
				after[round] = count()
			end
			print("      Worlds: instances after each flight " .. table.concat(after, " "))
			expect(after[10] <= after[2]).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
