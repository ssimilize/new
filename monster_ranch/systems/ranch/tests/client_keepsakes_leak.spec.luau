--# selene: allow(unused_variable)
-- Ten times through three keepsakes, and nothing is left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Keepsakes = require("./Keepsakes")(t)
	local Yard = require("./Yard")(t)
	local Vector3 = t.Roblox.Vector3
	local FRAME = Yard.FRAME

	describe("Keepsakes", function()
		it("another one ends the first, the seesaw ends all, ten times without a leak", function()
			local h, p, c, ranch, parts = Keepsakes.pages({ 3, 5, 9 })
			Yard.stand(c, Vector3.new(-16, 0, 2))
			local gravity = c.world.workspace.Gravity
			local function round()
				for _, id in { "clay", "foil", "moon" } do
					c:Click(Yard.named(c, "Keepsake_" .. id))
					c:Advance(1.1, FRAME)
				end
				c.kernel:_cue("Seesaw.Called"):Fire({})
				expect(parts.keepsakes.Show == nil).toBe(true)
				expect(math.abs(c.world.workspace.Gravity - gravity) < 0.01).toBe(true)
				c:Advance(0.5, FRAME)
			end
			round()
			c:Advance(10, FRAME)
			local function things(): number
				-- The star pile comes by itself while we play.
				local count = 0
				for _, one in parts.own.Folder:GetChildren() do
					count += if string.find(one.Name, "pile", 1, true) then 0 else 1
				end
				return count
			end
			local before = things()
			for _ = 1, 9 do
				round()
			end
			c:Advance(10, FRAME)
			expect(things()).toBe(before)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
