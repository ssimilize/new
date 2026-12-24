-- The finger on the cloth of the folded land: it sews, a light flies, everybody has the thread, and a no is said once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Hem, Config = t.Shared("Land", "Hem"), t.Shared("Land", "Config")
	local HomeConfig = t.Shared("Home", "Config")

	describe("Sewing at the hem", function()
		it("draws a finger over the cloth, and the threads lie there", function()
			local V2 = t.Roblox.Vector2
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount", "bag", "home" } })
			local Land, Mount, Home = h:System("Land"), h:System("Mount"), h:System("Home")
			local step = 1
			function Home:Step()
				return step
			end
			local p = h:Join(11)
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount" } })
			c:Advance(0.3)
			local x, z = 610, 146
			Mount:Put(p, x, Land:Height(x, z), z, "spec", -math.pi / 2)
			c:Advance(1)
			local camera = c.world.workspace.CurrentCamera
			local hem = c.kernel:Get("Land")._hem
			local shown = 0
			for _ = 1, 60 do
				c:Advance(0.25)
				shown = hem:Count()
				if shown > 0 and select(2, hem:Count()) == 0 then
					break
				end
			end
			expect(shown > 4).toBe(true)
			local function point(cell)
				local at = camera:WorldToViewportPoint(Hem.spot("painted", 1, cell).Position)
				expect(at.Z > 0).toBe(true)
				return V2.new(at.X, at.Y - 58)
			end
			local function draw()
				local finger = c:Finger(point(41))
				for cell = 42, 46 do
					finger:Move(point(cell))
					c:Advance(0.05)
				end
				finger:Up()
				c:Advance(1)
			end
			draw()
			expect(c:Store("global.Land.hem").n).toBe(0) -- her home is still small

			step = 6
			h:System("Bag"):Add(p, "star", "all", HomeConfig.STEPS[7].stars + 40 * Config.HEM.price, "spec")
			draw()
			local n = c:Store("global.Land.hem").n
			expect(n >= 5 and n <= 7).toBe(true)
			expect(h:Section(p, "Land").hem.painted).toBe(n)
			c:Advance(4)
			local folder = c.world.workspace:FindFirstChild("Hem")
			expect(folder:FindFirstChild("Stitch")).toBeNil() -- every light has arrived
			expect(select(2, hem:Count())).toBe(0) -- and the cloth has the threads
			expect(hem._shown[1].text).toBe(c:Store("global.Land.hem").b1)
			expect(#folder:GetChildren()).toBe((hem:Count()))
			expect(c:Problems()).toEqual({})
		end)
	end)
end
