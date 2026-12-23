-- Ten rounds on the stage, and what a frame with eight musicians costs: nothing may stay behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local Spots = t.Shared("Band", "Spots")
	local FRAME = 1 / 15

	describe("Band, ten rounds", function()
		it("leaves nothing behind and stays cheap", function()
			local h, players, c = Phone.world(2)
			local lines = t.Shared("Band", "Cast").LINES[1]
			c.character:PivotTo(Spots.STAGE * t.Roblox.CFrame.new(0, 3, 34))
			local function count(): (number, number)
				c:Advance(5, FRAME)
				local folder = c.world.workspace:FindFirstChild("Band")
				return #folder:GetDescendants(), #c.playerGui:GetDescendants()
			end
			local function round(index: number)
				h:Call(players[1], "Band.Sit", { line = lines[index % 8 + 1] })
				h:Call(players[2], "Band.Sit", { line = "yetikit" })
				c:Advance(1.5, FRAME)
				Phone.run(c, function(parts)
					parts.lead:Begin()
				end)
				c:Advance(1, FRAME)
				Phone.run(c, function(parts)
					parts.lead:_put(10)
					parts.lead:_tap()
				end)
				c:Advance(1, FRAME)
				Phone.run(c, function(parts)
					parts.lead:End()
				end)
				h:Call(players[1], "Band.Stand", {})
				h:Call(players[2], "Band.Stand", {})
				c:Advance(1, FRAME)
			end
			round(1)
			round(2)
			local things, glass = count()
			for index = 1, 10 do
				round(index)
			end
			local thingsNow, glassNow = count()
			expect(math.max(thingsNow, things + 2)).toBe(things + 2)
			expect(math.max(glassNow, glass + 10)).toBe(glass + 10)
			for _, line in lines do
				h:Call(players[1], "Band.Sit", { line = line })
				h:Advance(0.5)
			end
			c:Advance(3, FRAME)
			local full = #c.world.workspace:FindFirstChild("Band"):GetDescendants()
			expect(math.max(full, 400)).toBe(400)
			local cost = c:Costs(2, 1 / 60)["Band"] or c:Costs(1, 1 / 60)["Band.Band"]
			expect(math.max(cost.average, 0.6)).toBe(0.6)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
