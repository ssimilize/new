-- The hud is told where the story wants her next, so that it can point there while she cannot see it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("The story's next goal", function()
		it("tells the hud where it wants her, and the hud points there while it is behind her", function()
			local Phone = require("./Phone")
			local Config = t.Shared("Story", "Config")
			local phone = Phone.start(t, { x = -10, z = 250, friend = true })
			local c = phone.c
			local Hud = c.kernel:Get("Hud")
			local told: any = nil
			local own = Hud.Goal
			Hud.Goal = function(self, goal)
				told = goal
				own(self, goal)
			end
			phone:Be(1) -- the first light: a horse; she knows her hideout already: next the story wants her at the four mushrooms
			for _, id in { "hideout", "place", "team" } do
				phone.h:Section(phone.p, "Story").seen[id] = true
			end
			phone.h.kernel.State:Dirty(phone.p, { "profile", "Story", "seen" })
			c:Advance(1.5)
			-- far from it, and with her back to it: the camera follows behind her
			local from = t.Roblox.Vector3.new(-10, 0, 250)
			local away = from - t.Roblox.Vector3.new(Config.BANK.x, 0, Config.BANK.z)
			phone:Go(from.X, from.Z, math.atan2(-away.X, -away.Z))
			phone:Until(8, function()
				return told ~= nil and c.playerGui.Hud.Layer:FindFirstChild("Goal") ~= nil
			end)
			expect(told ~= nil).toBe(true)
			expect({ told.x, told.z }).toEqual({ Config.BANK.x, Config.BANK.z })
			expect(c.playerGui.Hud.Layer:FindFirstChild("Goal") ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("shows her a cord that only all who are here can pull together", function()
			local Phone = require("./Phone")
			local Cords = t.Shared("Hills", "Cords")
			local phone = Phone.start(t, { x = -10, z = 250, all = true })
			local c = phone.c
			local seen = {} -- her first evening is long over
			for _, row in t.Shared("Story", "Config").STEPS do
				seen[row.id] = true
			end
			local Hud, Store = c.kernel:Get("Hud"), c.kernel.Store
			local told: any, together = nil, false
			local own, get = Hud.Goal, Store.Get
			Hud.Goal = function(self, goal)
				told = goal
				own(self, goal)
			end
			-- The server counts the hands (hills, Marvel); here somebody with the missing hearts has come in.
			Store.Get = function(self, path, ...)
				if path == "global.Hills.reach.toon" then
					return together
				elseif path == "profile.Story.seen" then
					return seen
				end
				return get(self, path, ...)
			end
			c:Advance(5) -- the bridge she was led to is done all at once: the light thanks her for it first
			expect(told ~= nil and told.id ~= "cord").toBe(true)
			together = true
			c.kernel:Get("Story"):Guide().lead:Drop() -- else it holds on to what it was about (shared/Lead)
			phone:Until(4, function()
				return told ~= nil and told.id == "cord"
			end)
			expect(told and told.id).toBe("cord")
			expect({ told.x, told.z }).toEqual({ Cords.ById.toon.x, Cords.ById.toon.z })
			expect(c:Problems()).toEqual({})
		end)
	end)
end
