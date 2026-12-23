-- Everybody on the ranch is their hero, as soon as the studio says what they wear.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local ALL = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" } -- the studio needs them
	local function client(systems)
		local h = t.TestKernel.new({ systems = systems })
		local c = t.ClientHarness.new(
			h,
			h:Join(),
			{ clients = if #systems > 0 then { "hero", "hero_studio" } else { "hero" } }
		) -- she has no server half
		c:Advance(1)
		return c, c.kernel:Get("Hero")
	end

	describe("Hero, everybody", function()
		it("leaves the characters of Roblox alone without the studio", function()
			local c, Hero = client({})
			c:Advance(1)
			expect(Hero:Mine()).toBeNil()
			expect(c.character.HumanoidRootPart.LocalTransparencyModifier).toBe(0)
			expect(c:Problems()).toEqual({})
		end)

		it("puts my hero on the feet of my character", function()
			local c, Hero = client(ALL)
			for _ = 1, 80 do
				local mine = Hero:Mine()
				if mine and mine:Ready() then
					break
				end
				c:Advance(0.1)
			end
			local mine = Hero:Mine()
			expect(mine ~= nil and mine:Ready()).toBe(true)
			c:Advance(0.3)
			local root = c.character.HumanoidRootPart
			expect(root.LocalTransparencyModifier).toBe(1)
			expect((mine:Feet().Position - root.Position).Magnitude < 4).toBe(true)
			expect(Hero:Of(123456)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
