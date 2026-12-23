-- The pets' bodies, the second half: growth, what they wear, pictures, the stage, crowds (see Critters.spec).

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local client, steps, problems, lineOf = Help.client, Help.steps, Help.problems, Help.lineOf

	describe("Critters: growing", function()
		it("swells with every mouthful and settles at the new height", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 20, still = true })
			pet:Place(g.CFrame.identity)
			c:Advance(0.1)
			pet:Do("eat", { from = g.Vector3.new(0, 3, -4) })
			local top = 0
			for i = 1, 4 do
				pet:Gulp()
				pet:Grow(20 + 20 * i, 0.5)
				steps(c, 0.4, 60, function()
					top = math.max(top, pet.height)
				end)
			end
			steps(c, 3)
			expect(pet.height).toBeNear(Critters.Height(100), 0.001)
			expect(top >= pet.height).toBe(true)
			expect(pet.mesh.Size.Y / pet.body.scale.Y / pet.height).toBeNear(1, 0.02)
		end)

		it("evolves: rolls up, is only light for a while, and stands there in the next form", function()
			local c, Critters, g = client()
			local pet = Critters.New({
				line = lineOf(c, "fox"), -- the ball of light; a line with a story of its own: CrittersOwn
				kg = 990,
				rank = 2,
				outfit = { scarf = true, hat = "party" },
			})
			pet:Place(g.CFrame.identity)
			steps(c, 0.3)
			local before, burst = pet.name, false
			local handle = pet:Evolve(3, {
				seconds = 2,
				kg = 1000,
				onBurst = function()
					burst = true
				end,
			})
			steps(c, 1)
			expect(pet.hidden).toBe(true)
			steps(c, 1.2)
			expect(handle.Done).toBe(true)
			expect(burst).toBe(true)
			expect(pet.name ~= before).toBe(true)
			expect(pet.form).toBe(3)
			expect(pet.mesh.Transparency).toBe(0)
			expect(pet.model:FindFirstChild("Light")).toBe(nil)
			local again = pet:Evolve(4, { seconds = 2 })
			steps(c, 0.4)
			again:Stop()
			expect(pet.form).toBe(4)
			steps(c, 0.5)
			expect(pet.hidden).toBe(false)
		end)

		it("can be small on a back and real for a trick, whatever she weighs", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 100000, size = 1.6 })
			pet:Place(g.CFrame.identity)
			c:Advance(0.1)
			expect(pet.height).toBe(1.6)
			pet:Resize(nil, 0.3)
			steps(c, 2)
			expect(pet.height).toBeNear(Critters.Height(100000), 0.05)
			pet:Resize(1.6, 0)
			expect(pet.height).toBe(1.6)
		end)
	end)

	describe("Critters: things on her", function()
		it("wears every coat, rank and hat, and leaves nothing behind", function()
			local c, Critters, g = client()
			local Wear = c:require(c.core.Critters.Wear)
			local pet = Critters.New({ line = "staticat", form = 4, still = true })
			pet:Place(g.CFrame.identity)
			pet:Anchor("back")
			steps(c, 0.2)
			local bare = #pet.model:GetDescendants()
			for _, coat in t.Content("Coats").List do
				pet:Coat(coat.id)
				steps(c, 0.2)
				expect(#pet.model:GetDescendants() > bare + 2).toBe(true)
			end
			pet:Coat(nil)
			for rank = 1, 9 do
				pet:Rank(rank)
				steps(c, 0.05)
			end
			pet:Rank(0)
			for hat in Wear.HATS do
				pet:Dress({ hat = hat, scarf = true })
				steps(c, 0.05)
			end
			for back in Wear.BACKS do
				pet:Dress({ back = back })
				steps(c, 0.05)
			end
			pet:Dress({})
			steps(c, 0.1)
			expect(#pet.model:GetDescendants() - (if pet.lids then 12 else 0)).toBe(bare)
			expect(problems(c)).toBe("")
		end)

		it("paints a coat over the body's own picture, and never the eyes", function()
			local c, Critters, g = client()
			local Skins = c:require(c.core.Critters.Skins)
			local ramp = Skins.ramp({
				strength = 1,
				stops = {
					{ 0, g.Color3.new(0, 0, 0) },
					{ 0.5, g.Color3.new(1, 0, 0) },
					{ 1, g.Color3.new(1, 1, 1) },
				},
			})
			local pixels = buffer.create(12)
			for i, grey in { 10, 128, 255 } do
				buffer.writeu32(pixels, (i - 1) * 4, grey * 0x010101 + 0xFF000000)
			end
			Skins.paint(pixels, 3, 0, 0, ramp)
			expect(buffer.readu32(pixels, 0)).toBe(10 * 0x010101 + 0xFF000000) -- the eye
			expect(buffer.readu8(pixels, 4)).toBeGreaterThan(250) -- the middle is red ...
			expect(buffer.readu8(pixels, 5)).toBeLessThan(8)
			expect(buffer.readu8(pixels, 9)).toBe(255) -- ... and what was white is white

			-- Two of the same share one picture; without the right to read it she keeps her own colours.
			local plain = Critters.New({ line = "budling", form = 1, coat = "frost" })
			steps(c, 0.5)
			expect(plain.looks.painted).toBe(false)
			g.game:GetService("AssetService"):SetAttribute("Pictures", "grey")
			local one = Critters.New({ line = "staticat", form = 1, coat = "frost" })
			local two = Critters.New({ line = "staticat", form = 1, coat = "frost" })
			steps(c, 1)
			expect(one.looks.painted and two.looks.painted).toBe(true)
			expect(one.mesh.TextureContent == two.mesh.TextureContent).toBe(true)
			one:Coat(nil)
			expect(one.looks.painted).toBe(false)
		end)

		it("carries what is attached, and the anchor goes with the pose", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "staticat", kg = 160, still = true })
			pet:Place(g.CFrame.new(5, 0, 0))
			steps(c, 0.2)
			local star = g.Instance.new("Part")
			local free = pet:Attach(star, "mouth", g.CFrame.new(0, 0, -0.2))
			local anchor = pet:Anchor("mouth")
			steps(c, 0.2)
			expect((star.Position - anchor.WorldPosition).Magnitude).toBeNear(0.2, 0.02)
			expect((star.Position - g.Vector3.new(5, 2, 0)).Magnitude).toBeLessThan(4)
			free()
			expect(star.Parent).toBe(nil)
			expect(Critters.FromPart(pet.hit)).toBe(pet)
		end)

		it("is a soft, breathing egg while the body is on its way", function()
			local c, Critters, g = client()
			local meshes = Critters.World.meshes
			local get = meshes.Get
			local ready
			meshes.Get = function(self, form, light, fn)
				ready = function()
					meshes.Get = get
					local part = get(self, form, light, fn)
					if part and fn then
						fn(part)
					end
				end
				return nil
			end
			local pet = Critters.New({ line = "jellow", kg = 40 })
			pet:Place(g.CFrame.identity)
			steps(c, 0.5)
			expect(pet.mesh).toBe(nil)
			expect(pet.egg ~= nil).toBe(true)
			local shell = pet.model.Egg:GetChildren()[1]
			local low, high = 99, 0
			steps(c, 3, 60, function()
				low, high = math.min(low, shell.Size.Y), math.max(high, shell.Size.Y)
			end)
			expect(high - low).toBeGreaterThan(0.01)
			ready()
			steps(c, 0.1)
			expect(pet.mesh ~= nil).toBe(true)
			expect(pet.egg).toBe(nil)
		end)

		it("shows in a frame, still or turning", function()
			local c, Critters = client()
			local frame, pet = Critters.Portrait("staticat", 4, { turn = true, coat = "golden" })
			frame.Parent = c.playerGui
			local yaw = pet.place.LookVector
			steps(c, 1)
			expect((pet.place.LookVector - yaw).Magnitude).toBeGreaterThan(0.2)
			expect(pet.mesh:IsDescendantOf(frame)).toBe(true)
			frame:Destroy()
			expect(pet.gone).toBe(true)
			expect(#Critters.List()).toBe(0)
		end)

		it("never hands on the eyelids of a picture that was destroyed with them", function()
			local c, Critters, g = client()
			local fox, form = lineOf(c, "fox")
			local frame, pet = Critters.Portrait(fox, form)
			frame.Parent = c.playerGui
			pet:Mood("sleepy")
			steps(c, 0.5)
			expect(pet.lids ~= nil).toBe(true)
			frame:Destroy()
			steps(c, 0.1)
			expect(pet.gone).toBe(true)
			local other = Critters.New({ line = fox, form = form, kg = 40 })
			other:Place(g.CFrame.identity)
			other:Mood("sleepy")
			steps(c, 0.5)
			expect(other.lids ~= nil).toBe(true)
			expect(problems(c)).toBe("")
		end)

		it("shows every line and form whole and large in her picture, wings and crown too", function()
			local c, Critters, g = client()
			local Picture = c:require(c.core.Critters.Picture)
			local wrong = {}
			for _, size in { g.Vector2.new(100, 100), g.Vector2.new(60, 120), g.Vector2.new(160, 80) } do
				for _, row in t.Content("Lines").List do
					for form = if size.X == size.Y then 1 else 4, 4 do
						local frame, pet = Critters.Portrait(row.id, form)
						frame.Size = g.UDim2.fromOffset(size.X, size.Y)
						frame.Parent = c.playerGui
						steps(c, 0.1)
						local name = row.id .. " " .. form .. " in " .. tostring(size)
						local narrow = math.min(1, size.X / size.Y)
						local free = 1 -- the least that ever stays free of the smaller side, on the tightest side
						for _ = 1, 9 do -- while she breathes and beats her wings
							steps(c, 0.15, 7)
							local low, high = Picture.seen(pet.portrait:Points(), frame.CurrentCamera.CFrame)
							for _, edge in { -low.X, high.X, -low.Y, high.Y } do
								free = math.min(free, (1 - edge / narrow) / 2)
							end
						end
						if free < 0.036 or free > 0.14 then
							table.insert(wrong, string.format("%s leaves %.3f", name, free))
						end
						frame:Destroy()
					end
				end
			end
			expect(table.concat(wrong, ", ")).toBe("")
		end)
	end)

	describe("Critters: on the real stage", function()
		it(
			"is heard and seen in every act, landing, meal and evolution, and the stage knows every name",
			function()
				local h = t.TestKernel.new({ systems = {} })
				local c = t.ClientHarness.new(h, h:Join())
				c:Advance(0.2)
				local g = c.globals
				local core = c.kernel.Core
				local Critters, Stage = core.Critters, core.Stage
				local heard, seen, moments = {}, {}, {}
				local play, burst, moment = Stage.Sound.Play, Stage.Fx.Burst, Stage.Moment
				Stage.Sound.Play = function(self, name, options)
					heard[name] = true
					return play(self, name, options)
				end
				Stage.Fx.Burst = function(self, name, where, options)
					seen[name] = true
					return burst(self, name, where, options)
				end
				Stage.Moment = function(name, where, options)
					moments[name] = true
					return moment(name, where, options)
				end
				for i, size in { 3, 9, 30 } do
					local pet =
						Critters.New({ line = "staticat", form = 1, size = size, still = true, own = true })
					local home = c.world.workspace.CurrentCamera.CFrame * g.CFrame.new(0, 0, -size * 3)
					pet:Place(g.CFrame.new(home.Position))
					steps(c, 0.2)
					for _, act in
						{ "sneeze", "yawn", "cheer", "pet", "bump", "trick", "tumble", "sleep", "eat" }
					do
						pet:Do(act)
						steps(c, if act == "sleep" then 12 else 2, 30)
					end
					pet:Do("jump", { seconds = 1, to = pet.place.Position, height = 4 })
					steps(c, 1.5, 30)
					pet:Do("jump", { seconds = 1, to = pet.place.Position, height = 4, show = true })
					steps(c, 1.5, 30)
					pet:Gulp()
					pet:WalkTo(pet.place.Position + g.Vector3.new(size * 3, 0, 0))
					steps(c, 2, 30)
					local handle = pet:Evolve(2, { seconds = 2, show = i == 1 })
					steps(c, 4, 30)
					expect(handle.Done).toBe(true)
					pet:Destroy()
				end
				for _, name in
					{
						"sneeze",
						"yawn",
						"cheer",
						"purr",
						"bump",
						"snore",
						"eat",
						"gulp",
						"jump",
						"land",
						"thud",
						"evolve",
					}
				do
					expect(name .. tostring(heard[name])).toBe(name .. "true")
				end
				for _, name in { "step.light", "step.heavy", "step.giant" } do
					expect(name .. tostring(heard[name])).toBe(name .. "true")
				end
				for _, name in
					{ "dust", "zzz", "hearts", "stars", "crumbs", "step", "land", "rare", "evolve.toon" }
				do
					expect(name .. tostring(seen[name])).toBe(name .. "true")
				end
				for _, name in { "land.light", "land.heavy", "land.giant", "evolve" } do
					expect(name .. tostring(moments[name])).toBe(name .. "true")
				end
				expect(Critters.World.told).toBe(nil)
				expect(problems(c)).toBe("")
			end
		)
	end)

	describe("Critters: many", function()
		it("gives 20 a full and 12 a light body, her own first, and hides the rest", function()
			local c, Critters, g = client()
			local fox, form = lineOf(c, "fox")
			for i = 1, 50 do
				local pet = Critters.New({ line = fox, form = form, kg = 60, own = i > 40 })
				pet:Place(g.CFrame.new((i % 10) * 3 - 15, 0, -(i // 10) * 4))
			end
			steps(c, 1)
			local stats = Critters.Stats()
			expect(stats.full).toBe(20)
			expect(stats.light).toBe(12)
			expect(stats.off).toBe(18)
			for _, pet in Critters.List() do
				if pet.own then
					expect(pet.level).toBe("full")
				end
			end
		end)

		it("stays in the budget of writes", function()
			local c, Critters, g = client()
			local lines = t.Content("Lines").List
			local pets = {}
			for i = 1, 32 do
				local pet = Critters.New({ line = lines[i].id, form = i % 3 + 1, size = 3 })
				pet:Place(g.CFrame.new((i % 8) * 5 - 18, 0, -(i // 8) * 7))
				pets[i] = pet
			end
			steps(c, 1)
			Critters.Stats()
			steps(c, 2, 60, function()
				for i, pet in pets do
					if not pet.goal then
						pet:WalkTo(pet.place.Position + g.Vector3.new(math.sin(i) * 9, 0, math.cos(i) * 9))
					end
				end
			end)
			local stats = Critters.Stats()
			local writes, sizes = stats.writes / 120, stats.sizes / 120
			expect(stats.full + stats.light).toBe(32)
			expect(writes).toBeLessThan(180) -- 105 when this was written
			expect(sizes).toBeLessThan(14) -- 8
		end)

		it("leaves no part, connection or table behind after 100 lives", function()
			local c, Critters, g = client()
			local function life(count)
				for i = 1, count do
					local pet = Critters.New({
						line = "staticat",
						kg = 60,
						coat = if i % 2 == 0 then "thunder" else nil,
						rank = i % 10,
						outfit = { scarf = true, hat = "crown" },
					})
					pet:Place(g.CFrame.identity)
					pet:Do("cheer")
					pet:Anchor("head")
					c:Advance(1 / 30)
					pet:Destroy()
				end
			end
			life(5)
			steps(c, 0.5)
			local folder = Critters.World.folder
			expect(#folder:GetDescendants()).toBe(0)
			t.Collect()
			-- What leaks grows in every round; what another test still loads comes once.
			local before, least, most = gcinfo(), math.huge, 0
			for _ = 1, 3 do
				life(100)
				steps(c, 0.5)
				expect(#folder:GetDescendants()).toBe(0)
				expect(#Critters.List()).toBe(0)
				t.Collect()
				local now = gcinfo()
				least, most, before = math.min(least, now - before), math.max(most, now - before), now
			end
			expect(least).toBeLessThan(300)
			expect(most).toBeLessThan(9000)
			Critters.Detach()
			expect(folder.Parent).toBe(nil)
		end)
	end)
end
