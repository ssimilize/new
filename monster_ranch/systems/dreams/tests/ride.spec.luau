-- A bot rides every room with the real movement (system mount): each plain answer of the solver gets through, and what is no answer does not.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local function shared(name)
		return t.Shared("Dreams", name)
	end
	local Config, Rooms, Ground, Judge, Make, Places =
		shared("Config"), shared("Rooms"), shared("Ground"), shared("Judge"), shared("Make"), shared("Places")
	local Motion, Feel = t.Shared("Mount", "Motion"), t.Shared("Mount", "Config")
	local Rng = t.Package("Rng")
	local LONG, HIGH = Config.ROOM.long, Config.HIGH
	Feel.BOUNCE["dream/cushion"] = Feel.BOUNCE["dream/cushion"] or { 0.85, 2 } -- until riding has the row

	-- One room between a start and the doors, turned any way.
	local function lay(id, seed)
		local rng = Rng.new(seed)
		local room = Rooms.make(id, rng, rng:Next())
		room.look, room.index, room.bend = rng:Int(1, 1e9), 1, 0
		room.x, room.z, room.turn = 0, 85, seed % 4
		local function frame(ahead)
			local x, z = Make.point(room, 0, ahead)
			return { x = x, z = z, turn = room.turn }
		end
		local made = { floor = 1, rooms = { room }, start = frame(-40), doors = frame(LONG + 40) }
		return room, Ground.new(made, Places.List[seed % #Places.List + 1])
	end

	-- Where a clever child would go: { right, ahead } one after the other.
	local function path(room, ground, size, way)
		local list = {}
		if room.id == "crack" and size < 3 then
			local hole = ground:Of("hole")[1].item.right
			list = { { hole, 80 }, { hole, 105 } }
		elseif room.id == "gust" and size == 0 then
			local groove = ground:Of("wind")[1].item.groove
			list = { { groove, 20 }, { groove, 150 } }
		elseif room.id == "maze" and size < 2 then
			for index = 1, 4 do
				local row = {}
				for _, one in ground:Of("paper") do
					if one.item.row == index then
						table.insert(row, one.item)
					end
				end
				local ahead = row[1].ahead
				local right
				if size == 0 then
					right = row[3].right
				else
					right = if row[1].right - row[1].wide / 2 > -79 then -68 else 68
				end
				table.insert(list, { right, ahead - 12 })
				table.insert(list, { right, ahead + 6 })
			end
		elseif way.grow and room.toy.natural == 0 and room.id == "ledge" then
			local toy = ground:Of("toy")[1].item
			list = { { toy.right, toy.ahead - 14 }, { toy.right, toy.ahead }, { toy.right, 115 } }
		elseif room.weight and size < 3 then
			list = { { 20, 60 }, { 0, 100 } }
		end
		table.insert(list, { if #list > 0 then list[#list][1] else 0, LONG + 20 })
		return list
	end

	local function try(id, seed, size, way, early)
		local room, ground = lay(id, seed)
		if way.grow then
			ground:Toy(1, way.grow)
		end
		if way.grow or way.set or id == "guard" then
			ground:Gate(1, true)
		end
		local x, z = Make.point(room, 0, -30)
		local ax, az = Make.point(room, 0, 0)
		local me = Motion.new(x, HIGH, z, Motion.wrap(math.atan2(-(ax - x), -(az - z))), size)
		local goal, at = path(room, ground, size, way), 1
		local seconds, step, stuck, thrown = 0, 1 / 30, 0, false
		while seconds < 45 do
			seconds += step
			ground:At(seconds)
			local right, ahead = Make.inside(room, me.x, me.z)
			local to = goal[at]
			local gx, gz = Make.point(room, to[1], to[2])
			local dx, dz = gx - me.x, gz - me.z
			local d = math.sqrt(dx * dx + dz * dz)
			local cushioned = way.grow and id == "ledge" and at == 2
			if goal[at + 1] and (if cushioned then thrown else d < 4) then
				at += 1
				continue
			end
			-- Jump before an edge, before a step, and out of what holds one up; on a cushion the jump is held.
			local pace = math.max(Motion.speed(me), 1)
			local look = pace * step * 2 + 0.4
			local px, pz = me.x + dx / d * look, me.z + dz / d * look
			local before = ground.floor(px, pz, me.y + 0.5, me.tall)
			local press = not me.air and (before == nil or before < me.y - 4 and id ~= "gust")
			-- A step too high to walk up: jump with all the speed there is.
			local run = Feel.FEEL[size + 1].wide * me.tall + pace * early
			local above = ground.floor(me.x + dx / d * run, me.z + dz / d * run, me.y + 60, me.tall)
			if
				id == "ledge"
				and not me.air
				and size >= 2
				and above
				and above > me.y + Feel.FEEL[size + 1].step
			then
				press = true
			end
			if not me.air and pace < 3 and seconds > 1 then
				stuck += step
				if stuck > 0.1 then
					press, stuck = true, 0
				end
			end
			local wx, wz = ground.wind(me.x, me.y, me.z, size)
			me.x += wx * step
			me.z += wz * step
			local leap = cushioned and (size == 1 or size == 0 and d < 9 and d > 4)
			local gas = if goal[at + 1] and not (cushioned and size == 0)
				then math.min(1, d / 24 + 0.15)
				else 1
			local jump = press or leap and not me.air
			local input = { x = dx / d * gas, z = dz / d * gas, hold = true, press = jump }
			for _, one in Motion.step(me, input, step, ground) do
				thrown = thrown or one[1] == "bounce"
			end
			if ground:Fell(me.y) then
				return false, string.format("fell at %d %d", right, ahead)
			end
			if room.id == "river" and size < 2 and me.y + me.tall * 0.8 < HIGH - 1.4 then
				return false, string.format("under water at %d", ahead)
			end
			if Judge.past(room, { right = right, ahead = ahead }) then
				return true
			end
			if id == "maze" and size >= 2 then
				for _, one in ground:Of("paper") do
					ground:Tear(1, one.item.row)
				end
			end
		end
		local right, ahead = Make.inside(room, me.x, me.z)
		return false, string.format("stands at %d %d, %d up, goal %d", right, ahead, me.y - HIGH, at)
	end

	-- Not every jump is timed well: three tries, as a child would.
	local function ride(id, seed, size, way)
		local ok, why
		for _, early in if id == "ledge" then { 0.22, 0.34, 0.46 } else { 0.22 } do
			ok, why = try(id, seed, size, way, early)
			if ok then
				break
			end
		end
		return ok, why
	end

	describe("Dreams, ridden", function()
		for _, kind in Rooms.List do
			it("can be done as promised: " .. kind.id, function()
				local wrong, ways = {}, 0
				for seed = 1, 6 do
					local room = lay(kind.id, seed)
					for _, way in Rooms.ways(room) do
						local plain = way.stuff == nil and way.call == nil
						-- The boat is waited for, and over a back or a long friend one goes on friends: those need bodies of others.
						if
							plain
							and not (kind.id == "river" and way.by == 0)
							and not (way.set and not room.weight)
						then
							ways += 1
							local ok, why = ride(kind.id, seed, way.by, way)
							if not ok then
								table.insert(
									wrong,
									string.format(
										"seed %d size %d%s: %s",
										seed,
										way.by,
										if way.grow then " grown" else "",
										why
									)
								)
							end
						end
					end
				end
				if #wrong > 0 then
					error(
						#wrong .. " of " .. ways .. ": " .. table.concat(wrong, "; ", 1, math.min(#wrong, 9))
					)
				end
			end)
		end

		it("stays closed for the wrong size", function()
			local wrong = {}
			for _, kind in Rooms.List do
				for seed = 1, 4 do
					local room = lay(kind.id, seed)
					local can = {}
					for _, way in Rooms.ways(room) do
						if way.stuff == nil and way.call == nil and not way.set and not way.grow then
							can[way.by] = true
						end
					end
					for size = 0, 3 do
						if not can[size] and kind.id ~= "guard" and kind.id ~= "hush" then
							if ride(kind.id, seed, size, {}) then
								table.insert(wrong, string.format("%s seed %d size %d", kind.id, seed, size))
							end
						end
					end
				end
			end
			expect(table.concat(wrong, "; ")).toBe("")
		end)
	end)
end
