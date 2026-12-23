-- Ten rides and three races, and what a frame costs: nothing may stay behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phones = require("./Phones")(t)
	local Spots, Config = t.Shared("Rides", "Spots"), t.Shared("Rides", "Config")
	local Sky = t.Content("Sky")
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 15

	describe("Rides, ten rounds", function()
		it("leaves nothing behind and stays cheap", function()
			local h, players, phones = Phones.world(2, 1)
			local c = phones[1]
			local plot = Sky.plot(h:System("Ranch"):PlotOf(players[1]))
			local function count(): (number, number)
				c:Advance(4, FRAME)
				local folder = c.world.workspace:FindFirstChild("Rides")
				return #folder:GetDescendants(), #c.playerGui:GetDescendants()
			end
			local function ride()
				local owl = Phones.body(c, "aurowl")
				Phones.stand(c, owl.place * CFrame.new(5, 3, -4))
				c:Advance(0.6, FRAME)
				Phones.press(c, "Ride")
				h:Call(players[2], "Rides.Mount", { line = "pebblet" })
				c:Advance(1, FRAME)
				Phones.wish(c, (plot * Spots.LINE - owl.place.Position).Unit)
				c:Advance(1.5, FRAME)
				Phones.wish(c, Vector3.zero)
				Phones.press(c, "GetOff")
				h:Call(players[2], "Rides.Off", {})
				c:Advance(1.4, FRAME)
			end
			local function race()
				Phones.stand(c, plot * CFrame.new(Spots.SIGN + Vector3.new(3, 3, 3)))
				c:Advance(0.6, FRAME)
				Phones.press(c, "Race")
				c:Advance(Config.READY + Config.LONGEST + Config.PARTY + 1, FRAME)
			end
			ride()
			race()
			local things, glass = count()
			for _ = 1, 10 do
				ride()
			end
			race()
			race()
			local thingsNow, glassNow = count()
			expect(math.max(thingsNow, things + 4)).toBe(things + 4)
			expect(math.max(glassNow, glass + 10)).toBe(glass + 10)
			Phones.press(c, "Race")
			c:Advance(Config.READY + 1, FRAME)
			local cost = c:Costs(2, 1 / 60)["Rides.Rides"]
			expect(math.max(cost.average, 0.6)).toBe(0.6)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
