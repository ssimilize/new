-- The ride: into her mouth, past twelve ribs, out at the back, onto water that bounces.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C = t.Shared("Story", "Config").JELLY
	local Belly = t.Shared("Story", "Belly")
	local Place = t.Shared("Jelly", "Place")
	local V = t.Roblox.Vector3.new
	local start = require("./Shore")(t)
	local FRAME = 1 / 30

	describe("What stays in Whale Bay", function()
		it(
			"carries her through twelve ribs that light up, and throws her out at the back onto water that bounces",
			function()
				local me = start(true)
				local phone, c = me.phone, me.c
				me.go(C.BAY.x, C.BAY.z - 100)
				-- In her way: she swims up with her mouth open.
				local front = (me.whale() * t.Roblox.CFrame.new(0, 0, 108)).Position
				me.phone:Go(front.X, front.Z)
				expect(phone:Until(8, function()
					return phone.mount:Deck() == "story_whale"
				end)).toBeTruthy()
				c:Advance(0.3, FRAME)
				local spot = me.whale():PointToObjectSpace(me.at())
				expect(math.abs(spot.Y - Belly.DECK) < 3).toBe(true) -- on her tongue, not in the water
				-- She runs along her tongue, as the thumb would send her.
				local most, high = 0, 0
				local out = phone:Until(12, function()
					local whale = me.whale()
					local lit = c.globals.workspace.Story.Bay:GetChildren()
					local n = 0
					for _, thing in lit do
						n += if thing.Name == "jelly/rib_lit" then 1 else 0
					end
					most = math.max(most, n)
					local seen = phone.mount:Seen(phone.p.UserId)
					if phone.mount:Deck() == "story_whale" and whale:PointToObjectSpace(me.at()).Z > -86 then
						local way = whale:VectorToWorldSpace(V(0, 0, -40)) - seen.velocity
						phone.mount:Fling(6, way.X, way.Z)
					end
					high = math.max(high, me.at().Y)
					return most == 12 and phone.mount:Deck() == nil and high > 20
				end)
				expect(most).toBe(12)
				expect(out).toBeTruthy()
				local bounced
				c.kernel:_cue("Jelly.Bounced"):Connect(function(what)
					bounced = bounced or what
				end)
				phone:Until(4, function()
					return bounced
				end)
				expect(bounced and bounced.recipe).toBe("water")
				expect(Place.water(bounced.x, bounced.z)).toBe(false) -- not the lagoon: the bay
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
