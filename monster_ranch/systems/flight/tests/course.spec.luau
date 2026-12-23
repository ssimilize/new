-- Where stars, rings and hazards hang: the same on every machine, always flyable, on the beat of the music.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws, Worlds = t.Content("Laws"), t.Content("Worlds")
	local Config, Course = t.Shared("Flight", "Config"), t.Shared("Flight", "Course")
	local Phrases, Rules = t.Shared("Flight", "Phrases"), t.Shared("Flight", "Rules")

	local function planTo(z: number, seed: number, more: { [string]: any }?)
		local source = { id = 1, seed = seed, base = Laws.metres(z) }
		for key, value in more or {} do
			source[key] = value
		end
		return Rules.plan(source)
	end

	-- One short number for a whole course.
	local function digest(course): number
		local sum = 0
		for index, item in course.items do
			local size = item.size or 0
			local mix = item.t * 100 + item.x * 7000 + item.y * 130000 + #item.kind * 17 + size * 10
			sum = (sum * 31 + math.floor(mix + 0.5) + index) % 1000000007
		end
		return sum
	end

	describe("Course: the climb", function()
		it("is the same for the same plan and another one for the next seed", function()
			for _, z in { 0.5, 3.3, 9.7, 15.5 } do
				local plan = planTo(z, 77)
				expect(digest(Course.climb(plan))).toBe(digest(Course.climb(table.clone(plan))))
				expect(digest(Course.climb(plan)) ~= digest(Course.climb(planTo(z, 78)))).toBe(true)
			end
		end)

		it("is flyable in every place for 200 seeds", function()
			local seen = {}
			for seed = 1, 200 do
				local z = (seed * 0.377) % 18 + 0.02
				local plan = planTo(z, seed)
				local course = Course.climb(plan)
				local planet = false
				local last, lastRing = 0, nil
				for _, item in course.items do
					local where = string.format("seed %d, z %.2f, %s at %.2f", seed, z, item.kind, item.t)
					if item.t < Config.FIRST or item.t > plan.climb then
						error(where .. ": outside of the climb")
					elseif item.t < last then
						error(where .. ": out of order")
					elseif item.kind ~= "hazard" and (math.abs(item.x) > 14 or math.abs(item.y) > 8) then
						error(where .. ": outside of the window")
					elseif item.t % 0.01 > 1e-6 and 0.01 - item.t % 0.01 > 1e-6 then
						error(where .. ": more than two decimals")
					end
					last = item.t
					local z2 = Laws.climbAt(item.t / plan.climb, plan.top, plan.climb)
					if math.abs(item.place - (math.floor(z2 + 1e-6) + 1)) > 0 then
						error(where .. ": wrong place")
					elseif item.kind == "star" and item.value ~= Laws.starValue(item.place) then
						error(where .. ": wrong value")
					end
					local rule = Rules.ruleAt(plan, item.place)
					planet = planet or rule == "planet"
					if item.kind == "hazard" then
						local world = Worlds.List[Laws.art(item.place)]
						local kinds = { [world.hazard] = true, pillar = rule == "storm" }
						-- A verse begins on its floor: near a border the kind of the verse counts.
						if
							not kinds[item.hazard] and not (seen[item.hazard] or Config.HAZARDS[item.hazard])
						then
							error(where .. ": hazard of another world")
						end
						seen[item.hazard] = true
						local lx, ly = Course.lineAt(course, item.t)
						local dx = Course.across(lx - item.x)
						if not planet then
							dx = lx - item.x
						end
						if math.sqrt(dx * dx + (ly - item.y) ^ 2) < item.size + Config.BODY + 0.4 then
							error(where .. ": it lies on the ring line")
						end
					elseif item.kind == "ring" then
						if lastRing and item.t > lastRing.t then
							local dx, dy = Course.across(item.x - lastRing.x), item.y - lastRing.y
							local speed = math.sqrt(dx * dx + dy * dy) / (item.t - lastRing.t)
							if speed > 45 then
								error(string.format("%s: %.0f studs a second to the next ring", where, speed))
							end
						end
						lastRing = item
					end
				end
			end
		end)

		it("holds as many stars and rings as the economy was tuned with", function()
			for _, row in
				{ { 0.6, 6.5, 7.8 }, { 2.5, 7.4, 9 }, { 5.5, 8, 10 }, { 8.5, 8, 10 }, { 10.5, 8, 10.5 } }
			do
				local of, rings, most, seconds = 0, 0, 0, 0
				for seed = 1, 40 do
					local plan = planTo(row[1], seed)
					seconds += plan.climb
					local course = Course.climb(plan)
					most = math.max(most, #course.items)
					for _, item in course.items do
						if item.kind == "ring" then
							rings += 1
						elseif item.kind == "star" and not item.spare then
							of += 1
						end
					end
				end
				expect(of / seconds >= row[2] and of / seconds <= row[3]).toBe(true)
				expect(rings / seconds > 1 and rings / seconds < 1.6).toBe(true)
				expect(most < 600).toBe(true)
			end
		end)

		it("puts a ring into the hole of every floor, on the beat", function()
			for _, z in { 2.4, 5.7, 8.6, 10.2 } do
				local plan = planTo(z, 5)
				local gates = {}
				for _, item in Course.climb(plan).items do
					if item.gate then
						table.insert(gates, item)
					end
				end
				local floors = Laws.crossings(plan.top)
				expect(#gates).toBe(#floors + (if z > 8 then 1 else 0))
				for index, floor in floors do
					local gate = gates[index + #gates - #floors]
					expect(gate.t).toBe(floor.t)
					expect(gate.gate).toBe(floor.place)
					expect(gate.place).toBe(floor.place)
					expect(gate.t % Laws.BEAT).toBe(0)
					expect(gate.x == 0 and gate.y == 0).toBe(true)
				end
			end
		end)

		it("opens every world with its own signature", function()
			local signs = {}
			for _, world in Worlds.List do
				local sign = Phrases.SIGNATURE[world.id]
				expect(Phrases.ById[sign] ~= nil).toBe(true)
				expect(signs[sign]).toBe(nil)
				signs[sign] = true
			end
		end)

		it("flies all 48 phrases, eight a level, each letter known", function()
			local levels, flown = {}, 0
			for _, row in Phrases.List do
				levels[row.level] = (levels[row.level] or 0) + 1
				flown += 1
				expect(#row.rings .. #row.stars .. #row.hazards).toBe("888")
				expect(string.match(row.rings, "^[o.]+$") ~= nil).toBe(true)
				expect(string.match(row.stars, "^[*1DOJ+Qx.]+$") ~= nil).toBe(true)
				expect(string.match(row.hazards, "^[minsgcf.]+$") ~= nil).toBe(true)
				expect(row.side ~= nil).toBe(string.match(row.stars, "[+Qx]") ~= nil)
				for k = 0, 16 do
					local x, y = row.path(k / 16)
					expect(math.abs(x) <= 1.001 and math.abs(y) <= 1.001).toBe(true)
				end
			end
			expect(flown).toBe(48)
			expect(levels).toEqual({ 8, 8, 8, 8, 8, 8 })
		end)
	end)

	describe("Course: the sky rules", function()
		local function stars(z, seed, rule)
			local plan = planTo(z, seed, { rule = rule })
			local count = 0
			for _, item in Course.climb(plan).items do
				count += if item.kind == "star" then 1 else 0
			end
			return count / plan.climb
		end

		it("Heavy Air hangs the stars twice as close", function()
			local thick, plain = 0, 0
			for seed = 1, 10 do
				thick += stars(5.5, seed, "thick")
				plain += stars(5.5, seed, "night")
			end
			expect(thick / plain > 1.5).toBe(true)
		end)

		it("Storm Season has pillars only", function()
			for _, item in Course.climb(planTo(6.5, 3, { rule = "storm" })).items do
				expect(item.kind ~= "hazard" or item.hazard == "pillar").toBe(true)
			end
		end)

		it("No Ceiling goes on for a minute", function()
			local plan = planTo(13.4, 3)
			expect(Rules.endless(plan)).toBe(true)
			expect(plan.climb).toBe(60)
			local course = Course.climb(plan)
			expect(course.items[#course.items].t > 58).toBe(true)
			expect(#course.items < 999).toBe(true)
		end)

		it("Tiny Planet leads around, Tide to and fro", function()
			local edge, turns = 0, 0
			local course = Course.climb(planTo(5.5, 9, { rule = "planet" }))
			for index = 2, #course.line do
				edge = math.max(edge, math.abs(course.line[index][1]))
				turns += if math.abs(course.line[index][1] - course.line[index - 1][1]) > 14 then 1 else 0
			end
			expect(edge <= 14 and turns >= 1).toBe(true)
			local before = Course.lineAt(course, 0)
			for step = 1, 200 do
				local x = Course.lineAt(course, step / 10)
				if math.abs(Course.across(x - before)) > 7 then
					error("the line jumps at " .. step / 10)
				end
				before = x
			end
			for _, item in Course.climb(planTo(5.5, 9, { rule = "tide" })).items do
				expect(math.abs(item.x) <= 15.5).toBe(true)
			end
		end)
	end)

	describe("Course: the dive", function()
		it("has eight glow rings, and with weather a cell on the other side of them", function()
			for seed = 1, 100 do
				local plan = planTo(seed / 7, seed)
				local coat = if seed % 2 == 0 then "rain" else nil
				local course = Course.dive(plan, plan.base * 1.2, coat)
				local glow, cell = {}, nil
				for _, item in course.items do
					if item.kind == "glow" then
						table.insert(glow, item)
					else
						cell = item
					end
				end
				expect(#glow).toBe(8)
				expect(glow[1].t).toBe(1)
				expect(glow[8].t <= course.seconds - Config.OPEN).toBe(true)
				expect(course.seconds % 2).toBe(0)
				expect(cell ~= nil).toBe(coat ~= nil)
				if cell then
					expect(cell.t).toBe(glow[3].t)
					for index = 3, 5 do
						-- The ring's own catch circle never reaches into the cell.
						expect(math.abs(glow[index].x - cell.x) >= 9).toBe(true)
					end
				end
			end
		end)
	end)

	describe("Course: the same digits everywhere", function()
		-- 50 plans and what they were on the day this was written. If a number moves, a phone on the old version
		-- and a server on the new one build different courses: only together with a new version of both.
		it("matches the file of digests", function()
			local fs = require("@lune/fs")
			local file = t.Root .. "/systems/flight/tests/digests.txt"
			local lines = {}
			for seed = 1, 50 do
				local z = (seed * 0.341) % 17 + 0.1
				local plan = planTo(z, seed * 1009)
				local dive = Course.dive(plan, plan.base, if seed % 3 == 0 then "frost" else nil)
				table.insert(lines, string.format("%d %d %d", seed, digest(Course.climb(plan)), digest(dive)))
			end
			local text = table.concat(lines, "\n") .. "\n"
			if not fs.isFile(file) then
				fs.writeFile(file, text)
			end
			expect(string.gsub(fs.readFile(file), "\r", "")).toBe(text)
		end)
	end)
end
