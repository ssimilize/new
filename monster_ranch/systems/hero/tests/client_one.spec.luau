-- There is one of me. The first film in Studio (24 December 2026) showed two, one standing on the head of the other: the figure of the
-- story's film and the one that walks. Here the first minute is played with everything that can put me somewhere, and every frame is counted.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../../scripts/lib/layout")
	local FRAME = 1 / 20

	local function names(side: string): { string }
		local Release = t.Content("Release")
		local was = Release.Set
		Release.choose("wild")
		local list = {}
		for _, system in Layout.systems(t.Root) do
			if (system :: any)[side] and not Release.Off[system.name] then
				table.insert(list, system.name)
			end
		end
		Release.choose(was)
		return list
	end

	-- Whose parts can be seen, with where they are.
	local function seen(workspace: any): { string }
		local list = {}
		for _, model in workspace:GetDescendants() do
			if model.ClassName == "Model" and model.Name == "Hero" then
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

	describe("Hero: there is one of me", function()
		it("in every frame of the first minute, at its end, and when it is skipped", function()
			for _, skips in { false, true } do
				local h = t.TestKernel.new({ systems = names("server") })
				local p = h:Join()
				local c = t.ClientHarness.new(h, p, { clients = names("client"), ground = false })
				local Story = c.kernel:Get("Story")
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
					local now = seen(c.world.workspace)
					most = math.max(most, #now)
					one += if #now == 1 then 1 else 0
					if #now > 1 and #twice < 6 then
						table.insert(
							twice,
							string.format("%.2f %s: %s", time, phase or "over", table.concat(now, " + "))
						)
					end
				end
				expect(twice).toEqual({})
				expect(one > 40).toBe(true) -- and there is one
				expect(#seen(c.world.workspace)).toBe(1)
				-- Lent to a film nothing brings her out, not even an entrance that ends; given back she is there at once.
				local Hero = c.kernel:Get("Hero")
				c.world:Run(function()
					Hero:Lend(true)
					Hero:Mine():Show(1)
				end)
				c:Advance(1, FRAME)
				expect(seen(c.world.workspace)).toEqual({})
				c.world:Run(function()
					Hero:Lend(false)
				end)
				expect(#seen(c.world.workspace)).toBe(1)
				expect(c:Problems()).toEqual({})
			end
		end)
	end)
end
