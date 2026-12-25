-- Nobody gets into Umble while he sleeps round a ranch: whoever comes from wherever, as large as she likes, walking, running, hopping or
-- sliding, never has her body in the middle of one of his pieces. His pieces are taken as they lie, tilted; the walls of mount stand upright.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rest, Config = t.Shared("Home", "Rest"), t.Shared("Home", "Config")
	local Motion, Solids = t.Shared("Mount", "Motion"), t.Shared("Mount", "Solids")
	local DT, WAYS = 1 / 60, 24

	local function flat()
		return 0
	end
	local function meadow(walls)
		local solids = Solids.new()
		for _, one in walls do
			solids:Set(one.id, one.recipe, one.foot.X, one.foot.Y, one.foot.Z, one.yaw, 1, {})
		end
		return {
			ground = flat,
			floor = function(...)
				return solids:Floor(...)
			end,
			push = function(...)
				return solids:Push(...)
			end,
			roof = function(...)
				return solids:Roof(...)
			end,
		}
	end

	-- In him, and three studs of him on every side of her: his walls are upright and his pieces are tilted, so at the rim a stud or two may differ.
	local DEEP = 3
	local function deep(walls, x, y, z): string?
		local id = Rest.within(walls, x, y, z)
		for _, way in { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 } } do
			id = id and Rest.within(walls, x + way[1] * DEEP, y + way[2] * DEEP, z + way[3] * DEEP)
		end
		return id
	end

	describe("Home, his walls while he sleeps", function()
		it("has them where he lies: head, neck, both paws, three haunches, three pieces of tail", function()
			for _, step in Config.STEPS do
				local walls = Rest.walls(step.edge, flat)
				expect(#walls).toBe(11) -- the neck has two
				for _, one in walls do
					expect({ one.id, one.foot.Y < 2 }).toEqual({ one.id, true }) -- none hangs in the air: one would walk in under it
				end
			end
		end)

		for size = 0, 3 do
			it("lets nobody in who comes from any of 24 sides at size " .. size, function()
				local found = {}
				for _, step in { 1, 5, #Config.STEPS } do
					local edge = Config.STEPS[step].edge
					local walls = Rest.walls(edge, flat)
					local world = meadow(walls)
					for _, goal in walls do
						for way = 0, WAYS - 1 do
							local a = way / WAYS * 2 * math.pi
							local far = 90
							local x, z = goal.at.X + math.sin(a) * far, goal.at.Z + math.cos(a) * far
							if Rest.within(walls, x, 6, z, 30) then
								continue -- she cannot begin in him
							end
							local how = way % 4 -- walks, runs, hops, slides
							local me = Motion.new(x, 0, z, 0, size)
							if how == 3 then
								me.law = "slide"
							end
							local much = if how == 0 then 0.4 else 1
							for frame = 1, 60 * 8 do
								local dx, dz = goal.at.X - me.x, goal.at.Z - me.z
								local long = math.max(1, math.sqrt(dx * dx + dz * dz))
								Motion.step(me, {
									x = dx / long * much,
									z = dz / long * much,
									press = how == 2 and frame % 40 == 0,
									hold = how == 2 and frame % 40 < 20,
								}, DT, world)
								local id = deep(walls, me.x, me.y + me.tall * 0.5, me.z)
								if id then
									local key = id .. " step " .. step .. " how " .. how
									found[key] = (found[key] or 0) + 1
									break
								end
							end
						end
					end
				end
				expect(found).toEqual({})
			end)
		end

		it("lets whoever got into him all the same out again by herself, at every size", function()
			local stuck = {}
			for _, step in { 1, #Config.STEPS } do
				local walls = Rest.walls(Config.STEPS[step].edge, flat)
				local world = meadow(walls)
				for size = 0, 3 do
					for _, one in walls do -- a call, a ranch that comes down on her
						local me = Motion.new(one.at.X + 1, 0, one.at.Z + 2, 0, size)
						for _ = 1, 60 * 3 do
							Motion.step(me, { x = 0, z = 0, hold = false }, DT, world)
						end
						if deep(walls, me.x, me.y + me.tall * 0.5, me.z) then
							table.insert(stuck, one.id .. " size " .. size .. " step " .. step)
						end
					end
				end
			end
			expect(stuck).toEqual({})
		end)
	end)
end
