--[[
	Every piece the hero can wear, one after the other: a file that is not finished cannot get in. A new piece needs no line
	here. Each is made alone, near and far, and measured. pieces_1 ... pieces_8.spec take a share each: one file alone would
	be too slow for a wardrobe that grows.
]]
return function(t, share: number, shares: number)
	local describe, expect = t.describe, t.expect
	local turn = 0
	local function it(name: string, body: () -> ())
		turn += 1
		if turn % shares == share - 1 then
			t.it(name, body)
		end
	end
	local Wear = t.Package("Wear")
	local Looks = t.Shared("Hero", "Looks")
	local Files = t.Loader.dirs
	local Vector3 = t.Roblox.Vector3

	local CHANNELS = { skin = 1, hair = 1, tip = 1, main = 1, second = 1, accent = 1, metal = 1, glow = 1 }
	-- A whole hero. Near there is only your own, with an outline round enough for a close-up; everybody else is far.
	local MOST_NEAR, MOST_FAR = 34000, 8000
	-- Triangles with ink, near. What a piece may weigh so that a whole hero stays below that.
	local MOST = {
		hair = 10000,
		top = 5500,
		bottom = 4500,
		shoes = 3500,
		gloves = 1800,
		neck = 2400,
		wings = 7000,
		tail = 2400,
		halo = 1600,
		hat = 4000,
		ears = 1800,
		horns = 2400,
		glasses = 1200,
		mask = 1600,
		pack = 2600,
		cape = 2400,
		hand = 3400,
		friend = 2800,
	}
	local EFFECT = { aura = true, trail = true, steps = true, entrance = true, awakening = true }
	-- Only these may hang over the eyes, and only a little.
	local FRONT = { hair = 0.2, glasses = 1, mask = 1, hat = 0.1 }

	-- All systems whose name begins with hero may bring pieces: hero, hero_hair ... (as Make.piece looks for them).
	local paths, of = {}, {}
	for _, system in Files[t.Root .. "/systems"] do
		if string.sub(system, 1, 4) ~= "hero" then
			continue
		end
		local home = t.Root .. "/systems/" .. system .. "/src/shared/Wear"
		local name = string.gsub("_" .. system, "_(%l)", string.upper)
		for _, slot in Files[home] or {} do
			for _, file in Files[home .. "/" .. slot] or {} do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					local path = slot .. "/" .. id
					assert(not of[path], "two files are called " .. path)
					of[path] = name
					table.insert(paths, path)
				end
			end
		end
	end
	local function piece(path: string): any
		return t.Shared(
			of[path] or error("no piece is called " .. path),
			"Wear." .. string.gsub(path, "/", ".")
		)
	end
	table.sort(paths)

	-- How much of the two eyes lies behind the piece, seen from the front.
	local function covers(group: any): number
		local v, f, c = group.vertices, group.face, group.centre
		local hidden, all = 0, 0
		for side = -1, 1, 2 do
			for i = -2, 2 do
				for j = -2, 2 do
					all += 1
					local px, py = side * 0.42 + i * 0.08, 4.0 + j * 0.09
					for k = 1, #f, 3 do
						local a, b, d = f[k] * 3, f[k + 1] * 3, f[k + 2] * 3
						if v[a] + c.Z > -0.6 then
							continue
						end
						local ax, ay = v[a - 2] + c.X - px, v[a - 1] + c.Y - py
						local bx, by = v[b - 2] + c.X - px, v[b - 1] + c.Y - py
						local dx, dy = v[d - 2] + c.X - px, v[d - 1] + c.Y - py
						local one, two, three = ax * by - ay * bx, bx * dy - by * dx, dx * ay - dy * ax
						if (one > 0 and two > 0 and three > 0) or (one < 0 and two < 0 and three < 0) then
							hidden += 1
							break
						end
					end
				end
			end
		end
		return hidden / all
	end

	-- How much of the seat nobody could take for skin, when all of the piece has one colour: 1 = all of it. What lies
	-- outermost is asked, straight from behind and as the flight sees her, from below. Each part answers for itself, if it
	-- is a fifth of what one sees: the lines on a skirt do not dress the legs under it.
	local Seat = Wear.Seat
	local function clothed(path: string, colour: number, far: boolean): (number, string)
		local w = Wear.new({
			skin = colour,
			main = colour,
			second = colour,
			accent = colour,
			metal = colour,
			glow = colour,
		})
		if far then
			w:Far()
		end
		local painted = {}
		w._paint = function(_, shape, _, options)
			table.insert(painted, { shape = shape, base = options.base, name = options.name or "?" })
			return shape
		end
		w:Make(piece(path), Looks.storm)
		local least, worst = 1, ""
		for _, view in { { up = 0, low = 1.24, high = 1.9 }, { up = 0.6, low = 1.05, high = 1.67 } } do
			local cos, sin = math.cos(view.up), math.sin(view.up)
			local all = 0
			for _, one in painted do
				-- Seen from there: across, up, near. Only what lies in the picture.
				local shape = one.shape
				local f, sx, across, near, list = shape.f, shape.x, {}, {}, {}
				for n, y in shape.y do
					across[n], near[n] = y * cos + shape.z[n] * sin, shape.z[n] * cos - y * sin
				end
				for k = 1, #f, 3 do
					local a, b, c = f[k], f[k + 1], f[k + 2]
					if
						math.max(sx[a], sx[b], sx[c]) > 0
						and math.min(sx[a], sx[b], sx[c]) < 0.46
						and math.max(across[a], across[b], across[c]) > view.low
						and math.min(across[a], across[b], across[c]) < view.high
					then
						table.insert(list, k)
					end
				end
				one.across, one.near, one.list, one.all, one.seen = across, near, list, 0, 0
			end
			for i = 0, 30 do
				for j = 0, 46 do
					local x, y = 0.01 + i * 0.0147, view.low + j / 46 * (view.high - view.low)
					local best, on, first, p, q, r = -math.huge, nil :: any, 0, 0, 0, 0
					for _, one in painted do
						local f, sx, sy, sz = one.shape.f, one.shape.x, one.across, one.near
						for _, k in one.list do
							local a, b, c = f[k], f[k + 1], f[k + 2]
							local ax, ay, bx, by = sx[a] - x, sy[a] - y, sx[b] - x, sy[b] - y
							local cx, cy = sx[c] - x, sy[c] - y
							local u, v, t2 = bx * cy - by * cx, cx * ay - cy * ax, ax * by - ay * bx
							if (u >= 0 and v >= 0 and t2 >= 0) or (u <= 0 and v <= 0 and t2 <= 0) then
								local sum = u + v + t2
								if math.abs(sum) > 1e-12 then
									local z = (sz[a] * u + sz[b] * v + sz[c] * t2) / sum
									if z > best then
										best, on, first = z, one, k
										p, q, r = u / sum, v / sum, t2 / sum
									end
								end
							end
						end
					end
					if on then
						-- One corner stands for the place: the same rules, asked exactly there.
						local shape = on.shape
						local a, b, c = shape.f[first], shape.f[first + 1], shape.f[first + 2]
						local spot = { f = { 1 }, c = { shape.c[first] }, rules = shape.rules }
						for _, key in { "x", "y", "z", "p", "q", "h" } do
							local list = shape[key]
							if list then
								spot[key] = { list[a] * p + list[b] * q + list[c] * r }
							end
						end
						if spot.z[1] > 0 then
							all += 1
							on.all += 1
							if not Seat.near(Seat.colour(spot, on.base, 1, 0, 0, 1)) then
								on.seen += 1
							end
						end
					end
				end
			end
			for _, one in painted do
				local much = if one.all > 0.2 * all then one.seen / one.all else 1
				if much < least then
					least = much
					worst = one.name .. (if view.up > 0 then " from below" else " from behind")
				end
			end
		end
		return least, worst
	end

	describe("Pieces", function()
		it("are there", function()
			expect(#paths >= 10).toBe(true)
		end)
		for _, path in paths do
			local slot, id = string.match(path, "^(%w+)/(%w+)$")
			it(path .. " says who it is", function()
				local one = piece(path)
				expect(one.id).toBe(id)
				expect(one.slot).toBe(slot)
				expect(type(one.name) == "string" and #one.name > 2).toBe(true)
				expect(type(one.tier) == "number" and one.tier >= 1 and one.tier <= 5).toBe(true)
				for _, channel in one.channels or {} do
					expect(CHANNELS[channel]).toBe(1)
				end
				-- Hair comes in two halves with one hair line.
				local made = one.make ~= nil
					or (one.front ~= nil and one.back ~= nil and one.line ~= nil and one.cap ~= nil)
				expect(made ~= (one.start ~= nil)).toBe(true)
				expect(slot ~= "hair" or one.front ~= nil).toBe(true)
				expect(one.start ~= nil).toBe(EFFECT[slot] == true)
			end)
			if EFFECT[slot] then
				it(path .. " keeps the budget of effects", function()
					local budget = piece(path).budget
					expect(budget ~= nil and budget.particles <= 150 and (budget.lights or 0) <= 1).toBe(true)
				end)
				continue
			end
			it(path .. " is a good piece near and far", function()
				for _, far in { false, true } do
					local w = Wear.new(Looks.storm.colours)
					w.flat = "cloth" -- as Wear.dress does for a hero
					if far then
						w:Far()
					end
					w:Make(piece(path), Looks.storm)
					local hero = w:Finish()
					local most = MOST[slot]
					assert(most, "MOST has no row for the slot " .. slot)
					local sum = 0
					for _, own in hero.pieces do
						sum += own.triangles + own.ink
					end
					if sum > (if far then most * 0.3 else most) then
						error(
							string.format(
								"%d triangles, at most %d (%s)",
								sum,
								most,
								if far then "far" else "near"
							)
						)
					end
					-- Under the surface that glows only pictures count (core/client/Hero/Live).
					for name, sheet in hero.sheets do
						if #sheet.flats >= Wear.Sheet.FIELDS then
							error(#sheet.flats .. " single colours in the picture of the " .. name)
						end
					end
					for _, group in hero.groups do
						if group.painted and not group.base and not group.sheet then
							error("no picture holds the colours of " .. group.key)
						end
						expect(#group.face // 3 <= 20000).toBe(true)
						for _, value in group.vertices do
							if value ~= value or math.abs(value) > 12 then
								error("a corner is at " .. tostring(value) .. " in " .. group.key)
							end
						end
						for n, ids in group.ids do
							expect(#ids <= 4).toBe(true)
							local shares = 0
							for _, share in group.shares[n] do
								shares += share
							end
							expect(math.abs(shares - 1) < 1e-4).toBe(true)
						end
						local low = group.centre - group.size / 2
						-- (What she holds is measured with her arm out; tests/held.spec plays it.)
						if low.Y < -0.12 and slot ~= "hand" then
							error("it goes through the ground: " .. low.Y)
						end
						-- Clear glass (the bubble of a helmet) hides nothing.
						if not group.core and not group.ink and (group.transparency or 0) < 0.7 then
							local much = covers(group)
							if much > (FRONT[slot] or 0) then
								error(string.format("it hides %d %% of the eyes", much * 100))
							end
						end
					end
				end
			end)
			if slot == "bottom" then
				it(path .. " reads as clothes from behind, in every colour", function()
					for _, colour in { 0xFFE9C4, 0xFFC79A, 0xC98A4B, 0xFFC9D6 } do
						for _, far in { false, true } do
							local much, where = clothed(path, colour, far)
							if much < 0.05 then
								error(
									string.format(
										"%s in %06X %s: only %.1f %% could not be skin (see Wear.Seat)",
										where,
										colour,
										if far then "far" else "near",
										much * 100
									)
								)
							end
						end
					end
				end)
			end
		end
	end)

	-- Every front with two backs and every back with two fronts: from no side may one see skin where hair belongs.
	describe("Hair", function()
		local styles = {}
		for _, path in paths do
			if string.match(path, "^hair/") then
				table.insert(styles, path)
			end
		end
		-- What a ray from outside to the middle of the head meets first: the name of the group.
		local function first(rows: any, way: any): string?
			local M = Wear.Figure.M.head
			local up = if math.abs(way.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
			local a = way:Cross(up).Unit
			local b = way:Cross(a)
			local best, name = -math.huge, nil
			for _, row in rows do
				local group, tri = row[1], row[2]
				for k = 1, #tri, 9 do
					local px, py, pz = tri[k] - M.X, tri[k + 1] - M.Y, tri[k + 2] - M.Z
					local qx, qy, qz = tri[k + 3] - M.X, tri[k + 4] - M.Y, tri[k + 5] - M.Z
					local rx, ry, rz = tri[k + 6] - M.X, tri[k + 7] - M.Y, tri[k + 8] - M.Z
					local au, av = px * a.X + py * a.Y + pz * a.Z, px * b.X + py * b.Y + pz * b.Z
					local bu, bv = qx * a.X + qy * a.Y + qz * a.Z, qx * b.X + qy * b.Y + qz * b.Z
					local cu, cv = rx * a.X + ry * a.Y + rz * a.Z, rx * b.X + ry * b.Y + rz * b.Z
					local one, two, three = au * bv - av * bu, bu * cv - bv * cu, cu * av - cv * au
					if (one >= 0 and two >= 0 and three >= 0) or (one <= 0 and two <= 0 and three <= 0) then
						local sum = one + two + three
						if math.abs(sum) > 1e-9 then
							local depth = (
								three * (qx * way.X + qy * way.Y + qz * way.Z)
								+ two * (px * way.X + py * way.Y + pz * way.Z)
								+ one * (rx * way.X + ry * way.Y + rz * way.Z)
							) / sum
							if depth > best then
								best, name = depth, group
							end
						end
					end
				end
			end
			return name
		end
		for i, front in styles do
			for step = 0, math.min(2, #styles - 1) do
				local back = styles[(i + step - 1) % #styles + 1]
				it(front .. " in front of " .. back, function()
					local w = Wear.new(Looks.storm.colours)
					w:Make(piece(front), Looks.storm, piece(back))
					Wear.Head.make(w)
					local hero = w:Finish()
					local rows = {}
					for _, group in hero.groups do
						if group.ink then
							continue
						end
						local v, c, out = group.vertices, group.centre, table.create(#group.face * 3)
						for _, n in group.face do
							table.insert(out, v[n * 3 - 2] + c.X)
							table.insert(out, v[n * 3 - 1] + c.Y)
							table.insert(out, v[n * 3] + c.Z)
						end
						table.insert(rows, { group.name, out })
						if group.name ~= "face" and not group.core and (group.transparency or 0) < 0.7 then
							local much = covers(group)
							if much > FRONT.hair then
								error(string.format("it hides %d %% of the eyes", much * 100))
							end
						end
					end
					for around = 0, 345, 15 do
						-- In front the hair begins over the brows, behind it hangs over the neck.
						local low = if around <= 45 or around >= 315
							then 55
							elseif around <= 75 or around >= 285 then 40
							else 0
						for height = low, 85, 17 do
							local t, e = math.rad(around), math.rad(height)
							local way = Vector3.new(
								math.sin(t) * math.cos(e),
								math.sin(e),
								-math.cos(t) * math.cos(e)
							)
							local met = first(rows, way)
							if met == nil or met == "face" or met == "skin" then
								error(
									string.format(
										"bald at %d degrees around, %d up (%s)",
										around,
										height,
										tostring(met)
									)
								)
							end
						end
					end
				end)
			end
		end
	end)

	describe("Looks", function()
		for name, look in Looks do
			it(name .. " is a whole hero within the budget", function()
				local near = Wear.dress(look, piece)
				local far = Wear.dress(look, piece, true)
				expect(#near.failed + #far.failed).toBe(0)
				if near.triangles > MOST_NEAR or far.triangles > MOST_FAR then
					error(string.format("%d near, %d far", near.triangles, far.triangles))
				end
				expect(#near.groups <= 14).toBe(true)
				expect(near.bones <= 120).toBe(true)
			end)
		end
	end)
end
