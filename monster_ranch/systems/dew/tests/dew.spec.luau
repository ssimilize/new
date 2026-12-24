-- The first go of each kind counts twice, once a real day, and what one sees follows the save.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V = t.Roblox.Vector3.new
	local DAY = 86400

	describe("Dew", function()
		it("counts twice once a day for each kind", function()
			local h = t.TestKernel.new({ systems = { "dew" } })
			local p = h:Join()
			local Dew = h:System("Dew")
			expect({ Dew:Take(p, "race"), Dew:Take(p, "race"), Dew:Take(p, "hole") }).toEqual({ 2, 1, 2 })
			expect(Dew:Fresh(p, "race")).toBe(false)
			h:Advance(DAY)
			expect(Dew:Fresh(p, "race")).toBe(true)
			expect({ Dew:Take(p, "race"), Dew:Take(p, "race"), Dew:Take(p, "hole") }).toEqual({ 2, 1, 2 })
		end)

		it("does not let made up words fill the save", function()
			local h = t.TestKernel.new({ systems = { "dew" } })
			local p = h:Join()
			local twice = 0
			for n = 1, 100 do
				twice += h:System("Dew"):Take(p, "k" .. n) - 1
			end
			expect(twice).toBe(40)
		end)

		it("lies around the three nearest things and flies off when it is done", function()
			local h = t.TestKernel.new({ systems = { "dew" } })
			local p = h:Join()
			h:Step()
			local c = t.ClientHarness.new(h, p, {})
			c:Advance(0.5, 1 / 30)
			local me = c.world.workspace.CurrentCamera.CFrame.Position
			local Dew = c.kernel:Get("Dew")
			local folder = c.world.workspace:FindFirstChild("Dew")
			local stops = {}
			c.world:Run(function()
				for n, kind in { "race", "hole", "seek", "herd" } do
					stops[n] = Dew:Drops(V(me.X + 20 * n, 0, me.Z), kind, 4)
				end
				Dew:Drops(V(me.X + 900, 0, me.Z), "copy", 4)
			end)
			c:Advance(0.5, 1 / 30)
			expect(#folder:GetChildren()).toBe(3 * 9 * 2)
			h:System("Dew"):Take(p, "race")
			c:Advance(1.6, 1 / 30)
			expect(#folder:GetChildren()).toBe(3 * 9 * 2) -- the fourth has moved up
			for _, stop in stops do
				c.world:Run(stop)
			end
			expect(#folder:GetChildren()).toBe(0)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
