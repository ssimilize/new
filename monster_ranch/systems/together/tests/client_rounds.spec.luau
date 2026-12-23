-- Ten rounds of everything small, and what a frame of it costs: nothing may stay behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local FRAME = 1 / 15

	describe("Together, ten rounds", function()
		it("leaves nothing behind and stays cheap", function()
			local h, players, c = Phone.world(3, Phone.QUARTER + 60)
			local parts = Phone.parts(c)
			local me, mate = players[1].UserId, players[2].UserId
			c.world:Run(function()
				getmetatable(parts.hello).Who = function()
					return c.character
				end
			end)
			local function round()
				c.world:Run(function()
					parts.visit:Go(mate)
				end)
				c:Advance(2.5, FRAME)
				h:Call(players[1], "Together.Help", { user = mate })
				h:Call(players[3], "Together.Help", { user = mate })
				c:Advance(2, FRAME)
				c.world:Run(function()
					parts.hello:Waved(mate, "heart")
					parts.hello:Hand(mate, me)
					parts.hello:Clap(me, mate)
				end)
				h:Call(players[1], "Together.Help", {})
				h:Call(players[3], "Together.Help", {})
				c.world:Run(function()
					parts.visit:Home()
				end)
				c:Advance(3, FRAME)
			end
			local function count(): (number, number)
				c:Advance(8, FRAME) -- the last toast is gone
				-- A pet in a portrait is drawn in full or light, as she comes: her parts are not counted.
				local glass = 0
				for _, thing in c.playerGui:GetDescendants() do
					if not thing:FindFirstAncestorOfClass("WorldModel") then
						glass += 1
					end
				end
				return #parts.world.folder:GetDescendants(), glass
			end
			round()
			round()
			local things, glass = count()
			for _ = 1, 12 do
				round()
			end
			local thingsNow, glassNow = count()
			expect(thingsNow <= things + 2).toBe(true)
			expect(math.max(glassNow, glass + 10)).toBe(glass + 10) -- one leaked thing in a round would be ten and more
			expect(things < 400).toBe(true)
			expect(c:Problems()).toEqual({})
			local costs = c:Costs(2, 1 / 60)
			expect(costs["Together.Friends"] ~= nil).toBe(true)
			expect(costs["Together.Friends"].average < 0.6).toBe(true)
		end)
	end)
end
