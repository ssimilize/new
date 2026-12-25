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
			phone:Be(1) -- the first light: a horse; next the story wants her at the four mushrooms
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
	end)
end
