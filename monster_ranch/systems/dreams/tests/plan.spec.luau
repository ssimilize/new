-- The rooms that are built are the rooms the solver has solved: holes, walls and gates are measured again in the plan.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local function shared(name)
		return t.Shared("Dreams", name)
	end
	local Config, Rooms, Plan, Places = shared("Config"), shared("Rooms"), shared("Plan"), shared("Places")
	local Rng = t.Package("Rng")
	local LONG, WIDE = Config.ROOM.long, Config.ROOM.wide

	local function covers(one, right, ahead)
		return math.abs(one.right - right) <= one.wide / 2 + 0.01
			and math.abs(one.ahead - ahead) <= one.long / 2 + 0.01
	end
	-- The ground under a point, or nil.
	local function top(list, right, ahead)
		local best
		for _, one in list do
			if (one.shape == "tile" or one.shape == "ramp") and covers(one, right, ahead) then
				best = math.max(best or -1e9, one.up + one.high)
			end
		end
		return best
	end
	-- May a body so high and wide walk from the beginning to the end on the line `right`?
	local function free(list, right, high, wide)
		for _, one in list do
			if one.solid and (one.shape == "wall" or one.shape == "block") and one.role ~= "gate" then
				if
					math.abs(one.right - right) < (one.wide + wide) / 2 - 0.01
					and one.up < high
					and one.up + one.high > 0.5
				then
					return false
				end
			end
		end
		return true
	end
	local function passes(list, high, wide)
		for right = -WIDE / 2, WIDE / 2, 0.5 do
			if free(list, right, high, wide) then
				return true
			end
		end
		return false
	end

	local function each(id, fn)
		for seed = 1, 40 do
			local rng = Rng.new(seed)
			local room = Rooms.make(id, rng, rng:Next())
			room.look, room.index = rng:Int(1, 1e9), 1
			fn(room, Plan.room(room, Places.List[seed % #Places.List + 1]))
		end
	end

	describe("Dreams, the plan of a room", function()
		it("has a hole just as wide as the solver was told, and ground everywhere else", function()
			for _, id in { "gap", "canyon" } do
				each(id, function(room, list)
					for _, right in { -60, 0, 60 } do
						local hole = 0
						for ahead = 0.5, LONG - 0.5 do
							hole += if top(list, right, ahead) then 0 else 1
						end
						expect(math.abs(hole - room.wide) <= 1.5).toBe(true)
					end
				end)
			end
			for _, kind in Rooms.List do
				if kind.id ~= "gap" and kind.id ~= "canyon" then
					each(kind.id, function(_, list)
						for ahead = 0.5, LONG, 4 do
							expect(top(list, 0, ahead) ~= nil).toBe(true)
						end
					end)
				end
			end
		end)

		it("lets a kitten through the crack and nobody else", function()
			each("crack", function(room, list)
				local high, wide = Config.BODY.high, Config.BODY.wide
				expect(passes(list, high[1], wide[1])).toBe(true)
				expect(passes(list, high[2], wide[2])).toBe(false)
				expect(passes(list, high[3], wide[3])).toBe(false)
				expect(passes(list, high[2] * Config.SQUEEZE, wide[2])).toBe(
					high[2] * Config.SQUEEZE <= room.crack
				)
			end)
		end)

		it("has gates a horse gets through and a house does not", function()
			for _, id in { "plate", "scale" } do
				each(id, function(room, list)
					expect(passes(list, Config.BODY.high[2], Config.BODY.wide[2])).toBe(true)
					expect(passes(list, Config.BODY.high[3], Config.BODY.wide[3])).toBe(false)
					expect(room.high >= Config.BODY.high[2]).toBe(true)
				end)
			end
		end)

		it("has rich floors that stand out from their walls and from the water", function()
			local function bright(hex)
				local r, g, b = hex // 65536 / 255, hex // 256 % 256 / 255, hex % 256 / 255
				return 0.2126 * r ^ 2.2 + 0.7152 * g ^ 2.2 + 0.0722 * b ^ 2.2, { r, g, b }
			end
			local wrong = {}
			for _, place in shared("Places").List do
				local light, floor = bright(place.floor[1])
				if light > 0.64 then
					table.insert(wrong, place.id .. ": pale floor")
				end
				for name, hex in { wall = place.wall[1], water = place.water } do
					local _, other = bright(hex)
					local far = 0
					for i = 1, 3 do
						far += (floor[i] - other[i]) ^ 2
					end
					if far < 0.09 then
						table.insert(wrong, place.id .. ": floor like " .. name)
					end
				end
			end
			expect(table.concat(wrong, "; ")).toBe("")
		end)

		it("has doors that fit one size each", function()
			for index, door in Plan.DOORS do
				expect(door.wide >= Config.BODY.wide[index] or index == 4).toBe(true)
				expect(door.high >= Config.BODY.high[index] or index == 4).toBe(true)
				if index < 4 then
					expect(door.high < Config.BODY.high[index + 1]).toBe(true)
				end
			end
		end)

		it("stays inside the budget: a floor in at most 420 things", function()
			for _, place in Places.List do
				for seed = 1, 30 do
					local rng = Rng.new(seed)
					local sum = #Plan.doors(place) + #Plan.start(place)
					for _ = 1, 3 do
						local room = Rooms.make(rng:Pick(Rooms.List).id, rng, rng:Next())
						room.look, room.bend = rng:Int(1, 1e9), 1
						sum += #Plan.room(room, place)
					end
					expect(sum <= 420).toBe(true)
				end
			end
		end)

		it("knows the true size of every piece, and none is wider than its place", function()
			local Fit, Wishes = shared("Fit"), shared("Wishes")
			local MOST = {
				near = 17,
				tall = 46,
				drift = 130,
				wish = 77,
				past = 15,
				boat = 18,
				["end"] = 44,
				folk = 22,
				guard = 47,
				nap = 30,
				weight = 173,
			}
			local seen = 0
			local function check(item, toy)
				local name = item.name or toy
				if item.shape ~= "piece" and item.shape ~= "toy" then
					return
				end
				local wide, high, long = Fit.size(name)
				if item.shape == "piece" then
					local scale, low = Fit.of(name, item.size, item.most)
					seen += 1
					expect(high * scale <= item.size + 0.01 and low <= 0).toBe(true)
					if math.max(wide, long) * scale > (MOST[item.role] or 0) + 0.01 then
						error(
							name
								.. " as "
								.. tostring(item.role)
								.. " is "
								.. math.max(wide, long) * scale
								.. " wide"
						)
					end
				end
			end
			for index, place in Places.List do
				for number, kind in Rooms.List do
					local room = Rooms.make(kind.id, Rng.new(index * 100 + number), 0.5)
					room.look, room.bend = index * 31 + number, 0
					for _, item in Plan.room(room, place) do
						check(item, place.world .. "/" .. place.toy)
					end
				end
				for _, item in Plan.doors(place) do
					check(item)
				end
				check(Plan.past({ side = 1 }, place))
			end
			for _, wish in Wishes.List do
				for size = 0, 3 do
					local item = Plan.wish(wish, size, 1)
					check(item)
					-- It turns beside the way: a horse passes it in the middle.
					local w, _, l = Fit.size(wish.thing)
					local round = math.sqrt(w * w + l * l) / 2 * Fit.of(wish.thing, item.size, item.most)
					expect(item.right - round > 6).toBe(true)
				end
				check(Plan.ending(wish))
			end
			expect(seen > 3000).toBe(true)
		end)
	end)
end
