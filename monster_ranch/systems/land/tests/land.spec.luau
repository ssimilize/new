return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lands = t.Content("Lands")

	describe("Land", function()
		it("gives only what is as small as a kitten into a pocket, once, and grows it again", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local Land, Big, p = h:System("Land"), h:System("Big"), h:Join()
			local house
			for _, row in Land:All("toon") do
				house = if row.natural == 2 and not row.lost then row else house
			end
			local recipe, why = Land:Pocket(house.key)
			expect(recipe).toBeNil()
			expect(why).toBe("It must be as small as a kitten.")
			h:Call(p, "Big.Size", { key = house.key, size = 0 })
			expect(Land:Pocket(house.key)).toBe(house.recipe)
			expect(Land:Pocket(house.key)).toBeNil()
			expect(h:Reject(p, "Big.Size", { key = house.key, size = 1 })).toBe("This one says no.")
			h:Advance(61)
			expect(Big:Size(house.key)).toBe(2)
			h:Advance(60) -- the borrowed lights are home as well, and the new house is as large as ever
			expect(Big:Size(house.key)).toBe(2)
			expect(Big:Free(p)).toBe(1)
		end)

		it("lets somebody call the weather for a while, and then the sky's own comes back", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local Land = h:System("Land")
			h:Join()
			Land:SetWeather("toon", "rain", 20)
			expect(Land:Weather("toon")).toBe("rain")
			h:Advance(15)
			expect(Land:Weather("toon")).toBe("rain")
			h:Advance(7)
			expect(Land:Weather("toon") ~= "rain").toBe(true)
		end)

		it("lets a made weather come in as a front also when the sky is like that already", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local Land = h:System("Land")
			h:Join()
			Land:SetWeather("toon", "golden", 60)
			h:Advance(20)
			expect(Land:WeatherAt(200, 0)).toBe("golden")
			Land:SetWeather("toon", "golden", 60, { x = -600, z = 0 }) -- a cloud, wrung out in the west
			expect(Land:Front("toon").x).toBe(-600)
			expect(Land:WeatherAt(200, 0)).toBe("clear")
			h:Advance(12)
			expect(Land:WeatherAt(200, 0)).toBe("golden")
		end)

		it(
			"lets a small place have a weather of its own, on the server and in the sky of whoever stands there",
			function()
				local h = t.TestKernel.new({ systems = { "big", "land" } })
				local server, p = h:System("Land"), h:Join()
				server:SetWeather("toon", "clear", 600)
				local c = t.ClientHarness.new(h, p)
				c:Advance(2)
				local Land, Light = c.kernel:Get("Land"), c.kernel.Core.Stage.Light
				local CFrame = c.globals.CFrame
				local function look(x: number)
					c.world.workspace.CurrentCamera.CFrame = CFrame.new(x, Land:Height(x, 0) + 20, 0)
					c:Advance(4)
				end
				local function dyed(x: number, z: number): string | boolean
					return (x - 300) ^ 2 + z ^ 2 < 45 ^ 2 and "frost"
				end
				look(300)
				expect(Light.Now.ice or 0).toBe(0)
				for _, side in { server, Land } do
					side:Over("dyed", dyed)
					expect(side:WeatherAt(300, 20)).toBe("frost")
					expect(side:WeatherAt(400, 20)).toBe("clear")
					expect(side:Weather("toon")).toBe("clear") -- the land itself has none
				end
				c:Advance(4)
				expect(Light.Now.ice).toBe(1)
				look(420)
				expect(Light.Now.ice or 0).toBe(0)
				-- "clear" is an answer too: a dry spot in the rain
				server:SetWeather("toon", "rain", 600)
				h:Advance(20)
				server:Over("dyed", function(x)
					return if x < 0 then "clear" else nil
				end)
				expect(server:WeatherAt(-100, 0)).toBe("clear")
				expect(server:WeatherAt(100, 0)).toBe("rain")
				server:Over("dyed", nil)
				expect(server:WeatherAt(-100, 0)).toBe("rain")
				expect(c:Problems()).toEqual({})
			end
		)

		it("stands on the client, in the size it has now, and is gone when it is pocketed", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local p = h:Join()
			local c = t.ClientHarness.new(h, p)
			c:Advance(3)
			local Land = c.kernel:Get("Land")
			Lands.choose() -- also what is folded in this build
			local missing = {}
			for _, land in Lands.List do
				for _, row in t.Shared("Land", "Things").of(land.id) do
					if not c.kernel.Core.World.Kit:Has(row.recipe) then
						table.insert(missing, row.recipe)
					end
				end
			end
			Lands.choose(Lands.FIRST)
			t.Shared("Land", "Ground").Forget()
			expect(missing).toEqual({})
			expect(Land:Near()).toEqual({ "toon" })
			local row
			for _, other in Land:All("toon") do
				if other.natural == 1 and not other.lost and other.x ^ 2 + other.z ^ 2 < 200 ^ 2 then
					row = other
				end
			end
			expect(Land:Root(row.key):GetAttribute("Body")).toBe(row.key)
			h:System("Big"):SetSize(p, row.key, 0)
			c:Advance(1)
			expect(Land:Root(row.key):GetAttribute("Body")).toBe(row.key)
			h:System("Land"):Pocket(row.key)
			c:Advance(0.5)
			expect(Land:Root(row.key)).toBeNil()
			h:Advance(61) -- it comes up again, there where it stood
			c:Advance(1)
			expect(Land:Root(row.key):GetAttribute("Body")).toBe(row.key)
			expect(c:Problems()).toEqual({})
		end)

		it("turns the light with the hour and the weather, and gives the sky back outside the map", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local c = t.ClientHarness.new(h, h:Join())
			c:Advance(2)
			local Land, Light = c.kernel:Get("Land"), c.kernel.Core.Stage.Light
			Land:Ask(12, "clear")
			c:Advance(1.5)
			local noon = Light.Now
			expect(noon.stars).toBe(0)
			Land:Ask(23, "clear")
			c:Advance(1.5)
			local night = Light.Now
			expect(night.stars).toBe(1)
			expect(night.bright < noon.bright).toBe(true)
			expect(Land:Dark()).toBe(1)
			Land:Ask(12, "shadow")
			c:Advance(1.5)
			expect(Land:Dark() > 0.9).toBe(true) -- night at noon: the lamps burn
			Land:Ask(12, "frost")
			c:Advance(1.5)
			expect(Light.Now.wash > 0.6).toBe(true)
			expect(Light.Now.ice).toBe(1)
			expect(Land:Dark()).toBe(0)
			-- under a roof one only hears it
			local at = c.world.workspace.CurrentCamera.CFrame.Position
			local function drops(): number
				local n = 0
				for _, one in c.world.workspace:FindFirstChild("LandSky"):GetDescendants() do
					if one:IsA("ParticleEmitter") and one.Enabled then
						n += 1
					end
				end
				return n
			end
			expect(drops() > 0).toBe(true)
			Land:Roof("hut", { x = at.X, z = at.Z, r = 12, low = at.Y - 5, high = at.Y + 5 })
			c:Advance(1.5)
			expect(drops()).toBe(0)
			Land:Roof("hut", nil)
			c:Advance(1.5)
			expect(drops() > 0).toBe(true)
			c.world.workspace.CurrentCamera.CFrame = c.globals.CFrame.new(8000, 50, 0) -- a dream has a sky of its own
			c:Advance(1.5)
			expect(Light.Now.dense).toBe(Light:Which().dense)
			expect(c:Problems()).toEqual({})
		end)

		it(
			"lets the dog of Toon get up: what was lost is there, he stands on four legs, and all of it goes again",
			function()
				local Dog = t.Shared("Land", "Dog")
				local ok, why = pcall(function()
					local h = t.TestKernel.new({ systems = { "big", "land" } })
					local c = t.ClientHarness.new(h, h:Join())
					c:Advance(3)
					local Land, server = c.kernel:Get("Land"), h:System("Land")
					local theirs = c:require(c.world.game:GetService("ReplicatedStorage").Systems.Land.Dog) -- the phone has rules of its own
					local function force(seconds: number?)
						Dog.Force, theirs.Force = seconds, seconds
					end
					local bone
					for _, row in server:All("toon") do
						bone = if row.recipe == "toon/lost_bone" then row else bone
					end
					local function legs(): number
						local n = 0
						for _, one in c.world.workspace:GetDescendants() do
							if string.find(one.Name, "hound_leg", 1, true) then
								n += 1
							end
						end
						return n
					end
					expect(server:Pocket(bone.key)).toBeNil()
					expect(Land:Root(bone.key)).toBeNil()
					expect(Land:Hound().Y).toBe(0)
					expect(legs()).toBe(0)
					force(300)
					h:Advance(1.2)
					c:Advance(2)
					expect(Land:Hound().Y).toBe(Dog.LIFT)
					expect(legs()).toBe(4)
					expect(Land:Root(bone.key) ~= nil).toBe(true)
					force(Dog.LONG)
					h:Advance(1.2)
					c:Advance(1)
					expect(legs()).toBe(0)
					expect(Land:Root(bone.key)).toBeNil()
					expect(c:Problems()).toEqual({})
				end)
				Dog.Force = nil
				Dog.set(0)
				assert(ok, why)
			end
		)
	end)
end
