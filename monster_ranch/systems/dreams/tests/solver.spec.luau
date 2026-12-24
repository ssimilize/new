-- A thousand floors and more, each played through on paper: nobody ever stands in a room that he cannot do.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local function shared(name)
		return t.Shared("Dreams", name)
	end
	local Config = shared("Config")
	local Rooms, Troubles, Solver, Make =
		shared("Rooms"), shared("Troubles"), shared("Solver"), shared("Make")
	local Rng, Powers = t.Package("Rng"), t.Content("Powers")

	local STUFFS = { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }

	-- From the poorest team there can be (one kitten who can be a horse, one light) to the richest.
	local function kitOf(rng)
		local team = {}
		for index = 1, rng:Int(1, 3) do
			team[index] =
				{ hold = if index == 1 then rng:Int(1, 3) else rng:Int(0, 3), stuff = rng:Pick(STUFFS) }
		end
		return { lights = rng:Pick({ 1, 3, 4, 6, 8, 12 }), team = team, calls = {} }
	end

	local function dreamOf(seed)
		local rng = Rng.new(Rng.seed("spec", seed))
		return {
			seed = seed,
			place = "halls",
			trouble = Troubles.List[seed % #Troubles.List + 1].id,
			wish = "sock",
			kit = kitOf(rng),
		},
			rng:Int(1, 72),
			rng:Int(0, 3)
	end

	describe("Dreams, the generator and its solver", function()
		it("has a trouble for each of the twelve powers", function()
			expect(#Troubles.List).toBe(#Powers.List)
			for _, power in Powers.List do
				expect(Troubles.ById[power.id] ~= nil).toBe(true)
			end
			for _, trouble in Troubles.List do
				for _, room in trouble.likes do
					expect(Rooms.ById[room] ~= nil).toBe(true)
				end
			end
		end)

		it("builds 1,500 floors, and the team can do every room of them without a gift", function()
			local rooms, two, kinds = 0, 0, {}
			for seed = 1, 1500 do
				local dream, floor, door = dreamOf(seed)
				local made = Make.floor(dream, floor, door)
				local kit = {
					lights = math.min(dream.kit.lights, made.allows),
					team = dream.kit.team,
					calls = {},
				}
				for _, room in made.rooms do
					local count, sizes = Solver.answers(room, made.troubles, kit)
					if next(sizes) == nil then
						error(string.format("seed %d floor %d: nobody can do %s", seed, floor, room.id))
					end
					rooms += 1
					two += if count >= 2 or #(room.bodies or {}) > 1 then 1 else 0
					kinds[room.id] = (kinds[room.id] or 0) + 1
				end
			end
			local rare = {}
			for _, kind in Rooms.List do
				local share = (kinds[kind.id] or 0) / rooms
				if share < 0.015 then
					table.insert(rare, string.format("%s %.1f %%", kind.id, share * 100))
				end
			end
			if #rare > 0 or two / rooms < 0.8 then
				error(
					string.format(
						"two answers: %.1f %%; rare: %s",
						two / rooms * 100,
						table.concat(rare, ", ")
					)
				)
			end
		end)

		it("says the same on both sides, and something else for every seed and door", function()
			local dream = dreamOf(7)
			expect(Make.floor(dream, 2, 1)).toEqual(Make.floor(dream, 2, 1))
			local function read(made)
				local words = {}
				for _, room in made.rooms do
					table.insert(words, room.id .. room.turn)
				end
				return table.concat(words, " ")
			end
			local seen, count = {}, 0
			for seed = 1, 100 do
				dream.seed = seed
				local words = read(Make.floor(dream, 1))
				count += if seen[words] then 0 else 1
				seen[words] = true
			end
			expect(count > 80).toBe(true)
		end)

		it("never puts a room on another one, and stays inside its slot", function()
			local ROOM = Config.ROOM
			local function box(frame)
				local ax, az = Make.point(frame, -ROOM.wide / 2, 0)
				local bx, bz = Make.point(frame, ROOM.wide / 2, ROOM.long)
				return math.min(ax, bx), math.max(ax, bx), math.min(az, bz), math.max(az, bz)
			end
			for seed = 1, 400 do
				local made = Make.floor(dreamOf(seed), 1)
				for i, room in made.rooms do
					local a, b, c, d = box(room)
					expect(a >= -500 and b <= 500 and c >= -500 and d <= 500).toBe(true)
					for k = i + 1, #made.rooms do
						local e, f, g, h = box(made.rooms[k])
						if a < f - 0.1 and e < b - 0.1 and c < h - 0.1 and g < d - 0.1 then
							error(string.format("seed %d: room %d lies on room %d", seed, i, k))
						end
					end
				end
			end
		end)

		it("no stretch of nine floors is like another: first a trouble more, then fewer lights", function()
			local seen = {}
			for first = 1, 64, 9 do
				local laws, sum = #Make.troubles(dreamOf(1), first), 0
				for floor = first, first + 8 do
					expect(#Make.troubles(dreamOf(1), floor)).toBe(laws)
					sum += Make.allows(floor)
				end
				local key = laws .. " " .. Make.allows(first) .. " " .. sum
				expect(seen[key]).toBe(nil)
				seen[key] = true
			end
			expect(Make.allows(37)).toBe(8)
			expect(Make.allows(46)).toBe(4)
			expect(Make.allows(55)).toBe(3)
			expect(Make.allows(64)).toBe(1)
			expect(Make.allows(200)).toBe(1)
		end)

		it("no two floors of one dream are the same down to 72", function()
			for seed = 1, 12 do
				local dream, seen = dreamOf(seed), {}
				for floor = 1, 72 do
					local made = Make.floor(dream, floor, floor % 4)
					local key = { table.concat(made.troubles, ","), made.allows }
					for _, room in made.rooms do
						local names = {}
						for name, value in room do
							if name ~= "look" and type(value) ~= "table" then
								table.insert(names, name .. "=" .. tostring(value))
							end
						end
						table.sort(names)
						table.insert(key, table.concat(names, " "))
					end
					local all = table.concat(key, "|")
					if seen[all] then
						error(string.format("seed %d: floor %d is floor %d again", seed, floor, seen[all]))
					end
					seen[all] = floor
				end
			end
		end)

		it("finds the way back from the world into a room", function()
			for turn = 0, 3 do
				local frame = { x = 12, z = -40, turn = turn }
				local right, ahead = Make.inside(frame, Make.point(frame, 17, 60))
				expect(math.abs(right - 17) < 1e-6 and math.abs(ahead - 60) < 1e-6).toBe(true)
			end
		end)

		it("asks another question of the same gap when there are fewer lights", function()
			local room = { id = "gap", wide = 28, toy = { natural = 0, needs = 2 } }
			local team = {
				{ hold = 3, stuff = "jelly" },
				{ hold = 2, stuff = "jelly" },
				{ hold = 1, stuff = "jelly" },
			}
			local was
			for _, lights in { 12, 4, 3, 1 } do
				local count = #Solver.ways(room, {}, { lights = lights, team = team, calls = {} })
				expect(was == nil or count < was).toBe(true)
				was = count
			end
			expect(was).toBe(1) -- one light: leap, or stay
		end)
	end)
end
