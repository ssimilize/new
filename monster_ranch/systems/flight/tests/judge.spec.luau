-- The judge: honest phones are paid in full whatever the network does, and no forgery beats a perfect flight.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws, Tricks = t.Content("Laws"), t.Content("Tricks")
	local Config, Course = t.Shared("Flight", "Config"), t.Shared("Flight", "Course")
	local Judge, Rules = t.Shared("Flight", "Judge"), t.Shared("Flight", "Rules")
	local Pilot = require("./Pilot")(t)

	local function one()
		return 1
	end
	local function crewOf(seed: number, seats: number)
		local crew = {}
		for slot = 1, seats do
			local trick = Tricks.List[(seed * 5 + slot * 7) % 12 + 1]
			table.insert(crew, { line = "line" .. slot, trick = trick.id, strength = (seed + slot) % 4 + 1 })
		end
		return crew
	end
	local function planTo(z: number, seed: number, seats: number?)
		return Rules.plan({ id = 1, seed = seed, base = Laws.metres(z), crew = crewOf(seed, seats or 0) })
	end
	local function same(flight): boolean
		local a, b = flight.tally, flight.judge.tally
		return a.plain == b.plain and a.rings == b.rings and a.caught == b.caught and a.best == b.best
	end

	describe("Judge: honest flights", function()
		it("are paid in full: 60, 30 and 20 frames, 250 ms of lag, every tenth call lost", function()
			local flights, full = 0, 0
			for seed = 1, 240 do
				local z = seed * 0.271 % 12.7 + 0.1
				local plan = planTo(z, seed, seed % 4)
				local thumb = ({ Pilot.NEW, Pilot.USUAL, Pilot.GOOD, Pilot.BEST })[seed % 4 + 1]
				local flight = Pilot.fly(plan, Course.climb(plan), {
					seed = seed,
					thumb = thumb,
					fps = ({ 60, 30, 20 })[seed % 3 + 1],
					lag = 0.25,
					loss = 0.1,
					worth = one,
				})
				flights += 1
				full += if same(flight) then 1 else 0
			end
			expect(full >= flights * 0.995).toBe(true)
		end)

		it("survive frames that stop for half a second", function()
			local full = 0
			for seed = 1, 60 do
				local plan = planTo(seed * 0.271 % 12.7 + 0.1, seed, 2)
				local options =
					{ seed = seed, thumb = Pilot.USUAL, fps = 30, lag = 0.1, hitch = 0.3, worth = one }
				full += if same(Pilot.fly(plan, Course.climb(plan), options)) then 1 else 0
			end
			expect(full >= 58).toBe(true)
		end)

		it("under every sky rule", function()
			for _, rule in t.Content("SkyRules").List do
				local full = 0
				for seed = 1, 10 do
					local source = {
						id = 1,
						seed = seed,
						base = Laws.metres(5.4),
						rule = rule.id,
						crew = crewOf(seed, 2),
					}
					local plan = Rules.plan(source)
					local options =
						{ seed = seed, thumb = Pilot.GOOD, fps = 30, lag = 0.2, loss = 0.1, worth = one }
					full += if same(Pilot.fly(plan, Course.climb(plan), options)) then 1 else 0
				end
				expect(rule.id .. " " .. tostring(full >= 10)).toBe(rule.id .. " true")
			end
		end)

		it("nobody's thumb: the middle line is worth little, and it is believed", function()
			local plan = planTo(3.4, 8)
			local flight = Pilot.fly(plan, Course.climb(plan), { thumb = Pilot.NONE, worth = one })
			expect(same(flight)).toBe(true)
			expect(flight.tally.caught / flight.tally.of < 0.45).toBe(true)
		end)
	end)

	describe("Judge: forgeries", function()
		-- Everything a cheat can put into the calls of one climb; returns what the judge pays.
		local function forge(plan, course, make): number
			local judge = Judge.new(plan, course, one)
			local all, hits = {}, {}
			for index, item in course.items do
				table.insert(if item.kind == "hazard" then hits else all, index)
			end
			for step = 1, math.ceil(course.seconds / Config.REPORT) do
				local at = math.min(course.seconds, step * Config.REPORT)
				local packet = make(at, all, hits, judge) or {}
				packet.way = packet.way or {}
				packet.caught = packet.caught or {}
				Judge.feed(judge, packet, packet.latest or at + Config.EARLY)
			end
			return judge.tally.plain
		end
		local function still(at: number)
			local way = {}
			for step = 1, 2 do
				table.insert(way, math.floor((at - Config.REPORT + step * Config.SAMPLE) * 100 + 0.5))
				table.insert(way, 0)
				table.insert(way, 0)
			end
			return way
		end

		local plan = planTo(5.5, 42, 0)
		local course = Course.climb(plan)
		local best = 0
		for seed = 1, 5 do
			local flight = Pilot.fly(plan, course, { seed = seed, thumb = Pilot.BEST, worth = one })
			best = math.max(best, flight.tally.plain)
		end

		it("claiming everything without a way, or with one place, pays nothing", function()
			expect(forge(plan, course, function(_, all)
				return { caught = all }
			end)).toBe(0)
			expect(forge(plan, course, function(at, all)
				return { caught = all, way = if at < 0.5 then { 1, 0, 0 } else nil }
			end)).toBe(0)
			-- One place at the very end: every star is older than half a second
			local late = forge(plan, course, function(at, all)
				return { caught = all, way = if at == course.seconds then { at * 100, 0, 0 } else nil }
			end)
			expect(late < best * 0.1).toBe(true)
		end)

		it("claiming everything from the middle pays far less than flying", function()
			local paid = forge(plan, course, function(at, all)
				return { caught = all, way = still(at) }
			end)
			expect(paid < best * 0.8).toBe(true)
		end)

		it("a way that jumps from item to item pays no more than the perfect pilot", function()
			local paid = forge(plan, course, function(at, all)
				local way = {}
				for step = 1, 2 do
					local time = at - Config.REPORT + step * Config.SAMPLE
					local near, far = nil, math.huge
					for _, index in all do
						local item = course.items[index]
						if math.abs(item.t - time) < far then
							near, far = item, math.abs(item.t - time)
						end
					end
					table.insert(way, math.floor(time * 100 + 0.5))
					table.insert(way, near.x * 10)
					table.insert(way, near.y * 10)
				end
				return { caught = all, way = way }
			end)
			expect(paid <= best * 1.05).toBe(true)
		end)

		it("samples from corner to corner do not carry the body along", function()
			local flip = 1
			local paid = forge(plan, course, function(at, all)
				local way = still(at)
				for index = 1, #way, 3 do
					flip = -flip
					way[index + 1], way[index + 2] = flip * 140, flip * 80
				end
				return { caught = all, way = way }
			end)
			expect(paid < best * 0.6).toBe(true)
		end)

		it("the future is not judged before it can have happened", function()
			local judge = Judge.new(plan, course, one)
			local at = Judge.feed(judge, { way = { 1500, 0, 0 }, caught = {} }, 2 + Config.EARLY)
			expect(at).toBe(3)
			expect(judge.tally.ringsOf <= 4).toBe(true)
		end)

		it("nothing counts twice, whatever comes again", function()
			local first, ring = nil, nil
			for index, item in course.items do
				if item.kind == "star" and not first then
					first = index
				elseif item.kind == "ring" and not ring then
					ring = index
				end
			end
			local judge = Judge.new(plan, course, one)
			local packet = { way = { 60, 0, 0, 90, 0, 0, 140, 0, 0 }, caught = { first, first, ring, ring } }
			Judge.feed(judge, packet, 3)
			local paid, rings = judge.tally.plain, judge.tally.rings
			expect(paid).toBe(1)
			expect(rings).toBe(1)
			for _ = 1, 5 do
				Judge.feed(judge, packet, 3)
			end
			Judge.feed(judge, { way = still(1.8), caught = { first, ring } }, 3)
			expect(judge.tally.plain).toBe(paid)
			expect(judge.tally.rings).toBe(rings)
		end)

		it("tricks count only for pets on board and only when they are ready", function()
			local crowd = Rules.plan({
				id = 1,
				seed = 42,
				base = Laws.metres(5.5),
				crew = { { line = "a", trick = "updraft", strength = 4 } },
			})
			local judge = Judge.new(crowd, Course.climb(crowd), one)
			local used = {}
			for step = 1, 12 do
				table.insert(used, { slot = (step % 3) + 1, t = 100 + step * 10 })
			end
			Judge.feed(judge, { way = still(2.4), caught = {}, used = used }, 5)
			expect(judge.tally.rings).toBe(5)
			Judge.feed(judge, { way = still(2.8), caught = {}, used = { { slot = 1, t = 121 } } }, 5)
			expect(judge.tally.rings).toBe(5)
		end)

		it("claimed hits throw the body no further than one hazard can", function()
			local quiet = forge(plan, course, function(at, all)
				return { caught = all, way = still(at) }
			end)
			local paid = forge(plan, course, function(at, all, hits)
				return { caught = all, hit = hits, way = still(at) }
			end)
			expect(paid <= quiet * 1.05).toBe(true)
		end)
	end)

	describe("Judge: the dive", function()
		local plan = planTo(2.2, 5)
		local dive = Course.dive(plan, plan.base, "rain")
		local cell, cellAt
		for index, item in dive.items do
			if item.kind == "cell" then
				cell, cellAt = item, index
			end
		end
		local function fly(from: number, to: number, claims: boolean)
			local judge = Judge.new(plan, Course.climb(plan), one)
			Judge.dive(judge, dive)
			local way = {}
			for step = 1, math.floor(dive.seconds / 0.2) do
				local at = step * 0.2
				local inside = at >= cell.t + from - 1e-6 and at <= cell.t + to + 1e-6
				local x, y = Course.lineAt(dive, at)
				if inside then
					x, y = cell.x, cell.y
				elseif at > cell.t + from - 0.6 and at < cell.t + to + 0.6 then
					x, y = 0, 0
				end
				table.insert(way, math.floor(at * 100 + 0.5))
				table.insert(way, math.floor(x * 10 + 0.5))
				table.insert(way, math.floor(y * 10 + 0.5))
			end
			local caught = { 1, 2 }
			if claims then
				table.insert(caught, cellAt)
			end
			Judge.feed(judge, { way = way, caught = caught }, 99)
			return judge.tally
		end

		it("charges the egg after a stay in the cell, not before, and not without it", function()
			expect(fly(0.4, 2, true).charged).toBe(true)
			expect(fly(0.4, 1.2, true).charged).toBe(false)
			expect(fly(0.4, 2, false).charged).toBe(false)
			expect(fly(9, 10, true).charged).toBe(false)
		end)

		it("counts the glow rings that were claimed and near", function()
			local tally = fly(9, 10, false)
			expect(tally.glow).toBe(2)
			local judge = Judge.new(plan, Course.climb(plan), one)
			Judge.dive(judge, dive)
			Judge.feed(judge, { way = { 100, 0, 0 }, caught = { 1, 2, 3, 4, 5, 6, 7, 8, 9 } }, 99)
			expect(judge.tally.glow <= 1).toBe(true)
			expect(judge.tally.plain).toBe(0)
		end)
	end)
end
