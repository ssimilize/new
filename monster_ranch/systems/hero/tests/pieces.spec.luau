--[[
	Every piece the hero can wear, one after the other: a file that is not finished cannot get in. A new piece needs no line
	here. Each is made alone, near and far, and measured.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Looks = t.Shared("Hero", "Looks")
	local Files = t.Loader.dirs

	local CHANNELS = { skin = 1, hair = 1, tip = 1, main = 1, second = 1, accent = 1, metal = 1, glow = 1 }
	-- Triangles with ink, near. What a piece may weigh so that a whole hero stays below 32,000.
	local MOST = {
		hair = 9500,
		top = 5500,
		bottom = 4500,
		shoes = 3500,
		gloves = 1800,
		neck = 2400,
		wings = 7000,
		tail = 2400,
		halo = 1600,
		hat = 3000,
		ears = 1400,
		horns = 1600,
		glasses = 1200,
		mask = 1600,
		pack = 2600,
		cape = 2400,
		hand = 2600,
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
				expect((one.make ~= nil) ~= (one.start ~= nil)).toBe(true)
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
					if far then
						w.far, w.inked, w.thin, w.soft = true, false, 0.03, 0.6
					end
					w.piece = id
					piece(path).make(w, Looks.storm)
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
					for _, group in hero.groups do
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
						if low.Y < -0.12 then
							error("it goes through the ground: " .. low.Y)
						end
						if not group.core and not group.ink then
							local much = covers(group)
							if much > (FRONT[slot] or 0) then
								error(string.format("it hides %d %% of the eyes", much * 100))
							end
						end
					end
				end
			end)
		end
	end)

	describe("Looks", function()
		for name, look in Looks do
			it(name .. " is a whole hero within the budget", function()
				local near = Wear.dress(look, piece)
				local far = Wear.dress(look, piece, true)
				if near.triangles > 32000 or far.triangles > 5000 then
					error(string.format("%d near, %d far", near.triangles, far.triangles))
				end
				expect(#near.groups <= 14).toBe(true)
				expect(near.bones <= 120).toBe(true)
			end)
		end
	end)
end
