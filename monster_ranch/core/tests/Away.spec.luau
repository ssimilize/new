--[[
	Somebody who stays away and comes back: a save as of day 5, then 12 hours, 3 days, 14 days, 90 days without her, and she joins again,
	on another server, as it is in truth. What must be true each time: nothing she owned is gone, no counter has run away, the first thing
	she can do is in reach, no error, a join costs what a join costs, and it is quiet: at most ONE thing speaks to her in the first 20
	seconds, at most three in the first two minutes. What she finds, second by second: previews/reports/away.md.

	What speaks: the film of the work, or without one the first of the morning (the camera looks there, cue Home.Tells; the others only
	glow, D168), any other film that takes the camera (Hud:Only), a line on the glass (Hud:Toast), and what the server tells her out of
	itself (an event). She touches nothing meanwhile.

	AWAY_LOG=1   prints what happened when, and the times of the joins
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../scripts/lib/layout")
	local process = require("@lune/process")
	local serde = require("@lune/serde")
	local stdio = require("@lune/stdio")

	local USER = 987654321
	local HOUR, DAY = 3600, 86400
	local LEFT = 1790020800 -- a Monday, 20:00 UTC
	local LOG = process.env.AWAY_LOG ~= nil
	local GAPS = {
		{ name = "one night", seconds = 12 * HOUR },
		{ name = "three days", seconds = 3 * DAY },
		{ name = "two weeks", seconds = 14 * DAY },
		{ name = "three months", seconds = 90 * DAY },
	}

	-- Kept and written at the end: to write yields, and a step job of the client must not.
	local said: { string } = {}
	local function say(...: any)
		table.insert(said, string.format(...))
	end
	local function flush()
		if LOG then
			stdio.write(table.concat(said, "\n") .. "\n")
		end
		table.clear(said)
	end

	local function names(side: string): { string }
		local Release = t.Content("Release")
		local was, list = Release.Set, {}
		Release.choose("wild")
		for _, system in Layout.systems(t.Root) do
			if (system :: any)[side] and not Release.Off[system.name] then
				table.insert(list, system.name)
			end
		end
		Release.choose(was)
		return list
	end

	local function copy(value: any): any
		return serde.decode("json", serde.encode("json", value))
	end

	-- A server of its own that begins at this second; row = what the store holds of her.
	local function start(at: number, row: any?): (any, any)
		local adapters = t.MockAdapters.new({ startTime = at })
		adapters.store["player_" .. USER] = if row then copy(row) else nil
		return t.TestKernel.new({ systems = names("server"), adapters = adapters }), adapters
	end

	-- ─── Day 5 ───────────────────────────────────────────────────────────────────────────

	-- Five evenings of an hour and a half: 42 friends, a home on step 5 with four at work, three eggs, a guest with a present, a sack that
	-- is still tied, a light in the bowl at the gate, a letter, a swap, a print that fills.
	local function fill(data: any, now: number)
		local Lines, Stuffs = t.Content("Lines").List, t.Content("Stuffs").List
		local Memories, Ways = t.Content("Memories").List, t.Content("Ways").List
		local Things = t.Shared("Home", "Things")
		local today = t.Content("Calendar").day(now)

		local friends = data.Friends
		friends.monsters, friends.team, friends.next = {}, { "m1", "m2", "m3" }, 43
		local met = {} -- those who may lie in the bowl are not among them yet
		for _, row in Lines do
			if not table.find({ "twinklet", "nullkit", "cometkit" }, row.id) then
				table.insert(met, row.id)
			end
		end
		for n = 1, 42 do
			local mama, memories = n == 1, {}
			for m = 1, if n <= 9 then 9 else 2 do
				memories[Memories[m].id] = "toon 1 " .. (today - 1)
			end
			friends.monsters["m" .. n] = {
				line = if mama then "staticat" else met[n % #met + 1],
				stuff = if mama then "ink" else Stuffs[n // #met % #Stuffs + 1].id,
				coat = false,
				hat = false,
				name = if n == 2 then "Pudding" else "",
				way = if mama then "mama" else Ways[n % #Ways + 1].id,
				at = now - n * 2 * HOUR,
				start = if mama then 3 else 0,
				memories = memories,
			}
			local one = friends.monsters["m" .. n]
			friends.book[one.line .. "_" .. one.stuff] = 1
			friends.trust[one.line] = 6
		end

		for _, reason in { "friend", "toon", "jelly", "step_3", "pages_25" } do
			data.Big.grants[reason] = true
		end
		for _, row in t.Shared("Story", "Config").STEPS do
			data.Story.seen[row.id] = true
		end
		data.Story.step = "done"
		data.Story.sewn.toon, data.Story.sewn.jelly = 2 ^ 12 - 1, 2 ^ 7 - 1

		local home = data.Home
		home.step, home.pieces, home.next = 5, {}, 1
		local function stands(recipe: string, x: number, z: number, size: number?)
			assert(Things.get(recipe), "no such thing: " .. recipe)
			home.pieces["p" .. home.next] = {
				recipe = recipe,
				x = x,
				z = z,
				turn = 0,
				size = size or Things.get(recipe).natural,
			}
			home.next += 1
		end
		stands("work_mill", -14, 4)
		stands("work_garden", 14, 4)
		stands("work_oven", 24, -14)
		stands("work_press", -24, -14)
		stands("home_seed", 6, 20, 1)
		home.pieces.p5.lit, home.pieces.p5.glow = now - HOUR, 1
		local n = 0
		for _, row in t.Content("Decor").List do
			local thing = Things.get(row.id)
			if thing and thing.natural <= 1 and n < 24 then
				stands(row.id, n % 8 * 9 - 32, n // 8 * 9 + 12)
				n += 1
			end
		end
		assert(n == 24, "too few things")
		home.guests.g1 =
			{ line = Lines[5].id, stuff = Stuffs[1].id, gift = { kind = "treat", id = "all", n = 2 } }
		home.invited["u1234567001"] = true
		home.mail[1] = { id = "toon/cottage@jelly", from = "A friend" }
		home.weekly = { week = t.Content("Calendar").week(now), got = { toon = true } }
		home.giant.at, home.moods.m1 = 1, { p1 = 1 }

		for place, row in
			{ mill = { "m4", 1 }, garden = { "m5", 1 }, oven = { "m6", 0 }, press = { "m7", 0 } }
		do
			data.Work.places[place] = { id = row[1], size = row[2], since = now - 2 * DAY, work = 0.3 }
		end
		data.Work.crate, data.Work.at = { fruit = 8, flour = 5, bale = 3, stone = 6 }, now
		data.Work.first, data.Work.soon, data.Work.mornings = false, false, 3

		local function egg(line: number, more: any): any
			local one = {
				line = Lines[line].id,
				coat = false,
				way = "nest",
				at = now - 5 * HOUR,
				seed = 1234567 + line,
				warm = { toon = 600 },
				likes = { toon = 1 },
				bed = false,
				till = false,
				ask = now + 300,
				wish = false,
				granted = 0,
				seen = { toon = true },
				sky = {},
				dyed = false,
				under = false,
			}
			for name, value in more do
				one[name] = value
			end
			return one
		end
		data.Nests.eggs.e1 = egg(3, {})
		data.Nests.eggs.e2 = egg(8, { bed = "jelly", till = now + 10 * HOUR })
		data.Nests.eggs.e3 = egg(9, { bed = "ink", till = now + 34 * HOUR })
		data.Nests.next, data.Nests.carry, data.Nests.dew, data.Nests.jars.rainbow = 4, "e1", 3, 1

		data.Folk.sack = {
			who = "rival_toon",
			line = Lines[11].id,
			stuff = "ink",
			legend = false,
			knots = { 1, 2, 1 },
			step = 2,
			x = 200,
			z = 300,
			home = true,
		}
		data.Folk.wins, data.Folk.opened, data.Folk.since = 4, 1, now - 4 * DAY
		data.Folk.row = { now = 0, best = 2 }
		data.Folk.swaps[1] = {
			at = now - DAY,
			user = false,
			gave = { id = "m90", line = "staticat", stuff = "ink" },
			got = { id = "m9", line = "budling", stuff = "jelly" },
			back = false,
		}
		data.Wild.gate, data.Wild.bowl = true, { lights = 1, away = 0, left = false }

		for _, row in Stuffs do
			data.Bag.stuff[row.id] = 40
		end
		data.Bag.star.all, data.Bag.treat.all = 1800, 5
		for index = 1, 30 do
			data.HeroStudio.owned[t.Content("Wardrobe").List[index].id] = true
		end
		data.HeroStudio.since = now - 5 * DAY
		data.HeroStudio.looks[1] = t.Shared("HeroStudio", "Look")
			.code(t.Shared("HeroStudio", "Look").first(1))
		data.Caps.woken = {}
		for index, row in t.Content("Firsts").List do
			if index <= 4 then
				data.Caps.woken[row.id], data.Caps.been[row.id] = index, true
			end
		end
		data.Caps.up, data.Caps.day = false, 4
		data.Dreams.depth, data.Night.best, data.Night.count = 2, 3, 3
		data.Night.wall[1] = { user = 1234567001, night = today - 1 }
		data.Land.hem.toon = 40

		local meta = data._meta
		meta.created, meta.joins, meta.playSeconds = now - 5 * DAY + 60, 8, 5 * 5400
	end

	-- What the game itself has written when she goes: filled, joined, two minutes in it, left.
	local evening: any
	local function saved(): any
		if not evening then
			local h, adapters = start(LEFT - HOUR)
			local p = h:Join(USER)
			h:Advance(2)
			h:Leave(p)
			local row = adapters.store["player_" .. USER]
			fill(row.data, LEFT - 120)
			h, adapters = start(LEFT - 120, row)
			p = h:Join(USER)
			h:Advance(120)
			h:Leave(p)
			evening = copy(adapters.store["player_" .. USER])
			expect(t.warnings).toEqual({})
			local large = 0
			for _, piece in evening.data.Home.pieces do
				large += if piece.size > t.Shared("Home", "Things").get(piece.recipe).natural then 1 else 0
			end
			expect(large).toBe(1) -- the seed, with a light of the home in it
		end
		return evening
	end

	-- ─── She comes back ──────────────────────────────────────────────────────────────────

	-- What of a is not in b any more, or is less there: { path }. New things and larger numbers are no loss.
	local function lost(a: any, b: any, path: string, out: { string })
		if type(a) == "table" then
			if type(b) ~= "table" then
				table.insert(out, path .. " is gone")
				return
			end
			for name, value in a do
				lost(value, b[name], path .. "." .. tostring(name), out)
			end
		elseif type(a) == "number" and type(b) == "number" then
			if b < a then
				table.insert(out, string.format("%s: %s is %s", path, tostring(a), tostring(b)))
			end
		elseif a ~= b and a ~= false then -- what was nothing can only have become something
			table.insert(out, string.format("%s: %s is %s", path, tostring(a), tostring(b)))
		end
	end

	-- The largest number in a save, and how many things each list holds: what could run away.
	local function counts(data: any): { [string]: number }
		local out = {}
		for name, section in data do
			local function walk(value: any, path: string)
				if type(value) == "table" then
					local n = 0
					for key, inner in value do
						n += 1
						walk(inner, path .. "." .. tostring(key))
					end
					out["#" .. path] = n
				elseif type(value) == "number" then
					out[path] = value
				end
			end
			walk(section, name)
		end
		return out
	end

	-- What is less there by design, and what must have become of it: see "what was under way is finished".
	local TURNS = {
		"^%.Work%.places%.%l+%.work:", -- it is finished: `done`
		"^%.Work%.crate%.", -- the garden and the mill fill them, the oven and the press take out of them
		"^%.Nests%.eggs%.e1%.ask", -- the wish of the egg on her back comes
		"^%.Nests%.eggs%.e1%.wish",
		"^%.Nests%.eggs%.e1%.sky%.", -- two minutes under a golden sky, or a rainbow that has dyed it
		"^%.Folk%.sack%.[xz]:", -- it lies at her gate, and her ranch may be another one
		"^%.Wild%.bowl",
		"^%.Home%.pieces%.p5%.", -- the seed is a flower
		"^%._meta%.",
	}

	-- She is back: { h, p, was, now, began = events before the first second, events = { { at, name, payload } } }, two minutes later.
	local returns: { [number]: any } = {}
	local function back(gap: any): any
		local one = returns[gap.seconds]
		if one then
			return one
		end
		local row = saved()
		table.clear(t.warnings)
		local h = start(LEFT + gap.seconds, row)
		local p = h:Join(USER)
		one = { h = h, p = p, was = row.data, events = {}, tells = {} }
		local seen = 0
		for second = 1, 120 do
			h:Advance(1)
			local all = h:Events(p)
			for index = seen + 1, #all do
				table.insert(
					one.events,
					{ at = second, name = all[index].name, payload = all[index].payload }
				)
			end
			seen = #all
			local hold = h:Session(p, "Hold")
			if hold and hold.now and not one.held then
				one.held = { at = second, line = hold.now.line }
			elseif one.held and not one.held.till and not (hold and hold.now) then
				one.held.till = second
			end
			if second == 4 then -- she stands at her gate: what the film is going to show
				local at = h:System("Mount"):Where(p)
				one.at = { x = at.x, z = at.z }
				one.owner = h:System("Home"):Owner(at.x, at.z, at.y) -- now: later the ranch may walk away with her
				one.tells = copy(h:Session(p, "Home").morning or {})
				one.work = copy(h:Session(p, "Work").morning or false)
			end
		end
		one.now, one.warnings = copy(h.kernel.Data:Get(p)), table.clone(t.warnings)
		one.hold = h:Session(p, "Hold")
		say("== away for %s", gap.name)
		for _, event in one.events do
			say("  %3d s  %s %s", event.at, event.name, serde.encode("json", event.payload or {}))
		end
		say("  work %s", serde.encode("json", one.work or {}))
		for _, tell in one.tells do
			say(
				"  tell %s %s, %.0f studs from her",
				tell.name,
				tostring(tell.act),
				math.sqrt((tell.x - one.at.x) ^ 2 + (tell.z - one.at.z) ^ 2)
			)
		end
		if one.held then
			say("  %s lies in her hands from %d to %s", one.held.line, one.held.at, tostring(one.held.till))
		end
		local loose, tied = 0, 0
		for _, lump in h:Session(p, "Wild").blankets or {} do
			loose += if lump.knots == 0 then 1 else 0
			tied += if lump.knots > 0 then 1 else 0
		end
		say("  blankets: %d without a knot, %d tied", loose, tied)
		say("  asks %s", serde.encode("json", one.now.Village.asks))
		for _, line in one.warnings do
			say("  WARN %s", line)
		end
		flush()
		returns[gap.seconds] = one
		return one
	end

	-- A sum of its own: the seconds she has played, a day by its number, bits.
	local CLOCKS = {
		"^_meta",
		"^Wild%.rests",
		"^Nests%.eggs%.%w+%.warm",
		"^Caps%.day",
		"^Home%.came",
		"^Pulse%.day",
		"^Story%.sewn",
		"^Friends%.book",
		"^Caps%.calls%.", -- days since her first evening
		"^Nests%.eggs%.%w+%.sky%.", -- seconds under a sky
		"%.[xz]$", -- a place
	}

	-- What the server says into the quiet: where she stands and what walks off is no word to her.
	local SILENT = { ["Mount.Put"] = true, ["Wild.Gone"] = true, ["Wild.Herd"] = true }
	local function words(one: any, till: number): { string }
		local out, last = {}, nil
		if one.held and one.held.at <= till then
			table.insert(out, one.held.line .. " into her hands at " .. one.held.at)
		end
		if one.work then
			table.insert(out, "film: what was made meanwhile")
		elseif one.tells[1] then
			table.insert(out, "told: " .. one.tells[1].name)
		end
		for _, event in one.events do
			-- Whoever came into her hands jumps down and is a friend now: that is the end of the same story.
			if event.name == "Friends.Joined" and one.held and one.held.at < event.at then
				last = event.at
			end
			if event.at <= till and not SILENT[event.name] and event.at ~= last then
				table.insert(out, event.name .. " at " .. event.at) -- what comes in one second is one thing
				last = event.at
			end
		end
		return out
	end

	for _, gap in if process.env.AWAY_CLIENT then {} else GAPS do
		describe("She was away for " .. gap.name, function()
			it("nothing she owned is gone", function()
				local one, out = back(gap), {}
				lost(one.was, one.now, "", out)
				local gone = {}
				for _, line in out do
					local fine = false
					for _, path in TURNS do
						fine = fine or string.find(line, path) ~= nil
					end
					if not fine then
						table.insert(gone, line)
					end
				end
				expect(gone).toEqual({})
			end)

			it("what was under way is finished and waits for her", function()
				local one = back(gap)
				for place in one.was.Work.places do
					expect(one.now.Work.places[place].done ~= nil).toBe(true)
				end
				local eggs, ripe = one.now.Nests.eggs, 0
				for _, id in { "e2", "e3" } do
					expect(eggs[id].till).toBe(one.was.Nests.eggs[id].till)
					ripe += if eggs[id].till <= LEFT + gap.seconds then 1 else 0
				end
				expect(ripe).toBe(if gap.seconds < DAY then 1 else 2)
				expect(one.now.Home.pieces.p5.recipe).toBe(
					if gap.seconds < DAY then "home_seed" else "home_bloom_toon"
				)
				expect(one.now.Home.guests.g1).toEqual(one.was.Home.guests.g1)
			end)

			it("whoever has sat in the bowl is hers now, or in her hands", function()
				local one = back(gap)
				expect(one.was.Wild.bowl ~= false).toBe(true)
				local before, after = 0, 0
				for _ in one.was.Friends.monsters do
					before += 1
				end
				for _ in one.now.Friends.monsters do
					after += 1
				end
				local holds = one.hold and one.hold.now ~= nil and one.hold.now ~= false
				expect(one.now.Wild.bowl ~= false or after > before or holds == true).toBe(true)
			end)

			it("no counter has run away", function()
				local one = back(gap)
				local was, much = counts(one.was), {}
				local today = t.Content("Calendar").day(LEFT + gap.seconds)
				for path, n in counts(one.now) do
					local before, clock = was[path] or 0, false
					for _, one_of in CLOCKS do
						clock = clock or string.find(path, one_of) ~= nil
					end
					-- a moment, a day or a period may go on; a heap may not: twenty more is a crate that was filled
					if n < 1e6 and n - before > 20 and math.abs(n - today) > 1 and not clock then
						table.insert(much, string.format("%s: %g is %g", path, before, n))
					end
				end
				expect(much).toEqual({})
			end)

			it("no error, no warning", function()
				expect(back(gap).warnings).toEqual({})
			end)

			it("the first thing she can do is in reach", function()
				local one = back(gap)
				local near = math.huge
				for _, tell in one.tells do
					near = math.min(near, math.sqrt((tell.x - one.at.x) ^ 2 + (tell.z - one.at.z) ^ 2))
				end
				expect(near < 20).toBe(true)
				expect(one.owner).toBe(one.p)
			end)

			it("at most four others glow meanwhile", function()
				local one = back(gap)
				expect(#one.tells - (if one.work then 0 else 1) <= 4).toBe(true)
			end)

			it("at most one thing speaks in the first twenty seconds", function()
				local list = words(back(gap), 20)
				if #list > 1 then
					error(#list .. " speak: " .. table.concat(list, "; "), 0)
				end
			end)

			it("at most three speak in the first two minutes", function()
				local list = words(back(gap), 120)
				if #list > 3 then
					error(#list .. " speak: " .. table.concat(list, "; "), 0)
				end
			end)
		end)
	end

	local case: any = if process.env.AWAY_CLIENT then function() end else describe
	case("She comes back", function()
		it("a join costs no more than twice a normal one", function()
			-- The first three seconds of a server that has only her; the best of three to twelve rounds: this PC has other work.
			local best: { [number]: number } = {}
			local row = saved()
			local order = { 60, 12 * HOUR, 3 * DAY, 14 * DAY, 90 * DAY }
			local function dear(): boolean
				for _, ms in best do
					if ms > 2 * best[60] + 5 then
						return true
					end
				end
				return false
			end
			for turn = 1, 12 do
				if turn > 3 and not dear() then
					break
				end
				for n = 1, #order do
					local seconds = order[(n + turn) % #order + 1]
					local h = start(LEFT + seconds, row)
					local clock = os.clock()
					h:Join(USER)
					h:Advance(3)
					best[seconds] = math.min(best[seconds] or math.huge, 1000 * (os.clock() - clock))
				end
			end
			for seconds, ms in best do
				say("join after %d h: %.1f ms", seconds // HOUR, ms)
			end
			flush()
			expect(dear()).toBe(false)
		end)

		it("one who knows all three of the bowl gets something for her light as well", function()
			local row = copy(saved())
			for _, line in { "twinklet", "nullkit", "cometkit" } do
				row.data.Friends.book[line .. "_ink"] = 1
			end
			table.clear(t.warnings)
			local h = start(LEFT + 12 * HOUR, row)
			h:Join(USER)
			h:Advance(20)
			expect(t.warnings).toEqual({})
		end)

		it("the egg that hopped after her does not hold a wish of yesterday against her", function()
			local row = copy(saved())
			local egg = row.data.Nests.eggs.e1
			egg.way, egg.sits, egg.wish, egg.ask = "lostEgg", 1, { kind = "sit", size = 1 }, LEFT + 10
			row.data.Nests.carry, row.data.Nests.tail, row.data.Wild.bowl = false, "e1", false
			local h = start(LEFT + 14 * DAY, row)
			local p = h:Join(USER)
			h:Advance(20)
			for _, event in h:Events(p, "Nests.Sat") do
				error("within twenty seconds it is told: " .. serde.encode("json", event.payload or event), 0)
			end
		end)

		it("the one underneath gets up when she has looked round, not under the first film", function()
			local row = copy(saved())
			row.data.Home.giant.at, row.data.Wild.bowl = 2, false
			local h = start(LEFT + 14 * DAY, row)
			local p = h:Join(USER)
			for second = 1, 30 do
				h:Advance(1)
				if #h:Events(p, "Home.Rises") > 0 then
					error("he rises after " .. second .. " seconds; the film lasts until 20", 0)
				end
			end
		end)
	end)

	-- ─── On her screen ───────────────────────────────────────────────────────────────────

	-- The real client is dear (a minute): two weeks, and no light in the bowl, as with most. AWAY_CLIENT=<hours> for another gap,
	-- AWAY_BOWL=1 with the light, AWAY_SECONDS=120 for all of the two minutes.
	describe("On her screen", function()
		local early: { string }?, broken: { string } = nil, {}
		local function run()
			if early then
				return
			end
			local hours = tonumber(process.env.AWAY_CLIENT) or 14 * 24
			local row = copy(saved())
			if not process.env.AWAY_BOWL then
				row.data.Wild.bowl = false
			end
			local h = start(LEFT + hours * HOUR, row)
			local p = h:Join(USER)
			local began = os.clock()
			local c = t.ClientHarness.new(h, p, { clients = names("client"), ground = false, quality = 1 })
			local at, spoke, held = 0, {}, false
			local function note(kind: string, what: string)
				say("  %5.1f s  %-6s %s", at, kind, what)
				if kind ~= "over" and not (kind == "film" and what == "wake") then -- "wake" is the frame round its lights
					table.insert(spoke, { at = at, what = kind .. " " .. what })
				end
			end
			local Core, Hud = c.kernel.Core, c.kernel:Get("Hud")
			local function spy(owner: any, name: string, told: (...any) -> ())
				local real = owner[name]
				owner[name] = function(self, ...)
					told(...)
					return real(self, ...)
				end
			end
			spy(Hud, "Toast", function(one)
				local text = if type(one) == "string" then one else one.Text
				note("line", if type(text) == "table" then text[1] else tostring(text))
			end)
			spy(Core.UI.Hud, "Only", function(why, only)
				note(if only then "film" else "over", why)
			end)
			spy(Core.Stage.Sound, "Play", function(name)
				if LOG then
					say("  %5.1f s  sound  %s", at, tostring(name))
				end
			end)
			c.kernel:_cue("Home.Tells"):Connect(function(tell)
				note("tell", tell.name .. " " .. tostring(tell.act))
			end)
			local seen = 0
			for second = 1, tonumber(process.env.AWAY_SECONDS) or 30 do
				local parts = if second <= 25 then 5 else 2
				for part = 1, parts do
					at = second - 1 + part / parts
					c:Advance(1 / parts, 1 / parts)
				end
				local hold = h:Session(p, "Hold")
				if hold and hold.now and not held then
					held = true
					note("hands", hold.now.line)
				end
				for index = seen + 1, #c.events do
					local event = c.events[index]
					say("  %5.1f s  event  %s %s", at, event.name, serde.encode("json", event.payload or {}))
				end
				seen = #c.events
			end
			local problems = c:Problems()
			for _, one in problems do
				say("  PROBLEM %s", string.sub(tostring(one), 1, 400))
			end
			say("  %.0f s of this PC", os.clock() - began)
			flush()
			early = {}
			for _, one in spoke do
				if one.at <= 20 then
					table.insert(early :: { string }, string.format("%s at %.1f", one.what, one.at))
				end
			end
			for _, one in problems do
				table.insert(broken, string.sub(tostring(one), 1, 300))
			end
		end

		it("at most one thing speaks in the first twenty seconds", function()
			run()
			if #(early :: { string }) > 1 then
				error(#(early :: { string }) .. " speak: " .. table.concat(early :: { string }, "; "), 0)
			end
		end)

		it("nothing breaks", function()
			run()
			expect(broken).toEqual({})
		end)
	end)
end
