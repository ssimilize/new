--[[
	Half a year without the engine: three players (20, 45 and 90 minutes a day, alone, from the first day of the release) who do nothing but follow the
	caps and what calls them. What there is comes from the rows of the game as it stands: herds, guests, places of tasks, golden things, wonders,
	Hills. Is there something new for them on every day?

	NEWS_TABLE=1 timeout 170 lune run scripts/runtime/worker -- systems/caps/tests/year.spec.luau     writes previews/reports/news.md

	A guess, not a measurement: how fast somebody grows (GROWS), that the way takes a minute and a half (to one that is found 20 seconds) and the play
	two, that between two caps she strolls through a land, that she can build something new every three quarters of an hour, that she takes somebody else along once a week and with every new family, that she walks past
	every fifth sleeper, that nobody else is there. She finds nothing by herself, so the row is used up as fast as it can be.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local Calendar, Firsts, Lands = t.Content("Calendar"), t.Content("Firsts"), t.Content("Lands")
	local Opening = t.Content("Opening")
	local Herds, Hills, Tasks =
		t.Shared("Wild", "Herds"), t.Shared("Hills", "Config"), t.Shared("Tasks", "Config")
	local Dusk, Visit, Need = t.Shared("Dusk", "Config"), t.Shared("Dusk", "Visit"), t.Shared("Care", "Need")
	local Twelve, Air, Cast = t.Shared("Land", "Twelve"), t.Shared("Land", "Air"), t.Shared("Folk", "Cast")
	local DAY, DAYS = 86400, 180
	local BEAT, WAY, SHORT, PLAY = 10, 90, 20, 120 -- seconds
	local STROLL = 14 -- studs a second
	local Loves, Turns, Dreamt = t.Content("Loves"), t.Shared("Folk", "Turns"), t.Shared("Dreams", "Places")
	-- What home does not say yet is not in the table: Home:Unbuilt.
	local BUILDS = string.find(
		require("@lune/fs").readFile("systems/home/src/server/init.luau"),
		"function Home:Unbuilt",
		1,
		true
	)
	local ZERO = 20000 * DAY + 15 * 3600
	local MINE = { x = -600, y = 0, z = -600 }

	-- After so many hours of play: lights, step of her home, friends, winners among them, hearts (the bot of one week, DAY60).
	local GROWS = {
		{ 0, 3, 1, 2, 0, 1 },
		{ 0.9, 3, 2, 9, 1, 6 },
		{ 2.6, 5, 4, 24, 3, 8 },
		{ 6, 7, 7, 47, 6, 10 },
		{ 15, 9, 8, 60, 9, 11 },
		{ 43, 12, 10, 90, 20, 12 },
	}
	local function grown(hours: number, what: number): number
		local value = 0
		for _, row in GROWS do
			if hours >= row[1] then
				value = row[what]
			end
		end
		return value
	end

	-- One player, `days` long, `minutes` a day; starts on the day `start` of the release. { [day] = { news } }, calls = { [id] = own day }
	-- `loyal`: her first three stay with her for ever.
	local function run(minutes: number, days: number, start: number?, loyal: boolean?): any
		local h: any
		local at, hours = MINE, 0
		local has, pages, flags, knows, asks, worn, beaten = {}, {}, {}, {}, {}, {}, {}
		local three = { { memories = {}, n = 1 }, { memories = {}, n = 2 }, { memories = {}, n = 3 } }
		local met, joined = 0, 4
		local built, belt, dreamt = 0, {}, {}
		local function now(): number
			return h.adapters.Clock.Now()
		end
		local function hour(): number
			return now() / Lands.DAY * 24 % 24
		end
		-- Who is out there now: the herds of the open lands, and the guests of the day in the stuff of that land.
		local herds, till = {} :: { [string]: { any } }, 0
		local function near(x: number, z: number): { any }
			if now() >= till then
				herds, till = {}, now() + 60
			end
			local list = herds[x .. " " .. z]
			if list then
				return list
			end
			list = {}
			herds[x .. " " .. z] = list
			for _, land in Lands.List do
				if not (Lands.open(land.id) and land.x == x and land.z == z) then
					continue
				end
				for n, herd in Herds[land.id] or {} do
					local o, from, till = hour(), herd.from, herd.till
					if if from < till then o >= from and o < till else o >= from or o < till then
						for size = 0, 2 do
							if herd.n[size + 1] > 0 then
								table.insert(list, {
									key = land.id .. n .. "s" .. size,
									line = herd.line,
									stuff = land.stuff,
									size = size,
									x = land.x + herd.x,
									z = land.z + herd.z,
								})
							end
						end
					end
				end
				for n, line in Calendar.guests(Calendar.day(now()), land.id) do
					table.insert(list, {
						key = land.id .. "g" .. line,
						line = line,
						stuff = land.stuff,
						size = 1,
						x = land.x + n * 60,
						z = land.z + 200,
					})
				end
			end
			return list
		end
		local gold = {}
		for _, land in Lands.List do
			for n, recipe in Twelve[land.id] or {} do
				table.insert(gold, {
					natural = true,
					recipe = recipe,
					land = land.id,
					x = land.x - 300 + n * 40,
					z = land.z - 250,
				})
			end
		end
		h = t.TestKernel.new({
			systems = { "caps" },
			startTime = ZERO + (start or 0) * DAY,
			stubs = {
				Mount = {
					Where = function()
						return at
					end,
					Near = function(_, _, x, z, reach)
						return (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
					end,
				},
				Big = {
					Pool = function()
						return grown(hours, 2)
					end,
				},
				Story = {
					Did = function()
						return true
					end,
					Hearts = function()
						return grown(hours, 6)
					end,
				},
				Home = {
					Step = function()
						return grown(hours, 3)
					end,
					Pieces = function()
						return {}
					end,
					Spot = function(_, _, x, z)
						return 552 + x, 117 + z
					end,
					Owner = function()
						return nil
					end,
					Unbuilt = if BUILDS
						then function()
							return if built < math.min(110, hours // 0.75) then "toy" .. built + 1 else nil
						end
						else nil,
				},
				Ring = {},
				Dreams = {
					Fresh = function()
						local list, had = {}, {}
						for line in has do
							local place = Dreamt.of(line).id
							if not dreamt[place] and not had[place] then
								had[place] = true
								table.insert(list, place)
							end
						end
						return list
					end,
				},
				Friends = {
					List = function()
						return table.create(grown(hours, 4), 1)
					end,
					Team = function()
						return { 1, 2, 3 }
					end,
					Get = function(_, _, id)
						met += 1 -- of all her friends the first ones have won
						return {
							line = "budling",
							stuff = "ink",
							memories = if met % grown(hours, 4) < grown(hours, 5)
								then setmetatable({ fight = "toon 1 0" }, { __index = three[id].memories })
								else three[id].memories,
						}
					end,
					Has = function(_, _, line)
						return has[line] == true
					end,
					Worn = function(_, _, line, coat)
						return worn[line .. "_" .. coat] == true
					end,
					HasPage = function(_, _, line, stuff, look)
						return pages[line .. "_" .. stuff .. (if look then "_" .. look else "")] == true
					end,
				},
				Wild = {
					Near = function(_, x, z)
						return near(x, z)
					end,
					Get = function(_, key)
						for _, land in Lands.List do
							for _, row in near(land.x, land.z) do
								if row.key == key then
									return row
								end
							end
						end
						return nil
					end,
					Waits = function()
						return false
					end,
					Ready = function()
						return false
					end,
				},
				Dusk = {
					Now = function()
						local due, n = Visit.due(now())
						local known = {}
						for _, row in Dusk.Giants do
							if Opening.open(row.opens, now()) then
								table.insert(known, row)
							end
						end
						return if #known > 0 and now() - (due - Dusk.EVERY) < Dusk.LONG
							then { giant = Visit.who(n - 1, known).id, land = "toon" }
							else nil
					end,
				},
				Care = {
					Now = function(_, land)
						local sun = Firsts.sun(now())
						local key = Need.pick(land, sun, {})
						return key and { key = key, kind = Need.kind(land, sun), stage = "asks" }
					end,
				},
				Tasks = {
					Flags = function()
						return flags
					end,
				},
				Land = {
					Hour = function()
						return hour()
					end,
					WeatherAt = function(_, x, z)
						return Air.weather(Lands.at(x, z), now())
					end,
					All = function(_, land)
						local list = {}
						for _, row in gold do
							if row.land == land then
								table.insert(list, row)
							end
						end
						return list
					end,
				},
				Hills = {
					Next = function()
						local row = Hills.Rows[now() // 1140 % #Hills.Rows + 1]
						return { land = row.land, hill = row.n }
					end,
					Awake = function()
						return nil
					end,
					Knows = function(_, _, key)
						return knows[key] == true
					end,
				},
				Folk = {
					Beaten = function(_, _, who)
						return beaten[who] == true
					end,
					Where = function(_, who)
						local land = Lands.ById[Cast.Champions[who].land]
						return land.x + 150, land.z - 150
					end,
					Rule = function()
						local law = Turns.now(now())
						return if law and not belt[law] then law else nil
					end,
					Camp = function(_, land)
						return { x = Lands.ById[land].x + 180, z = Lands.ById[land].z }
					end,
				},
				Village = {
					Asks = function()
						return asks
					end,
				},
				Odd = {
					Now = function()
						return if hours > 21 then {} else nil
					end,
				},
			},
		})
		local Caps, bus = h:System("Caps"), h.kernel.Bus
		for _, row in Firsts.List do
			if row.when ~= "Tasks.Done" and row.id ~= "wonder" then
				local land = Lands.ById[row.land or "toon"]
				Caps:Register(row.id, function()
					return { x = land.x - 100, z = land.z + 100 }
				end)
			end
		end
		local today: { string }, kinds = {}, {}
		local seen: { [string]: boolean } = {}
		local out: any = { calls = {}, days = {}, caps = {}, gaps = {} } -- gaps: the longest time of a day with nothing to do and no cap in sight, seconds
		bus:Subscribe("Caps.Woke", function(_, news)
			table.insert(today, news.id)
		end)
		bus:Subscribe("Caps.Called", function(_, news)
			table.insert(today, "CALL " .. news.id)
			out.calls[news.id] = news.day
		end)

		-- She does what lies under the cap. Rows of others change as in the game.
		local firsts = 0
		local function plays(p, up)
			local row = Firsts.ById[up.id]
			if row then
				firsts += 1
				if firsts % 5 ~= 0 or h:Section(p, "Caps").shown[1] then
					local news = table.clone(row.with or {})
					news.cup = news.cup or if row.id == "cup" then 3 else nil
					bus:Publish(row.when, p, news)
				end
				return
			end
			local kind, what = string.match(up.id, "^news (%S+) (.+)$")
			local new = up.id
			if kind == "again" then
				return
			end
			if kind == "family" or kind == "page" or kind == "look" or kind == "coat" then
				local wild = h:System("Wild"):Get(up.key)
				if not wild then
					return
				end
				has[wild.line], pages[wild.line .. "_" .. wild.stuff] = true, true
				local coat: any = Air.weather(up.land, now())
				coat = if coat ~= "clear" then coat else nil
				if coat then
					worn[wild.line .. "_" .. coat] = true
					pages[wild.line .. "_" .. wild.stuff .. "_" .. coat] = true
				end
				bus:Publish(
					"Friends.Page",
					p,
					{ line = wild.line, stuff = wild.stuff, look = coat, first = true }
				)
				if kind == "family" and not loyal then -- somebody of a new family comes along, and the oldest of the three stays at home
					table.insert(three, { memories = {}, n = joined })
					table.remove(three, 1)
					joined += 1
				end
			elseif kind == "flag" then
				local won = flags[what] and flags[what].won or 0
				won = if won == 0 then 1 elseif bit32.band(won, 2) == 0 then won + 2 else 7
				flags[what] = { won = won }
				new ..= " " .. won
				local task
				for _, list in Tasks.PLACES do
					for _, place in list do
						task = if place.id == what then place else task
					end
				end
				bus:Publish("Tasks.Done", p, { task = what, kind = task.kind, land = up.land })
			elseif kind == "memory" then
				for _, one in three do
					if not one.memories[what] then
						one.memories[what] = "toon 1 0"
						new ..= " " .. one.n
						break
					end
				end
				bus:Publish("Friends.Remembered", p, { id = 1, kind = what })
			elseif kind == "champion" then
				beaten[what] = true
				bus:Publish("Folk.Beaten", p, { who = what, kind = "champion", land = up.land })
			elseif kind == "giant" then
				bus:Publish("Dusk.Gone", p, { giant = what, land = up.land, share = 1 })
			elseif kind == "need" then
				local key, need = string.match(what, "^(.+)_(%l+)$")
				bus:Publish("Care.Done", p, { key = key, kind = need, land = up.land })
			elseif kind == "stripe" then
				bus:Publish("Tasks.Done", p, { task = string.match(what, "^(.+)_%l+$"), land = up.land })
			elseif kind == "fire" then
				bus:Publish("Folk.Camp", p, { land = what })
				return -- the row never ends because of it, but nobody calls it new
			elseif kind == "gold" then
				bus:Publish("Land.Touched", p, { recipe = what, size = 0 })
			elseif kind == "body" then
				local recipe, size = string.match(what, "^(.+)_(%d)$")
				bus:Publish("Land.Touched", p, { recipe = recipe, size = tonumber(size) })
			elseif kind == "love" then
				bus:Publish(
					"Ring.Over",
					p,
					{ won = true, loved = Loves[what] ~= nil, kind = "wild", foe = { line = what } }
				)
			elseif kind == "patch" then
				belt[tonumber(string.sub(what, 2)) :: any] = true
				bus:Publish("Folk.Patch", p, { law = tonumber(string.sub(what, 2)), n = 1 })
			elseif kind == "toy" then
				built += 1
				bus:Publish("Home.Placed", p, { recipe = what, slot = "p1" })
			elseif kind == "dream" then
				dreamt[what] = true
				bus:Publish("Dreams.Began", p, { place = what })
			elseif kind == "wonder" then
				bus:Publish("Hills.WonderSeen", p, { land = what, first = true })
			elseif kind == "hill" then
				knows[what] = true
				bus:Publish("Hills.Over", p, { key = what, land = up.land })
			elseif kind == "wish" then
				asks = {}
				bus:Publish("Village.Fitted", p, { wish = what })
			end
			if not seen[new] then
				seen[new] = true
				table.insert(today, kind)
			end
		end

		local p = h:Join(1)
		for day = 1, days do
			if day % 7 == 0 and not loyal then -- once a week she takes somebody else along
				table.insert(three, { memories = {}, n = joined })
				table.remove(three, 1)
				joined += 1
			end
			Opening.pretend((start or 0) + day - 1)
			today, kinds = {}, {}
			-- The folk come with a wish: twelve kinds of them, as long as she has not had each.
			if day % 2 == 0 and day // 2 <= 12 then
				asks = { f1 = { wish = "w" .. day // 2, size = 1 } }
			end
			local caps, way, play, gap, most = 0, 0, 0, 0, 0
			local before, walks = Caps:Up(p), 0
			-- Between two caps she goes round in the lands that are open, another one each quarter of an hour.
			local lands = {}
			for _, land in Lands.List do
				if Lands.open(land.id) then
					table.insert(lands, land)
				end
			end
			local function stroll()
				walks += BEAT
				local land = lands[(day + walks // 900) % #lands + 1]
				local turn, far = walks * STROLL / 420 + day, 420 + 160 * math.sin(walks / 97)
				at = { x = land.x + far * math.cos(turn), y = 0, z = land.z + far * math.sin(turn) }
			end
			for _ = 1, minutes * 60 / BEAT do
				h.adapters.advance(BEAT)
				h.adapters._step()
				hours += BEAT / 3600
				local up = Caps:Up(p)
				gap = if up or play > 0 then 0 else gap + BEAT
				most = math.max(most, gap)
				if play > 0 then
					play -= BEAT
					if play <= 0 then
						plays(p, kinds)
					end
				elseif up then
					if up ~= before then
						before, way = up, 0
						caps += 1
					end
					way += BEAT
					if way >= (if up.near then SHORT else WAY) then
						kinds, at, play, way = table.clone(up), { x = up.x + 20, y = 0, z = up.z }, PLAY, 0
					end
				else
					stroll()
				end
			end
			if play > 0 then
				plays(p, kinds)
			end
			at = MINE
			out.days[day], out.caps[day], out.gaps[day] = today, caps, most
			h:Leave(p)
			h.adapters.advance(DAY - minutes * 60)
			p = h:Join(1)
		end
		Opening.pretend(nil)
		return out
	end

	-- The longest row of days on which nothing was new, up to `till`; and where it ends.
	local function longest(out: any, from: number, till: number): (number, number)
		local most, where, now = 0, 0, 0
		for day = from, till do
			now = if #out.days[day] == 0 then now + 1 else 0
			if now > most then
				most, where = now, day
			end
		end
		return most, where
	end

	local function worst(out: any): number
		local most = 0
		for _, seconds in out.gaps do
			most = math.max(most, seconds)
		end
		return most
	end

	local PLAYERS = { 20, 45, 52, 90 }
	local SOON = 360 -- seconds: never longer without the next cap in sight
	-- YEAR_RULE="dry before-day-30 after": another daily limit, to compare; dry = 99: it always holds
	if process.env.YEAR_RULE then
		local News, n = t.Shared("Caps", "News"), {}
		for word in string.gmatch(process.env.YEAR_RULE, "%d+") do
			table.insert(n, tonumber(word))
		end
		News.DRY = n[1]
		News.DAILY[1].n, News.DAILY[2].n = n[2], n[3]
	end

	-- ─── The table ───────────────────────────────────────────────────────────────────────

	local KINDS = {
		"wish",
		"wonder",
		"hill",
		"champion",
		"look",
		"family",
		"flag",
		"page",
		"gold",
		"stripe",
		"giant",
		"need",
		"body",
		"coat",
		"love",
		"patch",
		"toy",
		"dream",
		"memory",
	}
	local GROUPS =
		{ { 1, 7 }, { 8, 14 }, { 15, 30 }, { 31, 60 }, { 61, 90 }, { 91, 120 }, { 121, 150 }, { 151, 180 } }

	local NOTES = {
		"One cap of the endless row hangs in the sky with each sunrise; between two of them she finds one where she walks, within 300 studs. Of what is used up once",
		"(champion, family, flag, page, gold, stripe, body, love, toy, dream) two a day until day 30, then one, however long she plays: there are some 420 such things",
		"in three lands, seven a day would be gone by day 90. When a look round finds nothing, the next one 20 seconds later also takes what she has only not done today,",
		"up to 400 studs away; the third looks past the daily limit. That is the smallest rule that keeps every evening under six minutes. The others that were counted:",
		"the limit alone: up to 10 minutes with 52 and 15 with 90 minutes a day; one more for every 15 minutes of play (idea of lane start): 8 minutes with 52 (90 not counted to the end);",
		"the limit lifted at once when nothing is there: 7 and 15 minutes, and up to five days without anything new.",
		"",
		if BUILDS
			then ""
			else "**Not in it yet:** toy. Home does not say yet what she could build for the first time (`Home:Unbuilt`).",
	}

	-- "race, herd, CALL dusk, 2 flag, memory"
	local function said(list: { string }): string
		local count, names = {} :: { [string]: number }, {}
		for _, one in list do
			if not count[one] then
				count[one] = 0
				table.insert(names, one)
			end
			count[one] += 1
		end
		for n, name in names do
			local call = string.match(name, "^CALL (.+)$")
			names[n] = if call
				then "**" .. call .. " calls**"
				elseif count[name] > 1 then count[name] .. " " .. name
				else name
		end
		return if #names > 0 then table.concat(names, ", ") else "-"
	end

	local function report(runs: any): string
		local out = {
			"# Half a year of mornings: what is new on each day",
			"",
			"Written by `NEWS_TABLE=1 lune run scripts/runtime/worker -- systems/caps/tests/year.spec.luau`; do not edit. Four players, alone, who start on the day of",
			"the release and do nothing but follow the caps and what calls them. The real rules (`content/Firsts`, `content/Opening`, `caps/News`, `caps/Wants`) on the rows of the",
			"game **as it stands today**: three lands, what is not built is not there. How fast somebody grows, the way (90 s, 20 s to one that is found), the play (120 s)",
			"and that she takes another friend along once a week and with every new family are guesses. She finds nothing by herself, so everything is used up as fast as it can be; the real one has more time.",
			"",
			"A plain word is the row of `content/Firsts` done for the first time; **x calls** an invitation; wish, wonder, hill, champion, look, family, flag, page, gold, stripe (a place under a great weather),",
			"giant (of the dusk), need (of a Hill), body (a golden thing in another size), coat (a page in another weather), love (a family beaten the way it loves),",
			"patch (the rule of the cups), toy (never built), dream (a place never dreamt of) and memory (a first time of one of her three) are the endless row, only when it was never there before. The camp fire of the day and what she does again are not counted.",
			"",
			"## In short",
			"",
			"| Minutes a day | Last sleeper woken | Longest without anything new, to day 60 | From day 60 | Longest with nothing but first times of friends | Longest on one evening with nothing to do and no cap in sight |",
			"|---|---|---|---|---|---|",
		}
		for _, minutes in PLAYERS do
			local run_ = runs[minutes]
			local last, thin, most = 0, 0, 0
			for day, list in run_.days do
				local other = false
				for _, one in list do
					other = other or one ~= "memory"
					if not table.find(KINDS, one) and string.sub(one, 1, 4) ~= "CALL" then
						last = day
					end
				end
				thin = if other then 0 else thin + 1
				most = math.max(most, thin)
			end
			local early, late = longest(run_, 1, 60), longest(run_, 60, DAYS)
			table.insert(
				out,
				string.format(
					"| %d | day %d | %d days | %d days | %d days | %d min %02d s |",
					minutes,
					last,
					early,
					late,
					most,
					worst(run_) // 60,
					worst(run_) % 60
				)
			)
		end
		if runs.loyal then
			local early, late = longest(runs.loyal, 1, 60), longest(runs.loyal, 60, DAYS)
			table.insert(out, "")
			table.insert(
				out,
				string.format(
					"The spec asks for less than 2 and less than 4. With 90 minutes a day and the same three friends for ever it is %d and %d days.",
					early,
					late
				)
			)
		end
		table.insert(out, "")
		table.insert(out, "New things a day, by kind (caps = how many hung on a day):")
		table.insert(out, "")
		table.insert(out, "| Minutes | Days | caps | sleepers | " .. table.concat(KINDS, " | ") .. " |")
		table.insert(out, "|---|---|---|---|" .. string.rep("---|", #KINDS))
		for _, minutes in PLAYERS do
			for _, group in GROUPS do
				local caps, firsts, count = 0, 0, {}
				for day = group[1], group[2] do
					caps += runs[minutes].caps[day]
					for _, one in runs[minutes].days[day] do
						if table.find(KINDS, one) then
							count[one] = (count[one] or 0) + 1
						elseif string.sub(one, 1, 4) ~= "CALL" then
							firsts += 1
						end
					end
				end
				local long, cells = group[2] - group[1] + 1, {}
				for n, kind in KINDS do
					cells[n] = if count[kind] then string.format("%.1f", count[kind] / long) else ""
				end
				table.insert(
					out,
					string.format(
						"| %d | %d to %d | %.1f | %.1f | %s |",
						minutes,
						group[1],
						group[2],
						caps / long,
						firsts / long,
						table.concat(cells, " | ")
					)
				)
			end
		end
		table.insert(out, "")
		for _, line in NOTES do
			table.insert(out, line)
		end
		table.insert(out, "")
		table.insert(out, "## Who starts late")
		table.insert(out, "")
		table.insert(out, "Release day 75, 45 minutes a day; called on her own day, 0 = her first:")
		table.insert(out, "")
		local calls = {}
		for id, day in runs.late.calls do
			table.insert(calls, { id = id, day = day })
		end
		table.sort(calls, function(a, b)
			return a.day < b.day
		end)
		for n, one in calls do
			calls[n] = one.id .. " " .. one.day
		end
		table.insert(out, table.concat(calls, ", ") .. ".")
		table.insert(out, "")
		table.insert(out, "## Day by day")
		table.insert(out, "")
		table.insert(out, "| Day | 20 minutes | 45 minutes | 90 minutes |")
		table.insert(out, "|---|---|---|---|")
		for day = 1, DAYS do
			table.insert(
				out,
				string.format(
					"| %d | %s | %s | %s |",
					day,
					said(runs[20].days[day]),
					said(runs[45].days[day]),
					said(runs[90].days[day])
				)
			)
		end
		return table.concat(out, "\n") .. "\n"
	end

	local only: string? = process.env.YEAR_ONLY -- "20", "45", "52", "90" or "same": this player alone, the whole takes two minutes on a busy PC

	-- YEAR_SHOW=1: what is new in each month, and its longest gap.
	local function show(name: string, out: any)
		if not process.env.YEAR_SHOW then
			return
		end
		print(name, longest(out, 1, 60), longest(out, 60, DAYS))
		local kinds, from = {}, 1
		for day, list in out.days do
			for _, one in list do
				local kind = if table.find(KINDS, one)
					then one
					elseif string.sub(one, 1, 4) == "CALL" then "call"
					else "sleeper"
				kinds[kind] = (kinds[kind] or 0) + 1
			end
			if day % 30 == 0 then
				local names = {}
				for kind, n in kinds do
					table.insert(names, kind .. " " .. n)
				end
				table.sort(names)
				local most, over = 0, 0
				for n = from, day do
					most = math.max(most, out.gaps[n])
					over += if out.gaps[n] > 360 then 1 else 0
				end
				print(
					from .. "-" .. day,
					longest(out, from, day),
					"gap",
					most,
					"days over 360 s",
					over,
					table.concat(names, ", ")
				)
				kinds, from = {}, day + 1
			end
		end
	end

	local runs: { [number]: any } = {}

	describe("Half a year of mornings", function()
		for _, minutes in PLAYERS do
			it(
				minutes
					.. " minutes a day: never two days without anything new before day 60, never four before day 180",
				function()
					if only and only ~= tostring(minutes) then
						return
					end
					local out = run(minutes, DAYS)
					runs[minutes] = out
					show(minutes .. " minutes", out)
					local early = longest(out, 1, 60)
					local late = longest(out, 60, DAYS)
					expect(early < 2).toBe(true)
					expect(late < 4).toBe(true)
					expect(worst(out) <= SOON).toBe(true)
				end
			)
		end

		it(
			"90 minutes a day, and always the same three friends: no four days without anything new",
			function()
				if only and only ~= "same" then
					return
				end
				local out = run(90, DAYS, 0, true)
				runs.loyal = out
				show("same three", out)
				expect(longest(out, 1, 60) < 2).toBe(true)
				expect(longest(out, 60, DAYS) < 4).toBe(true)
				expect(worst(out) <= SOON).toBe(true)
			end
		)

		it("whoever starts on day 75 is called to one thing at a time", function()
			if only then
				return
			end
			local out = run(45, 40, 75)
			local days = {}
			for _, day in out.calls do
				table.insert(days, day)
			end
			table.sort(days)
			expect(#days >= 4).toBe(true)
			for n = 2, #days do
				expect(days[n] - days[n - 1] >= Opening.CALM).toBe(true)
			end
			runs.late = out
			if process.env.NEWS_TABLE then
				require("@lune/fs").writeFile("previews/reports/news.md", report(runs))
			end
		end)
	end)
end
