-- The air of the Deep Sky: every rule has its own, a world has none, and fifty zones leave nothing behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local SkyRules = t.Content("SkyRules")

	describe("the air of the Deep Sky", function()
		it("changes with the rule and is gone in a world", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { clients = { "world_moon" } })
			c:Advance(1, 1 / 30)
			local function enter(rule: string?)
				c.world:Run(function()
					c.kernel:_cue("Worlds.Entered"):Fire({ place = 10, art = "toon", rule = rule })
				end)
				c:Advance(0.3, 1 / 30)
			end
			local function rooms(): number
				local count = 0
				for _, thing in c.world.workspace:GetChildren() do
					count += if thing.Name == "Weather" then 1 else 0
				end
				return count
			end
			local function emitters(): string
				local list = {}
				for _, thing in c.world.workspace:GetDescendants() do
					if thing:IsA("ParticleEmitter") and thing.Enabled then
						table.insert(
							list,
							tostring(thing.Texture) .. tostring(thing.Color.Keypoints[1].Value)
						)
					end
				end
				table.sort(list)
				return table.concat(list, " ")
			end
			local seen = {}
			for _, rule in SkyRules.List do
				enter(rule.id)
				expect(rooms() >= 1 and rooms() <= 2).toBe(true)
				local air = emitters()
				expect(air ~= "").toBe(true)
				expect(seen[air]).toBe(nil)
				seen[air] = rule.id
			end
			enter(nil)
			expect(rooms()).toBe(0)
			c:Advance(4, 1 / 30)
			local before = #c.world.workspace:GetDescendants()
			for round = 1, 50 do
				enter(SkyRules.List[(round - 1) % 8 + 1].id)
			end
			enter("storm")
			c:Advance(9, 1 / 30) -- two flashes
			enter(nil)
			c:Advance(4, 1 / 30)
			expect(rooms()).toBe(0)
			expect(math.abs(#c.world.workspace:GetDescendants() - before) <= 45).toBe(true) -- the emitters of the stage's pool
			expect(c:Problems()).toEqual({})
		end)
	end)
end
