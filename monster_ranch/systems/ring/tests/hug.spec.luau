-- It has lost all of it in the body it loves: they roll over each other through the grass.
return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Config, Places = t.Shared("Ring", "Config"), t.Shared("Ring", "Places")
	local FRAME = 1 / 60

	-- An inklet as large as a horse loves the house, and a house is what makes it smaller.
	local function won(line: string)
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 12)
		local c = t.ClientHarness.new(m.h, p, { viewport = t.Roblox.Vector2.new(568, 320) })
		c:Advance(0.3)
		local ring = c.kernel:Get("Ring")
		m.Ring:Start({ p }, {
			key = m:Wild({ line = line, size = 1 }),
			line = line,
			stuff = "ink",
			size = 1,
			kind = "wild",
			brain = "giantkitten",
		})
		c:Advance(0.2)
		local show = ring:Show()
		for _ = 1, 60 / FRAME do
			local plan = show.plans[show.beat]
			if show.over then
				break
			elseif plan and plan.turned and not show.answer and show.phase == "wait" then
				c.world:Run(function()
					c.kernel:Get("Big"):Tap(m:Right(p))
				end)
			end
			c:Advance(FRAME)
		end
		expect(show.over).toBe("us")
		return c, ring, show
	end

	it(
		"rolls with her, on the ground, in one piece and in the picture, and lies beside her at the end",
		function()
			local c, ring, show = won("inklet")
			expect(show.hug ~= nil).toBe(true)
			local mine, foe = show:_me().fighter, show.it
			local tall = Places.studs(0)
			local began, was, far, low, wide = show.now, nil, 0, 9, 0
			local upside = false
			while ring:Show() == show and show.now - began < 9 do
				c:Advance(FRAME)
				local a, b = mine.pose, foe.pose
				if a and b and not mine.pop then
					for _, one in { a, b } do
						low = math.min(low, one.at.Y / tall)
						local x, y = Places.see(
							show.lens.at,
							one.at + t.Roblox.Vector3.new(0, tall * 0.45, 0),
							Places.PHONE
						)
						wide = math.max(wide, math.abs(x), math.abs(y))
					end
					if was then
						far = math.max(far, (a.at - was).Magnitude / tall)
					end
					was = a.at
					-- What the pose says about the way up is what one sees.
					local up = show.stand.base.Rotation:Inverse()
						* mine.body.place.Rotation
						* t.Roblox.Vector3.yAxis
					upside = upside or up.Y < -0.9
				end
			end
			local long = show.now - began
			expect(long > Config.HUG + 1 and long < Config.HUG + 2).toBe(true)
			expect(upside).toBe(true)
			expect(low > -0.05).toBe(true)
			expect(wide < 0.8).toBe(true)
			expect(far < 0.25).toBe(true) -- nobody jumps from one frame to the next
			expect(show.hug.lies).toBe(true)
			expect(foe.pose.at.X > mine.pose.at.X).toBe(true)
			expect(c:Problems()).toEqual({})
		end
	)

	it("nobody is hugged who has been beaten in another body", function()
		local _, _, show = won("budling") -- it loves the kitten
		expect(show.hug).toBeNil()
	end)

	it("whoever wants no movement sees them lie down together", function()
		local Hug
		local m = Meadow.new({ systems = { "big", "ring" } })
		local c = t.ClientHarness.new(m.h, m:Join())
		c.world:Run(function()
			Hug = c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring.Hug)
		end)
		for i = 0, 30 do
			local a, b = Hug.at(i / 10, true)
			expect(math.abs(a.roll) < 10 and math.abs(b.roll) < 10 and a.at.Y == 0 and b.at.Y == 0).toBe(true)
		end
	end)
end
