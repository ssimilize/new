--[[
	Whoever always plays at the same time (D169, design/wild/DAY60.md hole 2): somebody comes every day for 15 minutes, for 60 days, from each of the
	96 quarters of an hour of a real day. Before, a day of the land went exactly 60 times into a real one, and she saw the same quarter of an hour of the
	land for ever. Now 60 of them are a quarter of an hour short of it: she finds the land where she left it the day before.

	The great things keep out of each other's way as on a server on which nobody calls a Hill or pulls a cord: the giant keeps his sunset, the wonder
	waits behind him, the gong behind both, two quiet minutes in between (systems/hills Clock and Marvel).

	Prints both tables: CLOCK_REPORT=1 lune run scripts/runtime/worker -- core/tests/Clock.spec.luau      (previews/reports/clock.md)
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local Lands, Wonders, Calendar, Firsts =
		t.Content("Lands"), t.Content("Wonders"), t.Content("Calendar"), t.Content("Firsts")
	local Hills, Dusk = t.Shared("Hills", "Config"), t.Shared("Dusk", "Config")
	local QUIET = t.Shared("Hills", "Clock").QUIET
	local Air = t.Shared("Land", "Air")

	local REAL, QUARTER, DAYS = 86400, 900, 60
	local GONG, DUSK, LATE = 420, Dusk.LONG, 600 -- how long they go on; later than that the giant stays away
	local STARTS = { 20800, 20873 } -- real days on which the 60 begin: the result must not hang on the date

	type Span = { number } -- from, till

	-- from is moved behind whatever it would fall into or come too close to. `taken` is in order of time.
	local function free(taken: { Span }, from: number, long: number): number
		local lo, hi = 1, #taken + 1
		while lo < hi do -- the first that is not over long before
			local mid = (lo + hi) // 2
			if taken[mid][2] + QUIET <= from then
				lo = mid + 1
			else
				hi = mid
			end
		end
		while taken[lo] and from + long + QUIET > taken[lo][1] do
			from = math.max(from, taken[lo][2] + QUIET)
			lo += 1
		end
		return from
	end

	local function put(taken: { Span }, from: number, long: number): Span
		local one = { from, from + long }
		local i = #taken + 1
		while i > 1 and taken[i - 1][1] > from do
			i -= 1
		end
		table.insert(taken, i, one)
		return one
	end

	local function each(every: number, first: number, from: number, till: number, fn: (number, number) -> ())
		local n = math.ceil((from - first) / every)
		while n * every + first < till do
			fn(n * every + first, n)
			n += 1
		end
	end

	-- clock = { day, gong, wonder, first, giant = he keeps his sunset }; long(at, n) = of the wonder that begins then
	local function plan(
		clock: any,
		from: number,
		till: number,
		long: (number, number) -> (number, string?)
	): any
		local taken: { Span }, all = {}, { gong = {}, wonder = {}, dusk = {} }
		local sunset = Dusk.HOUR / 24 * clock.day
		local function giant(at: number)
			local comes = free(taken, at, DUSK)
			if comes - at < LATE then
				table.insert(all.dusk, put(taken, comes, DUSK))
			end
		end
		if clock.giant then
			each(3 * clock.day, sunset, from, till, giant)
		end
		each(clock.wonder, clock.first, from, till, function(at, n)
			local lasts, land = long(at, n)
			local one: any = put(taken, free(taken, at, lasts), lasts)
			one.land = land
			table.insert(all.wonder, one)
		end)
		if not clock.giant then
			each(3 * clock.day, sunset, from, till, giant)
		end
		local now, last = from, -math.huge
		while now < till do
			local due = (now // clock.gong + 1) * clock.gong
			local at = free(taken, math.max(due, last + GONG + QUIET), GONG)
			table.insert(all.gong, { at, at + GONG })
			now, last = at, at
		end
		return all
	end

	-- On how many of the days one of these spans goes on for `least` seconds while she is there; the longest row of days without; the fewest in seven days.
	local function meets(spans: { Span }, start: number, least: number): (number, number, number)
		local n, row, gap, days, week = 0, 0, 0, {}, math.huge
		local i = 1
		for day = 1, DAYS do
			local came = start + (day - 1) * REAL
			while spans[i] and spans[i][2] < came do
				i += 1
			end
			local k, met = i, false
			while spans[k] and spans[k][1] < came + QUARTER do
				met = met or math.min(spans[k][2], came + QUARTER) - math.max(spans[k][1], came) >= least
				k += 1
			end
			n += if met then 1 else 0
			row = if met then 0 else row + 1
			gap = math.max(gap, row)
			days[day] = if met then 1 else 0
			if day >= 7 then
				local seven = 0
				for back = day - 6, day do
					seven += days[back]
				end
				week = math.min(week, seven)
			end
		end
		return n, gap, week
	end

	-- The worst of the 96 starts: { fewest, longest gap, fewest in a week, how many never meet it }
	local function worst(spans: { Span }, day: number, least: number): any
		local all = { least = math.huge, gap = 0, week = math.huge, never = 0, sum = 0 }
		for quarter = 0, 95 do
			local n, gap, week = meets(spans, day * REAL + quarter * QUARTER, least)
			if n < all.least then
				all.least, all.at = n, string.format("%02d:%02d", quarter // 4, quarter % 4 * 15)
			end
			all.gap, all.week = math.max(all.gap, gap), math.min(all.week, week)
			all.never += if n == 0 then 1 else 0
			all.sum += n / 96
		end
		return all
	end

	local BEFORE = { day = 1440, gong = 1200, wonder = 3600, first = 0, giant = false }
	local NOW = {
		day = Lands.DAY,
		gong = Wonders.HOUR / 3,
		wonder = Wonders.HOUR,
		first = Wonders.FIRST,
		giant = true,
	}

	local LONGEST = 720
	local function longest(): number
		return LONGEST
	end
	-- The wonders that are built, by turns as content/Wonders says.
	local function built(at: number, n: number): (number, string?)
		local list = Wonders.of(Calendar.day(at))
		local land = list[n % #list + 1]
		return Wonders.ById[land].long, land
	end

	local function regular(every: number, first: number, long: number, day: number): { Span }
		local spans = {}
		each(every, first, day * REAL - every - long, (day + DAYS + 1) * REAL, function(at)
			table.insert(spans, { at, at + long })
		end)
		return spans
	end

	-- What every row wants: least of 60 days, longest gap, fewest in any seven days
	local function rows(clock: any, day: number, long: any): { any }
		local great = plan(clock, (day - 1) * REAL, (day + DAYS + 1) * REAL, long)
		local hour = clock.day / 24
		local any = table.clone(great.gong)
		for _, more in { great.wonder, great.dusk } do
			table.move(more, 1, #more, #any + 1, any)
		end
		table.sort(any, function(a, b)
			return a[1] < b[1]
		end)
		return {
			{ what = "gong, two minutes of it", got = worst(great.gong, day, 120), least = 36, gap = 2 },
			{
				what = "wonder, so long that it counts as seen",
				got = worst(great.wonder, day, Wonders.SEEN),
				gap = 6,
			},
			{ what = "giant at dusk, three minutes of him", got = worst(great.dusk, day, 180), gap = 9 },
			{ what = "one of these three", got = worst(any, day, 120), gap = 1 },
			{
				what = "night of the land, three minutes",
				got = worst(regular(clock.day, 19.8 * hour, 9 * hour, day), day, 180),
				week = 2,
				gap = 6,
			},
			{
				what = "sunrise",
				got = worst(regular(clock.day, Firsts.SUNRISE * hour, 1, day), day, 1),
				week = 2,
				gap = 6,
			},
			{
				what = "sunset, the Hills walk",
				got = worst(regular(clock.day, 18 * hour, 1, day), day, 1),
				week = 2,
				gap = 6,
			},
		}
	end

	-- What design/wild/MORE.md promises, with the numbers that stand there. Each is asked for a single land where it goes from land to land.
	local STEP = Wonders.HOUR / 3
	local More = {
		plays = { every = 0.6 * STEP, long = 200, before = 720 },
		train = { every = 5 * STEP, first = Wonders.FIRST, long = 540, before = 6000 },
		warm = { every = 6 * STEP, long = 3600, before = 7200 },
	}

	local function report(name: string, clock: any)
		if process.env.CLOCK_REPORT ~= "1" then
			return
		end
		print(
			string.format(
				"%s: a day of the land %d s, gong %d s, wonder %d s",
				name,
				clock.day,
				clock.gong,
				clock.wonder
			)
		)
		for _, row in rows(clock, STARTS[1], longest) do
			local w = row.got
			print(
				string.format(
					"| %s | %d (%s) | %.0f | %d | %d | %d |",
					row.what,
					w.least,
					w.at,
					w.sum,
					w.gap,
					w.week,
					w.never
				)
			)
		end
	end

	describe("Whoever always plays at the same time", function()
		it("before D169: a day of 1440 seconds, and most starts never meet the giant", function()
			report("before", BEFORE)
			local list = rows(BEFORE, STARTS[1], longest)
			expect(list[3].got.never > 60).toBe(true) -- of 96
			expect(list[1].got.never > 0 and list[2].got.never > 0).toBe(true)
		end)

		it("meets all of it often enough, from each of the 96 quarters of an hour", function()
			report("now", NOW)
			local fails = {}
			for _, day in STARTS do
				for name, long in { longest = longest, built = built } do
					for _, row in rows(NOW, day, long) do
						local w = row.got
						if
							w.never > 0
							or w.least < (row.least or 1)
							or w.gap > (row.gap or DAYS)
							or w.week < (row.week or 0)
						then
							table.insert(
								fails,
								string.format(
									"%s (%s, day %d): %d days, gap %d, week %d",
									row.what,
									name,
									day,
									w.least,
									w.gap,
									w.week
								)
							)
						end
					end
				end
			end
			expect(fails).toEqual({})
		end)

		it("sees the wonder of every land, and every weather of every open land", function()
			local day = STARTS[1]
			local great = plan(NOW, (day - 1) * REAL, (day + DAYS + 1) * REAL, built)
			local fails = {}
			for _, land in Lands.List do
				if Wonders.ready(land.id) then
					local own = {}
					for _, one in great.wonder do
						if one.land == land.id then
							table.insert(own, one)
						end
					end
					if worst(own, day, Wonders.SEEN).never > 0 then
						table.insert(fails, "wonder of " .. land.id)
					end
				end
				if Lands.open(land.id) then
					local coats: { [string]: { Span } } = {}
					each(NOW.day / 6, NOW.day / 24, (day - 1) * REAL, (day + DAYS + 1) * REAL, function(at)
						local coat = Air.weather(land.id, at + 1)
						coats[coat] = coats[coat] or {}
						table.insert(coats[coat], { at, at + NOW.day / 6 })
					end)
					for coat, spans in coats do
						if worst(spans, day, 60).never > 0 then
							table.insert(fails, coat .. " in " .. land.id)
						end
					end
				end
			end
			expect(fails).toEqual({})
		end)

		it("finds the rounds, the train and the cold kitten of MORE.md in each open land", function()
			local day, open, fails = STARTS[1], 0, {}
			for _, land in Lands.List do
				open += if Lands.open(land.id) then 1 else 0
			end
			for name, row in More do
				local around = if name == "plays" then 1 else open -- these begin in every land, shifted by a third
				for land = 0, around - 1 do
					local w = worst(
						regular(around * row.every, (row.first or 0) + land * row.every, row.long, day),
						day,
						120
					)
					if process.env.CLOCK_REPORT == "1" then
						print(
							string.format(
								"| %s, one land | %d | %.0f | %d | %d |",
								name,
								w.least,
								w.sum,
								w.gap,
								w.never
							)
						)
					end
					if w.never > 0 or w.gap > 20 then
						table.insert(fails, string.format("%s: gap %d", name, w.gap))
					end
				end
			end
			expect(fails).toEqual({})
		end)

		it("no clock goes a whole number of times into a real day", function()
			for name, every in
				{
					day = Lands.DAY,
					gong = STEP,
					wonder = Wonders.HOUR,
					giant = Dusk.EVERY,
					plays = More.plays.every,
					train = More.train.every,
					warm = More.warm.every,
				}
			do
				expect({ name, math.floor(every) == every, REAL % every >= 60 }).toEqual({ name, true, true })
			end
			expect(REAL % Lands.DAY).toBe(QUARTER) -- she goes on where she stopped yesterday
			expect(Dusk.EVERY).toBe(3 * Lands.DAY)
		end)

		it(
			"the gong is a third of a wonder, so each wonder begins when one has just gone to sleep",
			function()
				expect(Hills.EVERY).toBe(STEP) -- systems/hills/src/shared/Config.luau
				expect(Wonders.FIRST).toBe(GONG + QUIET)
			end
		)

		-- Saves hold numbers of land days: a sunrise (Caps, compared with >), and days on which something was paid (compared with ~=).
		it(
			"a save from the days of 1440 seconds goes on: no sunrise waits, and no old day is ever today",
			function()
				for _, at in { STARTS[1] * REAL, STARTS[1] * REAL + 777, STARTS[2] * REAL + 40000 } do
					local sun = (at - Firsts.SUNRISE / 24 * 1440) // 1440
					expect(Firsts.sun(at) > sun + 1).toBe(true) -- she may be one ahead
					expect(at // Lands.DAY > at // 1440 + 1).toBe(true)
				end
			end
		)
	end)
end
