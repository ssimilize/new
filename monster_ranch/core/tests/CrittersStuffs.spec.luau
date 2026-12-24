-- What a monster is made of: the option `stuff` of Critters, the bodies Meshes makes of it, how each stuff moves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local client, steps, problems = Help.client, Help.steps, Help.problems

	-- The recipes are looked at in pictures; here a body of a stuff is the plain light one with a name on it.
	local function quick(c)
		local Stuffs = c:require(c.core.Critters.Stuffs)
		local make = Stuffs.make
		local made = {}
		-- How long a body takes is looked at in Studio; here nobody waits for it frame by frame.
		c:require(c.core.Cover).Share = function()
			return 0.05
		end
		Stuffs.make = function(line, stage, dress, far, rest, slices)
			table.insert(made, { form = line .. "/" .. stage, stuff = dress.key, far = far, slices = slices })
			rest()
			return make(line, stage, dress, far, rest, slices)
		end
		return made
	end

	describe("Critters: made of a stuff", function()
		it("wears the body of its stuff instead of the plain one, and shares it", function()
			local c, Critters, g = client()
			local made = quick(c)
			local pets = {}
			for i = 1, 3 do
				pets[i] = Critters.New({
					line = "staticat",
					form = 1,
					stuff = "jelly",
					size = 4,
					still = true,
					detail = "full",
				})
				pets[i]:Place(g.CFrame.new(i * 5, 0, 0))
			end
			expect(pets[1].mesh == nil).toBe(true) -- a soft egg, never the wrong stuff
			steps(c, 3)
			expect(#made).toBe(2) -- the light copy and the full one, once for all three
			for _, pet in pets do
				expect(pet.worn.key).toBe("jelly")
				expect(pet.light).toBe(false)
			end
			local meshes = Critters.World.meshes
			expect(meshes:Has("staticat/1", false)).toBe(false)
			expect(meshes:Has("staticat/1", false, pets[1].dress)).toBe(true)
			expect(problems(c)).toBe("")
		end)

		it("changes its stuff, and keeps the old body until the new one is there", function()
			local c, Critters, g = client()
			quick(c)
			local pet = Critters.New({ line = "staticat", form = 1, size = 4, still = true, detail = "full" })
			pet:Place(g.CFrame.new())
			steps(c, 2)
			local old = pet.mesh
			expect(old ~= nil and pet.worn == nil and pet.manner == nil).toBe(true)
			pet:Stuff("moon")
			expect(pet.mesh == old).toBe(true)
			steps(c, 2)
			expect(pet.worn.stuff).toBe("moon")
			expect(pet.mesh ~= old).toBe(true)
			local slow = pet.pace
			local moon, plain = pet.mesh, pet.mesh.TextureContent
			pet:Coat("golden")
			steps(c, 2)
			expect(pet.mesh == moon).toBe(true) -- the same body in other colours
			expect(pet.looks.painted and pet.mesh.TextureContent ~= plain).toBe(true)
			pet:Coat(nil):Stuff(nil)
			steps(c, 2)
			expect(pet.worn == nil and pet.manner == nil).toBe(true)
			expect(pet.pace > slow).toBe(true)
			expect(problems(c)).toBe("")
		end)

		it("leaves a line alone that the workshop made of that very stuff, and moves it so", function()
			local c, Critters, g = client()
			local made = quick(c)
			local pet = Critters.New({
				line = "staticat",
				form = 1,
				stuff = "ink",
				size = 4,
				still = true,
				detail = "full",
			})
			pet:Place(g.CFrame.new())
			steps(c, 2)
			expect(#made).toBe(0)
			expect(pet.worn == nil).toBe(true)
			expect(pet.manner.stuff).toBe("ink")
			pet:Stuff(nil)
			expect(pet.manner == nil).toBe(true)
			expect(problems(c)).toBe("")
		end)

		it("makes no body that nobody waits for any more", function()
			local c, Critters, g = client()
			local made = quick(c)
			for _, stuff in { "fluff", "clay", "foil", "film" } do
				local pet =
					Critters.New({ line = "staticat", form = 2, stuff = stuff, size = 4, still = true })
				pet:Place(g.CFrame.new())
				pet:Destroy()
			end
			local last =
				Critters.New({ line = "staticat", form = 2, stuff = "plush", size = 4, still = true })
			last:Place(g.CFrame.new())
			steps(c, 3)
			expect(last.worn.key).toBe("plush")
			for _, one in made do
				expect(one.stuff == "plush" or one.stuff == "fluff").toBe(true) -- the first one had begun
			end
			expect(problems(c)).toBe("")
		end)

		it("keeps nobody who has left while her body was still on its way", function()
			local c, Critters, g = client()
			local meshes = Critters.World.meshes
			local pets = {}
			for i, stuff in { false, "clay", "clay", false } do
				local pet = Critters.New({
					line = "staticat",
					form = 3,
					stuff = stuff or nil,
					size = 4,
					still = true,
					detail = "full",
				})
				pet:Place(g.CFrame.new(i * 4, 0, 0))
				pets[i] = pet
			end
			local function count(): number
				local n = 0
				for key, list in meshes.waiting do
					n += #list
					for critter in meshes.jobs[key].who do
						expect(critter.gone).toBe(false)
					end
				end
				return n
			end
			expect(count()).toBe(8) -- the light copy and the full one, for each of them
			pets[1]:_fetch()
			expect(count()).toBe(8) -- who asks again does not stand in the line twice
			for i, pet in pets do
				pet:Destroy()
				expect(count()).toBe(8 - i * 2)
			end
			expect(problems(c)).toBe("")
		end)

		it("is dipped into a bath: from the feet up, and nothing is left of it", function()
			local c, Critters, g = client()
			quick(c)
			local pet = Critters.New({ line = "staticat", form = 2, size = 4, still = true, detail = "full" })
			pet:Place(g.CFrame.new())
			steps(c, 2)
			local before = #pet.model:GetChildren()
			local handle = pet:Bathe("jelly", 1)
			local levels, old, new = {}, 0, 0
			local function look()
				local bath = pet.bath
				if bath and bath.level and levels[#levels] ~= bath.level then
					table.insert(levels, bath.level)
				end
				if bath and bath.running and not bath.dry and bath.level == 5 then
					old, new = 0, 0
					for _, one in pet.puppet.parts do
						if one.part.Transparency < 1 then
							old += if one.next then 0 else 1
							new += if one.next then 1 else 0
							expect((one.band <= 5) == one.next).toBe(true)
						end
					end
				end
			end
			for _ = 1, 40 do
				steps(c, 0.5, 60, look)
				if handle.Done then
					break
				end
			end
			expect(old > 0 and new > 0).toBe(true)
			expect(levels[1]).toBe(0)
			expect(levels[#levels] >= 10).toBe(true)
			expect(handle.Done and not handle.Cut).toBe(true)
			expect(pet.bath == nil).toBe(true)
			expect(pet.worn.key).toBe("jelly")
			expect(pet.manner.stuff).toBe("jelly")
			expect(#pet.model:GetChildren() <= before + 1).toBe(true)
			expect(Critters.World.meshes:Has("staticat/2", false, pet.dress)).toBe(true)
			for key in Critters.World.meshes.ready do
				expect(string.find(key, "slices") == nil).toBe(true)
			end
			expect(problems(c)).toBe("")
		end)

		it("gets what it asked for when a bath is cut short", function()
			local c, Critters, g = client()
			quick(c)
			for i = 1, 3 do
				local pet =
					Critters.New({ line = "staticat", form = 1, size = 4, still = true, detail = "full" })
				pet:Place(g.CFrame.new())
				steps(c, 2)
				local handle = pet:Bathe("foil")
				local waited = 0
				while waited < 20 and not (pet.bath and pet.bath.running) and i > 1 do
					steps(c, 0.1)
					waited += 0.1
				end
				if i == 3 then
					handle:Stop()
				else
					pet.detail = "light"
				end
				steps(c, 3)
				expect(handle.Done and handle.Cut).toBe(true)
				expect(pet.worn.key).toBe("foil")
				expect(pet.mesh ~= nil and pet.bath == nil).toBe(true)
				pet:Destroy()
			end
			expect(problems(c)).toBe("")
		end)

		it("moves as its stuff does and stands still again", function()
			local c, Critters, g = client()
			quick(c)
			local far = {}
			for _, row in t.Content("Stuffs").List do
				local pet = Critters.New({
					line = "staticat",
					form = 1,
					stuff = row.id,
					size = 4,
					still = true,
					detail = "full",
				})
				pet:Place(g.CFrame.new())
				steps(c, 1.5)
				expect(pet.manner ~= nil).toBe(true)
				pet:WalkTo(g.Vector3.new(0, 0, -12))
				local most = 0
				steps(c, 2, 60, function()
					most = math.max(most, pet.manner.sway.Magnitude, math.abs(pet.squashX))
				end)
				far[row.id] = most
				expect(most < 0.75).toBe(true)
				pet:Stop()
				pet:Squash(0.4)
				local low = 0
				steps(c, 0.3, 60, function()
					low = math.min(low, pet.squashX)
				end)
				expect(low < -0.01).toBe(true)
				steps(c, 6)
				expect(math.abs(pet.squashX)).toBeLessThan(0.02)
				expect(pet.manner.sway.Magnitude).toBeLessThan(0.05)
				expect(pet.manner.lift).toBeLessThan(0.1)
				pet:Destroy()
			end
			expect(far.jelly > far.clay).toBe(true)
			-- A finger from the front: what gives way gives way to the back, and all of them are dented.
			for _, stuff in { "jelly", "foil", "clay", false } do
				local pet = Critters.New({
					line = "staticat",
					form = 1,
					stuff = stuff or nil,
					size = 4,
					still = true,
					detail = "full",
				})
				pet:Place(g.CFrame.new())
				steps(c, 1.5)
				pet:Poke(g.Vector3.new(0, 0, -6), 1)
				steps(c, 0.08)
				expect(pet.squashX < 0).toBe(true)
				if stuff == "jelly" or stuff == "foil" then
					expect(pet.manner.sway.Z).toBeGreaterThan(0.003)
				end
				pet:Destroy()
			end
			expect(problems(c)).toBe("")
		end)
	end)
end
