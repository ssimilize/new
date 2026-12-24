-- What the open world asks of a pet: any height with the same mesh, legs under somebody who is carried, the ground under who walks,
-- and no more memory for bodies than the device has.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local client, steps = Help.client, Help.steps

	local function pet(Critters, g, options)
		options.line, options.still = options.line or "staticat", true
		local one = Critters.New(options)
		one:Place(options.at or g.CFrame.identity)
		return one
	end

	describe("Critters: the open world", function()
		it("wears one mesh at every height from 2 to 150, whatever her form", function()
			local c, Critters, g = client()
			local meshes = Critters.World.meshes
			local one = pet(Critters, g, { form = 3, size = 2, detail = "full" })
			steps(c, 0.4, 30)
			local count = select(2, meshes:Weight())
			local template = meshes.ready[one.name]
			local part, share = one.mesh, nil
			for _, studs in { 2, 8, 26, 96, 150 } do
				one:Resize(studs, 0)
				c.world.workspace.CurrentCamera.CFrame = g.CFrame.new(0, studs, studs * 3)
				steps(c, 0.2, 30)
				expect(one.height).toBe(studs)
				expect(one.mesh == part).toBe(true)
				-- What is seen is as high as she is said to be, and stands on the ground.
				local low, high = math.huge, -math.huge
				for _, point in one.puppet:Outline() do
					low, high = math.min(low, point.Y), math.max(high, point.Y)
				end
				expect(math.abs(low) / studs).toBeLessThan(0.06)
				share = share or high / studs
				expect(math.abs(high / studs - share)).toBeLessThan(0.05)
				local _, room = one:Bounds()
				expect(room.Y > studs * 0.7 and room.Y < studs * 1.6).toBe(true)
			end
			expect(select(2, meshes:Weight())).toBe(count)
			expect(meshes.ready[one.name] == template).toBe(true)
			expect(Help.problems(c)).toBe("")
			Critters.Detach()
		end)

		it(
			"in a crowd on a weak phone, full bodies are for those who matter; tails go, the rest stay light",
			function()
				local prefs = { Quality = 1, Motion = true, Effects = true }
				local c, Critters, g = client(prefs)
				local world = Critters.World
				world.limits = {
					{ full = 9, light = 14, crowd = 60, named = 8, mb = 500, keep = 4, idle = 20 },
					{ full = 9, light = 60, mb = 500, keep = 4, idle = 20 },
					{ full = 9, light = 60, mb = 500, keep = 4, idle = 20 },
				}
				c.world.workspace.CurrentCamera.CFrame = g.CFrame.new(0, 10, 40)
				local function add(x: number, z: number, options)
					options.form, options.size, options.at = 1, options.size or 8, g.CFrame.new(x, 0, z)
					return pet(Critters, g, options)
				end
				local mine = add(0, 0, { own = true })
				local foe = add(6, 0, { own = false, role = "close" })
				local riders, many = {}, {}
				for i = 1, 5 do
					riders[i] = add(-10 - i * 4, -i * 6, { own = false, role = "ridden" })
				end
				local tail = add(-8, 0, { own = false, role = "tail" })
				local near = add(3, 12, { own = false }) -- nobody special, though she stands in front of the camera
				local hill = add(40, -400, { own = false, role = "hill", size = 90 })
				for i = 1, 4 do
					many[i] = add(i * 5 - 10, -20, { own = false })
				end
				steps(c, 1, 30)
				expect(world.crowd).toBe(false) -- thirteen are no crowd
				expect(near.level).toBe("full")
				expect(tail.level ~= "off").toBe(true)
				for i = 5, 24 do
					many[i] = add(i * 3 - 40, -30, { own = false })
				end
				steps(c, 1, 30)
				expect(world.crowd).toBe(true)
				for index, one in { mine, foe, riders[1], riders[2], riders[3] } do
					if one.level ~= "full" then
						error(
							string.format(
								"%d is %s, %.0f px, %.0f away",
								index,
								one.level,
								one.pixels,
								one.range
							)
						)
					end
				end
				for _, one in { riders[4], riders[5], near, hill, many[1], many[24] } do
					expect(one.level).toBe("light")
				end
				expect(tail.level).toBe("off")
				-- What 38 bodies cost the weakest phone: writes to bones and parts, a frame.
				Critters.Stats() -- counts from zero
				steps(c, 1, 30)
				local writes = Critters.Stats().writes / 30
				if writes > 450 then
					error(string.format("%.0f writes a frame", writes))
				end
				near:Role("close")
				steps(c, 0.5, 30)
				expect(near.level).toBe("full")
				prefs.Quality = 3 -- a PC draws everybody as before
				steps(c, 0.5, 30)
				expect(world.crowd).toBe(false)
				expect(tail.level ~= "off").toBe(true)
				Critters.Detach()
			end
		)

		it("runs with her legs while somebody else carries her", function()
			local c, Critters, g = client()
			local one = pet(Critters, g, { form = 2, size = 8, detail = "full" })
			steps(c, 0.4, 30)
			local walk, run = one:Speeds()
			expect(walk > 3 and run > walk).toBe(true)
			local z = 0
			local function ride(speed: number)
				steps(c, 0.5, 30, function()
					z -= speed / 30
					one:Drive(speed, 0)
					one:Place(g.CFrame.new(0, 0, z))
				end)
			end
			ride(run)
			expect(one.gait).toBe(1)
			expect(one.body.run).toBe(1)
			expect(one.puppet.player.speedNow > 1).toBe(true)
			ride(0)
			expect(one.gait).toBe(0)
			-- She looks behind her without turning away under her rider.
			one:LookAt(g.Vector3.new(0, 3, z + 40))
			ride(0)
			expect(one.place.LookVector.Z).toBeLessThan(-0.99)
			one:Drive(nil)
			one:LookAt(nil)
			one:WalkTo(g.Vector3.new(0, 0, z - 6))
			steps(c, 0.5, 30)
			expect(one.place.Position.Z).toBeLessThan(z - 0.5)
			Critters.Detach()
		end)

		it("keeps who walks on the ground of the world", function()
			local c, Critters, g = client()
			local function height(x: number, z: number): number?
				return if x > 60 then nil else 3 * math.sin(z / 9) + x * 0.2
			end
			Critters.Floor(height)
			local one = pet(Critters, g, { form = 2, size = 6, detail = "full" })
			local handle = one:WalkTo(g.Vector3.new(10, 0, -40), { speed = "run" })
			local worst, leaned = 0, 0
			steps(c, 6, 30, function()
				local at = one.place.Position
				if one.speed > 0 then
					worst = math.max(worst, math.abs(at.Y - (height(at.X, at.Z) :: number)))
					leaned = math.max(leaned, math.abs(one.place.LookVector.Y))
				end
			end)
			expect(handle.Done).toBe(true)
			expect(worst).toBeLessThan(0.001)
			expect(leaned > 0.05 and leaned < 0.45).toBe(true)
			-- Where the world knows no ground (a dream, a ring in the sky) she goes to the height she was told.
			one:Place(g.CFrame.new(70, 50, 0))
			one:WalkTo(g.Vector3.new(80, 52, 0), { speed = "run" })
			steps(c, 4, 30)
			expect(math.abs(one.place.Position.Y - 52)).toBeLessThan(0.01)
			Critters.Detach()
		end)

		it(
			"gives nobody new a full body when the memory for them is full, and drops what nobody wears",
			function()
				local c, Critters, g = client()
				local world = Critters.World
				local meshes = world.meshes
				world.limits = {
					{ full = 9, light = 9, mb = 1, keep = 4, idle = 20 },
					{ full = 9, light = 9, mb = 1, keep = 4, idle = 20 },
					{ full = 9, light = 9, mb = 1, keep = 4, idle = 20 },
				}
				local first = pet(Critters, g, { form = 1, size = 12 })
				steps(c, 1, 30)
				local second = pet(Critters, g, { form = 2, size = 12, at = g.CFrame.new(8, 0, 0) })
				steps(c, 1, 30)
				expect(Critters.Stats().mb > 1).toBe(true)
				expect(first.mesh ~= nil and second.mesh ~= nil).toBe(true)
				expect(second.level).toBe("light")
				expect(meshes:Has(second.name, false)).toBe(false)
				-- Room again: she gets hers.
				world.limits[3].mb = 100
				steps(c, 1, 30)
				expect(second.level).toBe("full")
				-- What nobody wears goes at once when it is tight.
				world.limits[3].mb = 1
				local name = second.name
				second:Destroy()
				meshes.asked[name] -= 6
				world.tidyIn = 0
				steps(c, 0.1, 30)
				expect(meshes:Has(name, false)).toBe(false)
				expect(first.mesh ~= nil).toBe(true)
				Critters.Detach()
			end
		)
	end)
end
