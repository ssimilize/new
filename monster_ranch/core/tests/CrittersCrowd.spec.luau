-- The old game (the open world: CrittersWild, "in a crowd"). Many pets with bodies from the workshop at once: 20 of her own, 12 of the neighbours, six giants on the plank.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	describe("Critters: a crowd from the workshop", function()
		it(
			"keeps the number of poses and writes a frame, on every quality, and nobody stands still",
			function()
				local told, bad = {}, false
				for quality, most in
					{ { poses = 4, writes = 330 }, { poses = 8, writes = 360 }, { poses = 14, writes = 460 } }
				do
					local h = t.TestKernel.new({ systems = {} })
					local c = t.ClientHarness.new(h, h:Join(), { noBoot = true, set = "sky" })
					local g = c.globals
					local Critters = c:require(c.core.Critters)
					Critters.Attach({
						Steps = c:require(c.core.Steps).new(),
						Prefs = { Quality = quality, Motion = true, Effects = true },
						Core = {},
						Player = c.localPlayer,
					})
					c.world.workspace.CurrentCamera.CFrame = g.CFrame.new(0, 9, 34)
					local pets, posed, now = {}, {}, {}
					local function add(options, x: number, z: number)
						local pet = Critters.New(options)
						pet:Place(g.CFrame.new(x, 0, z))
						local pose = pet._pose
						pet._pose = function(self, dt)
							posed[self] = (posed[self] or 0) + 1
							table.insert(now, self)
							return pose(self, dt)
						end
						table.insert(pets, pet)
					end
					for i = 1, 20 do
						add(
							{ line = "staticat", form = i % 3 + 1, size = 2.5 + i % 4, own = true },
							(i % 7) * 5 - 15,
							-(i // 7) * 6
						)
					end
					for i = 1, 12 do
						add(
							{ line = "staticat", form = i % 3 + 1, size = 3 },
							(i % 6) * 6 - 15,
							-40 - (i // 6) * 6
						)
					end
					for i = 1, 6 do
						add({ line = "staticat", form = 4, size = 22 }, i * 24 - 84, -120)
					end
					c:Advance(1.5, 1 / 30)
					Critters.Stats()
					table.clear(posed)
					local worst, frames, total = 0, 48, 0
					-- Counted for each step: the harness adds an empty one to every frame.
					local world = Critters.World
					local step = world._step
					world._step = function(self, dt)
						table.clear(now)
						step(self, dt)
						worst = math.max(worst, #now)
						total += #now
					end
					for f = 1, frames do
						if f % 24 == 1 then
							for i, pet in pets do
								if i % 3 == 0 then
									pet:WalkTo(
										pet.place.Position
											+ g.Vector3.new(math.sin(i + f) * 9, 0, math.cos(i) * 5)
									)
								end
							end
						end
						c:Advance(1 / 60, 1 / 60)
					end
					local stats = Critters.Stats()
					local large, slow = 0, 99
					for _, pet in pets do
						-- (the two largest are posed in every frame, whatever the limit says: World:_step)
						if (pet.first or pet.pixels >= 260) and pet.level ~= "off" then
							large += 1
						end
						if pet.level ~= "off" then
							slow = math.min(slow, (posed[pet] or 0) / (frames / 60))
						end
					end
					local writes = stats.writes / frames
					-- Six times a second is the least that still looks like movement, far away.
					if worst > most.poses + large or writes > most.writes or slow < 6 then
						bad = true
					end
					local text =
						"quality %d: %.1f poses a frame (worst %d, %d large), %.0f writes, slowest %.1f a second, %d + %d shown"
					table.insert(
						told,
						string.format(
							text,
							quality,
							total / frames,
							worst,
							large,
							writes,
							slow,
							stats.full,
							stats.light
						)
					)
					Critters.Detach()
				end
				expect(if bad then table.concat(told, "; ") else "").toBe("")
			end
		)
	end)
end
