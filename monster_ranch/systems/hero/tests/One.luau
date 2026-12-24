-- The first minute with everything that can put me somewhere, every frame counted: play(t, skip?) (client_one, client_one_skip).
-- There is one of me. The first film in Studio (24 December 2026) showed two, one standing on the head of the other: the figure of the
-- story's film and the one that walks.
local FRAME = 1 / 20
local SERVER = { "big", "land", "friends", "mount", "bag", "story", "hero", "hero_studio" }

return function(t: any, skips: boolean)
	local expect = t.expect
	local h = t.TestKernel.new({ systems = SERVER })
	local p = h:Join()
	local c = t.ClientHarness.new(h, p, { ground = false })
	local Story = c.kernel:Get("Story")

	-- Every model that ever comes into the world; whose parts can be seen, with where they are.
	local models = {}
	c.world:Run(function()
		c.world.workspace.DescendantAdded:Connect(function(one)
			if one.ClassName == "Model" then
				table.insert(models, one)
			end
		end)
	end)
	for _, one in c.world.workspace:GetDescendants() do
		if one.ClassName == "Model" then
			table.insert(models, one)
		end
	end
	local function seen(): { string }
		local list = {}
		for _, model in models do
			if model.Name == "Hero" and model.Parent and model:IsDescendantOf(c.world.workspace) then
				for _, part in model:GetChildren() do
					if
						part:IsA("BasePart")
						and part.LocalTransparencyModifier < 0.5
						and part.Transparency < 0.5
					then
						table.insert(list, model.Parent.Name)
						break
					end
				end
			end
		end
		return list
	end

	local twice, most, one = {}, 0, 0
	local after, time = 0, 0
	while after < 6 and time < 100 do
		c:Advance(FRAME, FRAME)
		time += FRAME
		local phase = Story:Film()
		if skips and phase and time > 12 then
			c.world:Run(function()
				Story:Reel():Skip()
			end)
		end
		after += if phase then 0 else FRAME
		local now = seen()
		most = math.max(most, #now)
		one += if #now == 1 then 1 else 0
		if #now > 1 and #twice < 6 then
			table.insert(twice, string.format("%.2f %s: %s", time, phase or "over", table.concat(now, " + ")))
		end
	end
	expect(twice).toEqual({})
	expect(one > 40).toBe(true) -- and there is one
	expect(#seen()).toBe(1)
	expect(c.character.HumanoidRootPart.LocalTransparencyModifier).toBe(1) -- and never the avatar of Roblox
	-- Lent to a film nothing brings her out, not even an entrance that ends; given back she is there at once.
	local Hero = c.kernel:Get("Hero")
	c.world:Run(function()
		Hero:Lend(true)
		Hero:Mine():Show(1)
	end)
	c:Advance(1, FRAME)
	expect(seen()).toEqual({})
	c.world:Run(function()
		Hero:Lend(false)
	end)
	c:Advance(FRAME, FRAME)
	expect(#seen()).toBe(1)
	expect(c:Problems()).toEqual({})
end
