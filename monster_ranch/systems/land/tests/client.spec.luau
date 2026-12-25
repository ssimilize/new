-- The finger on the cloth of the folded land: it sews, a light flies, everybody has the thread, and a no is said once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Hem, Config = t.Shared("Land", "Hem"), t.Shared("Land", "Config")
	local HomeConfig = t.Shared("Home", "Config")

	describe("A mesh made while the game runs", function()
		it("is handed over around the middle of its box, and stands where its numbers say", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local c = t.ClientHarness.new(h, h:Join(), { clients = { "big", "land" }, ground = false })
			local Mesh =
				c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Mesh)
			local V3 = t.Roblox.Vector3
			local it = {
				places = { V3.new(-60, 15, -60), V3.new(60, 17, -60), V3.new(0, 16, 60) },
				normals = { V3.yAxis, V3.yAxis, V3.yAxis },
				paints = table.create(3, t.Roblox.Color3.new(1, 1, 1)),
				faces = { { 1, 3, 2 } },
				low = V3.new(-60, 15, -60),
				high = V3.new(60, 17, 60),
			}
			-- The engine keeps the origin of a live mesh: a middle that is not 0 is there twice, and the ground hung 15 studs over a home.
			local given
			local mesh = {
				BatchAdd = function(_, _, list)
					given = given or list
					return list
				end,
				BatchSetFaceAttributes = function() end,
			}
			c.world:Run(function()
				pcall(Mesh._fill, mesh, it, function() end)
			end)
			local low, high = given[1], given[1]
			for _, place in given do
				low, high = low:Min(place), high:Max(place)
			end
			expect(((low + high) / 2).Magnitude < 0.01).toBe(true)
			local part
			c.world:Run(function()
				part = Mesh.make(it, function() end)
			end)
			expect((part.Position - V3.new(0, 16, 0)).Magnitude < 0.01).toBe(true)
			expect(part.Material).toBe(t.Roblox.Enum.Material.SmoothPlastic)
			c.world:Run(function()
				part = Mesh.make(it, function() end, { "Rubber", 1.2 })
			end)
			expect(part.Material).toBe(t.Roblox.Enum.Material.Rubber)
			expect(part:GetPivot().Position.Magnitude < 0.01).toBe(true)
		end)
	end)

	describe("The drawn ground around her", function()
		it(
			"never lays two squares over each other, and leaves none empty while a finer one is made",
			function()
				local h = t.TestKernel.new({ systems = { "big", "land" } })
				local c = t.ClientHarness.new(h, h:Join(), { clients = { "big", "land" }, ground = false })
				local Drawn =
					c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Drawn)
				local Plan, V3 = t.Shared("Land", "Drawn"), t.Roblox.Vector3
				local drawn
				c.world:Run(function()
					c.world.workspace:SetAttribute("DrawFar", true)
					drawn = Drawn.new({
						Prefs = {
							Quality = function()
								return 2
							end,
						},
					})
					function drawn:_there()
						return true
					end
					-- instead of the engine: a tile is there as soon as the spec says so
					function drawn:_lay(grain, cx, cz)
						self._busy = { grain, cx, cz }
					end
				end)
				local folder = drawn._folder
				local function made()
					local one = drawn._busy
					drawn._busy = false
					if one then
						local part
						c.world:Run(function()
							part = c.world:InstanceLibrary().new("Folder")
						end)
						drawn:_keep(one[1], one[2], one[3], part, nil)
					end
				end
				local function covered(x: number, z: number): number
					local n = 0
					for _, tile in drawn._tiles do
						local size = Plan.SIZE * tile.grain
						if
							tile.part.Parent == folder
							and x >= tile.x
							and x < tile.x + size
							and z >= tile.z
							and z < tile.z + size
						then
							n += 1
						end
					end
					return n
				end
				local function step(x: number, z: number)
					c.world:Run(function()
						drawn:Step(V3.new(x, 20, z))
					end)
				end
				for _ = 1, 90 do
					step(0, 300)
					made()
				end
				step(0, 300)
				local lies, wanted, coarse = drawn:Count()
				expect(wanted + coarse).toBe(0)
				expect(lies > 20).toBe(true)
				for x = -800, 800, 160 do
					expect(covered(x, 300)).toBe(1)
				end
				-- She runs on. A tile for every eleven studs: nobody ever sees a bare place where a coarse one lay. A tile for every 22 studs,
				-- fewer than she needs: near her it is still so, and never two lie over each other.
				local x = 0
				for _, every in { 1, 2 } do
					for n = 1, 60 do
						x += 11
						step(x, 300)
						if n % every == 0 then
							made()
						end
						step(x, 300)
						for _, ahead in { -100, 60, 120, 260, 520 } do
							local lie = covered(x + ahead, 300)
							expect(lie <= 1).toBe(true)
							if every == 1 or ahead <= 120 then
								expect(lie).toBe(1)
							end
						end
					end
				end
				c.world:Run(function()
					drawn:Destroy()
				end)
			end
		)
	end)

	describe("Ripples", function()
		it(
			"lie where a small one looks over water, take turns, and are gone on land, high up and on ice",
			function()
				local h = t.TestKernel.new({ systems = { "big", "land" } })
				local c = t.ClientHarness.new(h, h:Join(), { clients = { "big", "land" }, ground = false })
				local Ripples = c:require(
					c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Ripples
				)
				local V3 = t.Roblox.Vector3
				local ripples
				c.world:Run(function()
					ripples = Ripples.new()
					function ripples:_make()
						self._parts = {}
						for which = 1, 2 do
							self._parts[which] = {
								part = c.world:InstanceLibrary().new("Part"),
								home = t.Roblox.CFrame.new(0, 0.13, 0),
							}
							self._parts[which].part.Transparency = 1 -- as the real ones are made
						end
					end
				end)
				local function look(x: number, y: number, z: number, now: number, still: number): number
					local most = 0
					c.world:Run(function()
						ripples:Step(V3.new(x, y, z), now, still)
						for _, one in ripples._parts or {} do
							most = math.max(most, 1 - one.part.Transparency)
						end
					end)
					return most
				end
				look(-200, 3, 1290, 1.3, 0)
				expect(look(-200, 3, 1290, 1.3, 0) > 0.5).toBe(true)
				expect(ripples._parts[1].part.Position.X).toBe(-192)
				expect(look(-200, 3, 1290, 1.3, 1)).toBe(0)
				expect(look(-200, 60, 1290, 1.3, 0)).toBe(0)
				expect(look(-1300, 12, 200, 1.3, 0)).toBe(0)
				c.world:Run(function()
					ripples:Destroy()
				end)
			end
		)
	end)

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
