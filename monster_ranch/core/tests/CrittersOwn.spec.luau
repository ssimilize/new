-- What only a line of the workshop can do: its own moves, its own evolution, its drawn effects (Sparks, Stories).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local client, steps, problems = Help.client, Help.steps, Help.problems

	local function count(c): number
		return #c.world.workspace:GetDescendants()
	end

	local function sparks(c): number
		local home = c.world.workspace:FindFirstChild("Sparks", true)
		return if home then #home:GetChildren() else 0
	end

	describe("Critters: moves only her line has", function()
		it("plays every one of them to the end and stands on her feet again", function()
			local c, Critters, g = client()
			for form = 1, 4 do
				local pet =
					Critters.New({ line = "staticat", form = form, size = 4, own = true, still = true })
				pet:Place(g.CFrame.new())
				steps(c, 1)
				local tricks = pet:Tricks()
				expect(#tricks >= 3).toBe(true)
				for _, name in tricks do
					local handle = pet:Own(name)
					expect(pet:Doing()).toBe("own")
					expect(pet.puppet.own == nil).toBe(true)
					steps(c, 0.2)
					expect(pet.puppet.own.name).toBe(name)
					steps(c, 9 / (pet.pace * pet.mood.quick), 30)
					expect(handle.Done).toBe(true)
					expect(handle.Cut == true).toBe(false)
					expect(pet:Doing() == nil).toBe(true)
					expect(pet.puppet.player.pose.ry or 0).toBeCloseTo(0, 1)
				end
				pet:Destroy()
			end
			expect(problems(c)).toBe("")
		end)

		it(
			"lets a part of her own grow, shrink and go (Mossbun's garden, her channel size_garden)",
			function()
				local c, Critters, g = client()
				local pet = Critters.New({
					line = "mossbun",
					form = 3,
					size = 4,
					own = true,
					still = true,
					detail = "full",
				})
				pet:Place(g.CFrame.new())
				steps(c, 1)
				local function garden()
					for _, one in pet.puppet.rigid do
						if one.name == "garden" then
							return one
						end
					end
					return nil
				end
				local one = garden()
				expect(one ~= nil).toBe(true)
				local rest = one.size * pet.body.k
				local low, high = 9, 0
				for _, name in pet:Tricks() do
					pet:Own(name)
					for _ = 1, 240 do
						steps(c, 1 / 20, 20)
						if one.part.Transparency < 1 then
							local as = one.part.Size.Y / rest.Y
							low, high = math.min(low, as), math.max(high, as)
						end
						if pet:Doing() == nil then
							break
						end
					end
				end
				expect(low < 0.75).toBe(true) -- she shears it off ...
				expect(high > 1.2 and high < 2).toBe(true) -- ... and it grows back with a jump
				steps(c, 1)
				expect(one.part.Transparency).toBe(0)
				expect(math.abs(one.part.Size.Y / rest.Y - 1) < 0.1).toBe(true)
				-- a body that has just hatched begins without it
				pet.puppet.player.pose.size_garden = -1
				pet.puppet:Put()
				expect(one.part.Transparency).toBe(1)
				pet:Destroy()
				expect(problems(c)).toBe("")
			end
		)

		it(
			"shows what lasts the very first time as well: Inklet turned into a blot is a blot, not nothing",
			function()
				local c, Critters, g = client()
				local pet = Critters.New({
					line = "inklet",
					form = 1,
					size = 4,
					own = true,
					still = true,
					detail = "full",
				})
				pet:Place(g.CFrame.new())
				steps(c, 1)
				pet:Own("blot")
				steps(c, 1.5)
				local home = c.world.workspace:FindFirstChild("Sparks", true)
				expect(home ~= nil and home:FindFirstChild("inklet_blot") ~= nil).toBe(true)
				pet:Destroy()
				steps(c, 1)
				expect(home:FindFirstChild("inklet_blot") == nil).toBe(true)
				expect(problems(c)).toBe("")
			end
		)

		it("goes through them in turn, and a body without any does a trick instead", function()
			local c, Critters = client()
			local kitten = Critters.New({ line = "staticat", form = 2, size = 4, still = true })
			steps(c, 1)
			local seen = {}
			for _ = 1, #kitten:Tricks() do
				kitten:Own()
				steps(c, 0.2)
				seen[kitten.puppet.own.name] = true
			end
			for _, name in kitten:Tricks() do
				expect(seen[name]).toBe(true)
			end
			kitten:Own("nothing of that name")
			expect(kitten:Doing()).toBe("trick")
			local line, form = Help.lineOf(c, "fox")
			local fox = Critters.New({ line = line, form = form, size = 4, still = true })
			steps(c, 0.3)
			fox:Own()
			expect(fox:Doing()).toBe("trick")
			expect(#fox:Tricks()).toBe(0)
			expect(problems(c)).toBe("")
		end)

		it("comes to them by herself, but not in a pile and not when motion is off", function()
			local c, Critters, g, kernel = client()
			local pet = Critters.New({ line = "staticat", form = 1, size = 4, own = true })
			pet:Place(g.CFrame.new())
			local own, was = 0, nil
			local function watch()
				local now = pet:Doing()
				if now == "own" and was ~= "own" then
					own += 1
				end
				was = now
			end
			steps(c, 90, 20, watch)
			expect(own >= 2).toBe(true)
			local other = Critters.New({ line = "staticat", form = 1, size = 4, still = true })
			other:Place(g.CFrame.new(2, 0, 0))
			steps(c, 8, 20)
			own, was = 0, "own"
			steps(c, 40, 20, watch)
			expect(own).toBe(0)
			other:Destroy()
			kernel.Prefs.Motion = false
			steps(c, 40, 20, watch)
			expect(own).toBe(0)
		end)
	end)

	describe("Critters: the storm that makes her bigger", function()
		it("swallows her, bursts on time into the next form, and leaves nothing behind", function()
			local c, Critters, g = client()
			local grown = 0
			for form = 1, 3 do
				local pet =
					Critters.New({ line = "staticat", form = form, kg = 100, own = true, still = true })
				pet:Place(g.CFrame.new())
				steps(c, 2)
				-- The next body is there already, as in play, where feeding her takes a while.
				Critters.Preload("staticat", form + 1)
				steps(c, 4)
				local before = count(c)
				local burst, at, clock = nil, nil, 0
				pet:Evolve(form + 1, {
					seconds = 6,
					kg = 160,
					onBurst = function()
						burst, at = pet.form, clock
					end,
				})
				local largest = 0
				steps(c, 7, 60, function()
					clock += 1 / 60
					for _, one in pet.puppet.rigid do
						if one.name == "cloud" and clock < 4.4 then
							largest = math.max(largest, one.part.Size.X)
						end
					end
				end)
				expect(burst).toBe(form + 1)
				expect(at > 4.3 and at < 4.6).toBe(true)
				expect(largest > pet.height * 0.9).toBe(true) -- she has room in it
				expect(pet.show == nil).toBe(true)
				steps(c, 14)
				expect(pet.puppet.player.extra == nil).toBe(true)
				expect(pet.puppet.solver.fallen == nil).toBe(true)
				expect(sparks(c)).toBe(0)
				grown = math.max(grown, count(c) - before)
				pet:Destroy()
			end
			-- Another form has a few more or less bones and drawings, never a heap.
			expect(grown < 60).toBe(true)
			expect(problems(c)).toBe("")
		end)

		it("waits for a body that is not there yet instead of bursting into an egg", function()
			local c, Critters = client()
			local pet = Critters.New({ line = "staticat", form = 1, kg = 60, own = true, still = true })
			steps(c, 3)
			local mesh
			local eggs = 0
			pet:Evolve(2, {
				seconds = 2,
				onBurst = function()
					mesh = pet.mesh
				end,
			})
			steps(c, 7, 60, function()
				eggs += if pet.egg then 1 else 0
			end)
			expect(mesh ~= nil).toBe(true)
			expect(eggs).toBe(0)
			expect(pet.form).toBe(2)
		end)

		it("bursts into her light copy when the full body takes long, and gets the full one later", function()
			local c, Critters = client()
			local pet = Critters.New({
				line = "staticat",
				form = 1,
				kg = 60,
				own = true,
				still = true,
				detail = "full",
			})
			steps(c, 3)
			local meshes = pet.world.meshes
			local late, light, eggs = {}, nil, 0
			function meshes:Get(form: string, small: boolean, fn: any): any
				if form ~= pet.name and not small then
					late.form = form
				end
				if form == late.form and not small then
					table.insert(late, fn or function() end)
					return nil -- the full one is still on its way
				end
				return getmetatable(self).Get(self, form, small, fn)
			end
			pet:Evolve(2, {
				seconds = 2,
				onBurst = function()
					light = pet.mesh ~= nil and pet.light
				end,
			})
			steps(c, 9, 60, function()
				eggs += if pet.egg then 1 else 0
			end)
			expect(pet.form).toBe(2)
			expect(light).toBe(true)
			expect(eggs).toBe(0)
			meshes.Get = nil
			for _, fn in late do
				if typeof(fn) == "function" then
					local body = meshes:Get(pet.name, false, fn)
					if body then
						fn(body)
					end
				end
			end
			steps(c, 6)
			expect(pet.mesh ~= nil and pet.light == false).toBe(true)
		end)

		it("can be cut short at any moment", function()
			local c, Critters = client()
			for _, after in { 0.1, 1, 2.2, 3.4, 4.6 } do
				local pet = Critters.New({ line = "staticat", form = 1, kg = 60, own = true, still = true })
				steps(c, 1)
				local handle = pet:Evolve(2, { seconds = 6 })
				steps(c, after)
				handle:Stop()
				expect(pet.form).toBe(2)
				steps(c, 2)
				expect(pet.puppet.player.extra == nil).toBe(true)
				pet:Evolve(3, { seconds = 6 })
				steps(c, after)
				pet:Destroy()
			end
			steps(c, 2)
			expect(problems(c)).toBe("")
		end)
	end)

	describe("Critters: drawn effects", function()
		it("what lies flat lies on the grass, not under it", function()
			local c, Critters, g = client()
			local pet = Critters.New({ line = "bubblin", form = 2, size = 4, own = true, still = true })
			pet:Place(g.CFrame.identity)
			steps(c, 3)
			pet:Own("geyser") -- the first one orders the drawings
			steps(c, 4)
			local fx = pet.world.sparks.fx
			local o = fx:Add("wave", { at = g.Vector3.new(0, 0.01, 0), flat = true, size = 1, life = 2 })
			steps(c, 0.2)
			expect(o.part ~= nil and o.part.CFrame.Position.Y > 0.09).toBe(true)
			pet:Destroy()
			steps(c, 1)
			expect(problems(c)).toBe("")
		end)

		it("lets nothing of her hang in the air when she goes in the middle of a trick", function()
			local c, Critters, g = client()
			-- What is in the air: all of it, or only what holds on to a pet and never ends by itself.
			local function air(pet, held: boolean): string
				local out = {}
				for _, o in pet.world.sparks.fx.live do
					if not held or o.follow or o.life > 100 then
						table.insert(out, `{o.name} {o.t} of {o.life}`)
					end
				end
				return table.concat(out, ", ")
			end
			-- The first one only orders the drawings.
			for round = 1, 2 do
				local pet = Critters.New({ line = "bubblin", form = 2, size = 4, own = true, still = true })
				pet:Place(g.CFrame.new(0, 0, -14))
				steps(c, 3)
				pet:Own("geyser")
				steps(c, 2.6)
				if round == 2 then
					expect(air(pet, true) ~= "").toBe(true)
				end
				pet:Destroy()
				steps(c, 0.4)
				expect(air(pet, true)).toBe("")
				steps(c, 5) -- drops fall, the puddle dries
				expect(air(pet, false)).toBe("")
			end
			expect(problems(c)).toBe("")
		end)

		it("never has more in the air than the quality allows, and goes with the critters", function()
			for quality, most in { 24, 60, 110 } do
				local c, Critters, g = client({ Quality = quality, Motion = true, Effects = true })
				local pets = {}
				for i = 1, 4 do
					pets[i] =
						Critters.New({ line = "staticat", form = 4, size = 8, own = true, still = true })
					pets[i]:Place(g.CFrame.new(i * 9 - 22, 0, -20))
				end
				steps(c, 4, 30)
				local top = 0
				for _, pet in pets do
					pet:Own("drumsolo")
				end
				steps(c, 7, 30, function()
					top = math.max(top, sparks(c))
				end)
				expect(top > 5 and top <= most).toBe(true)
				Critters.Detach()
				expect(c.world.workspace:FindFirstChild("Sparks", true) == nil).toBe(true)
				expect(problems(c)).toBe("")
			end
		end)
	end)
end
