--[[
	A save on day 1, 7, 30 and 100 of somebody who plays two hours a day: written as JSON as Roblox does it, read back, the whole
	open world started with it, left and compared. Sizes and findings: previews/reports/saves.md.

	SAVE_SIZES=1   prints the table of sizes
	SAVE_FAULTS=1  the known faults run as plain cases and fail with what is wrong today. Without it such a case passes as long as the
	               fault is there, and fails once it is mended: then make it an `it`.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Layout = require("../../scripts/lib/layout")
	local process = require("@lune/process")
	local stdio = require("@lune/stdio")
	local serde = require("@lune/serde")
	local USER = 987654321
	local DAY = 86400

	-- `says` = how it fails today, so that a broken spec is not taken for the fault.
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.SAVE_FAULTS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this fault is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

	-- What the store of Roblox refuses or gives back as something else: text of the first such place, or nil.
	local function breaks(value: any, path: string, seen: { [any]: boolean }?): string?
		local kind = type(value)
		if kind == "number" then
			return if value ~= value or math.abs(value) == math.huge
				then path .. " is " .. tostring(value)
				else nil
		elseif kind == "string" then
			return if utf8.len(value) then nil else path .. " is no UTF-8"
		elseif kind ~= "table" then
			return if kind == "boolean" then nil else path .. " is a " .. kind
		end
		local above = seen or {}
		if above[value] then
			return path .. " contains itself"
		end
		above[value] = true
		local n, texts = 0, 0
		for name, inner in value do
			if type(name) == "string" then
				texts += 1
			else
				n += 1
			end
			local bad = breaks(inner, path .. "." .. tostring(name), above)
			if bad then
				return bad
			end
		end
		above[value] = nil
		if n > 0 and texts > 0 then
			return path .. " has numbers and names as keys"
		elseif n ~= #value then
			return path .. " is a list with holes, or has numbers for names"
		end
		return nil
	end

	local function json(value: any): string
		return serde.encode("json", value)
	end

	local function wild(): { string }
		local Release = t.Content("Release")
		local was, list = Release.Set, {}
		Release.choose("wild")
		for _, system in Layout.systems(t.Root) do
			if (system :: any).server and not Release.Off[system.name] then
				table.insert(list, system.name)
			end
		end
		Release.choose(was)
		return list
	end

	local function start(row: any?): (any, any)
		local adapters = t.MockAdapters.new()
		adapters.store["player_" .. USER] = row
		local h = t.TestKernel.new({ systems = wild(), adapters = adapters })
		return h, adapters
	end

	-- Pieces, friends, hours: design/wild/SIM.md (regular: page 100 at 21 h, 200 at 74 h, all 324 at 132 h; step 10 of the home at 52 h).
	local STATES = {
		{
			day = 1,
			friends = 15,
			pages = 15,
			looks = 1,
			memories = 4,
			step = 3,
			pieces = 25,
			cases = 0,
			eggs = 1,
			clothes = 12,
		},
		{
			day = 7,
			friends = 75,
			pages = 75,
			looks = 2,
			memories = 8,
			step = 7,
			pieces = 110,
			cases = 1,
			eggs = 4,
			clothes = 60,
		},
		{
			day = 30,
			friends = 210,
			pages = 185,
			looks = 3,
			memories = 13,
			step = 10,
			pieces = 300,
			cases = 5,
			eggs = 6,
			clothes = 160,
		},
		{
			day = 100,
			friends = 400,
			pages = 324,
			looks = 10,
			memories = 20,
			step = 10,
			pieces = 300,
			cases = 20,
			eggs = 8,
			clothes = 224,
		},
	}

	local function fill(data: any, s: any, now: number)
		local Lines, Stuffs, Memories =
			t.Content("Lines").List, t.Content("Stuffs").List, t.Content("Memories").List
		local Coats, Lands, Wardrobe =
			t.Content("Coats").List, t.Content("Lands").List, t.Content("Wardrobe").List
		local Works, Hats, Ways = t.Content("Works").List, t.Content("Toys").Hats, t.Content("Ways").List
		local Tasks = t.Shared("Tasks", "Config")
		local day = now // DAY
		local much = s.day >= 30
		local friends = data.Friends
		friends.monsters, friends.team, friends.next = {}, { "m1", "m2", "m3" }, s.friends + 1
		for n = 1, s.friends do
			local memories = {}
			for m = 1, math.min(#Memories, s.memories + (if n <= 9 then 10 else 0)) do
				memories[Memories[m].id] = "painted 3 " .. (day - m)
			end
			local mama = n == 1
			friends.monsters["m" .. n] = {
				line = if mama then "staticat" else Lines[n % #Lines + 1].id,
				stuff = if mama then "ink" else Stuffs[n // #Lines % #Stuffs + 1].id,
				coat = if n % 3 == 0 then Coats[n % #Coats + 1].id else false,
				hat = if n % 4 == 0 then Hats[n % #Hats + 1].id else false,
				name = if n % 5 == 0 then "Sir Fluffington the 2nd" else "",
				way = if mama then "mama" else Ways[n % #Ways + 1].id,
				at = now - n * 3600,
				start = if mama then 3 else 0,
				memories = memories,
			}
		end
		for n = 1, s.pages do
			local line, stuff = Lines[(n - 1) % #Lines + 1].id, Stuffs[(n - 1) // #Lines + 1].id
			friends.book[line .. "_" .. stuff] = 2 ^ s.looks - 1
			friends.trust[line] = 8
		end
		for _, row in Coats do
			friends.wardrobe[row.id] = true
		end

		local home, recipes = data.Home, {}
		for _, row in t.Content("Decor").List do
			table.insert(recipes, row.id)
		end
		for _, row in Works do
			table.insert(recipes, "made_" .. row.id)
		end
		local good = {}
		for _, id in recipes do
			if t.Shared("Home", "Things").get(id) then
				table.insert(good, id)
			end
		end
		assert(#good > 20, "too few things")
		home.pieces, home.next, home.step = {}, 3 * s.pieces + 1, s.step
		local function piece(n: number): any
			local id = good[n % #good + 1]
			local natural = t.Shared("Home", "Things").get(id).natural
			return {
				recipe = id,
				x = n % 23 * 4 - 44,
				z = n // 23 * 4 - 40,
				turn = n % 8,
				size = natural,
				by = if n % 6 == 0 then 1234567890 else nil,
			}
		end
		for n = 1, s.pieces do
			home.pieces["p" .. n * 3] = piece(n)
		end
		for n = 1, s.cases do
			local list = {}
			for one = 1, 8 do
				list[one] = piece(n * 8 + one)
				if one > 1 then
					list[one].on, list[one].at = 1, "top"
				end
			end
			home.cases["c" .. n] = list
		end
		for mood = 1, if much then 3 else 1 do
			home.moods["m" .. mood] = {}
			for n = 1, s.pieces // 3 do
				home.moods["m" .. mood]["p" .. n * 3] = 1
			end
		end
		for n = 1, math.min(50, s.day) do
			home.invited["u" .. 1234567000 + n] = true
		end
		for _ = 1, math.min(12, s.day // 3) do
			table.insert(home.mail, { id = "toon/cottage@jelly", from = "A friend with a long name" })
		end
		for _, row in Lines do
			home.likes[row.id] = 3
		end

		if much then -- every light there is, and some of them in things that stand larger than they were made
			for reason in t.Content("Big").GRANTS do
				data.Big.grants[reason] = true
			end
			local large = 0
			for n = 1, s.pieces do
				local one = home.pieces["p" .. n * 3]
				if one.size == 0 and large < 6 then
					large += 1
					one.size = 1 + large % 2
				end
			end
			assert(large == 6, "nothing to make larger")
		end

		for n = 1, s.eggs do
			data.Nests.eggs["e" .. n] = {
				line = Lines[n].id,
				coat = "rainbow",
				way = "nest",
				at = now - 3600,
				seed = 123456789 + n,
				warm = { "ink", "jelly", "ink", "clay" },
				likes = { "swim", "race" },
				bed = false,
				till = false,
				of = { "m1", "m" .. n + 1 },
				ask = now + 3600,
				wish = { kind = "sit", size = 2 },
				granted = 1,
				seen = { toon = true, jelly = true },
				sky = { "thunder", "frost" },
				dyed = false,
				under = false,
			}
		end
		data.Nests.next = s.eggs + 1
		for n = 1, math.min(400, s.friends) // 2 do
			data.Nests.lived["m" .. n .. " m" .. n + 1] = { s.memories, s.memories }
		end
		for _, row in Coats do
			data.Nests.jars[row.id] = 12
			data.Clouds.made[row.id], data.Clouds.used[row.id] = s.day, true
		end

		for n = 1, s.clothes do
			local path = Wardrobe[n].id
			data.HeroStudio.owned[path] = true
			if n % 8 == 0 then
				data.HeroStudio.fresh[path] = true
			end
		end
		for n = 1, if much then 8 else 2 do
			data.HeroStudio.looks[n] = t.Shared("HeroStudio", "Look")
				.code(t.Shared("HeroStudio", "Look").first(n))
		end

		for _, row in Stuffs do
			data.Bag.stuff[row.id] = 2000
		end
		data.Bag.star.all = 34000
		for n = 1, 12 do
			data.Bag.thing[good[n]] = 2
		end
		local rounds = 0
		for id in Tasks.PLACES do
			data.Tasks.done[id] = day
			data.Tasks.tries["way_" .. id] = 12
			rounds += 1
		end
		for n = 1, if much then 69 else 15 do -- 69 places, a flag for each kind and law at most (SIM.md)
			data.Tasks.done["toon_race_" .. n] = day
			data.Tasks.flags["toon_race_" .. n] = { won = 3, s = 41.25 }
			data.Tasks.ponds["pond_" .. n] = { size = 2, at = now, play = 123456, full = false }
		end
		for _, row in t.Content("Firsts").List do
			if much or #row.id % 3 == 0 then
				data.Caps.woken[row.id], data.Caps.been[row.id] = s.day, true
			end
		end
		for _, row in Ways do
			data.Chords.open[row.id], data.Chords.met[row.id] = true, true
			data.Odd.capped[row.id] = true
			data.Wild.rests[row.id] = 1234567
		end
		for _, id in good do
			data.Chain.played[id] = true
		end
		for _, row in Lands do
			data.Clouds.paid[row.id], data.Land.hem[row.id] = day, 400
			data.Odd.pictures[row.id], data.Walk.patches[row.id] = 3, true
			data.Story.sewn[row.id], data.Story.silver[row.id] = 2 ^ 20 - 1, 2 ^ 9 - 1
			data.Hills.egg[row.id .. "_1"], data.Hills.helped[row.id .. "_1"] = day, 40
			data.Hills.wonders[row.id] = day // 7
			data.Dreams.seen[row.id .. "_a"] = true
		end
		for n = 1, if much then 100 else 3 do
			data.Hud.hides["u" .. 1234567000 + n] = now
		end
		for n = 1, if much then 200 else s.day do
			data.Night.homes[tostring(1234567000 + n)] = day
		end
		for n = 1, math.min(12, s.day) do
			data.Night.wall[n] = { user = 1234567000 + n, night = day }
		end
		for n = 1, 68 do
			data.Ring.habit[n] = 16
		end
		for n = 1, math.min(20, s.day) do
			data.Folk.swaps[n] = {
				at = now - 3 * DAY,
				user = false,
				gave = { id = "m999", line = "staticat", stuff = "ink" },
				got = { id = "m998", line = "budling", stuff = "jelly" },
				back = false,
			}
		end
		for n = 1, if much then 27 else 6 do
			data.Folk.beaten["champion_" .. n], data.Folk.met["champion_" .. n] = 9, { day = day, losses = 2 }
		end
	end

	local function size(data: any): ({ [string]: number }, number)
		local by, all = {}, 0
		for name, section in data do
			by[name] = #json(section) + #name + 4
			all += by[name]
		end
		return by, all
	end

	-- How the two differ, by path; numbers that run on (when she was seen last) are left out by the caller.
	local function differ(a: any, b: any, path: string, out: { string })
		if type(a) ~= "table" or type(b) ~= "table" then
			if a ~= b then
				table.insert(out, string.format("%s: %s is %s", path, tostring(a), tostring(b)))
			end
			return
		end
		for name, value in a do
			differ(value, b[name], path .. "." .. tostring(name), out)
		end
	end

	describe("A save of a hundred days", function()
		it("the whole open world begins with nothing the store would refuse", function()
			local h, adapters = start()
			local p = h:Join(USER)
			h:Advance(180)
			expect(breaks(h.kernel.Data:Get(p), "data")).toBeNil()
			h:Leave(p)
			expect(breaks(adapters.store["player_" .. USER], "row")).toBeNil()
		end)

		for _, s in STATES do
			it("day " .. s.day .. ": through JSON and back, what she owns is there", function()
				local h, adapters = start()
				local p = h:Join(USER)
				h:Advance(2)
				h:Leave(p)
				local row = adapters.store["player_" .. USER]
				fill(row.data, s, h.kernel.Clock.Now())
				expect(breaks(row, "row")).toBeNil()
				local by, all = size(row.data)
				expect(all < 1000000).toBe(true) -- a quarter of what a key holds
				if process.env.SAVE_SIZES then
					local names = {}
					for name in by do
						table.insert(names, name)
					end
					table.sort(names)
					stdio.write("day " .. s.day .. " all " .. all)
					for _, name in names do
						stdio.write(" " .. name .. "=" .. by[name])
					end
					stdio.write("\n")
				end

				-- The check of every save (Storable.fit): below 2 ms on the largest.
				local Storable, meter = t.Core("server", "Storable"), t.Quiet.Meter()
				for _ = 1, 40 do
					local began = os.clock()
					local same = Storable.fit(row.data, nil, error)
					meter:Add((os.clock() - began) * 1000)
					meter:Look()
					expect(same == row.data).toBe(true)
				end
				if process.env.SAVE_SIZES then
					stdio.write(string.format("day %d the check takes %.2f ms\n", s.day, meter:Average()))
				end
				expect(meter:Average() < 2).toBe(true)

				local text = json(row)
				local other, store = start(serde.decode("json", text))
				local before = serde.decode("json", text).data
				local q = other:Join(USER)
				expect(other.kernel.Data:Get(q) ~= nil).toBe(true)
				for _, warning in t.warnings do
					error("the server warned: " .. warning)
				end
				other:Advance(95) -- one autosave
				other:Leave(q)
				local after = serde.decode("json", json(store.store["player_" .. USER])).data
				expect(breaks(after, "after")).toBeNil()
				local out = {}
				differ(before.Friends.monsters, after.Friends.monsters, "monsters", out)
				differ(before.Friends.book, after.Friends.book, "book", out)
				differ(before.Home.pieces, after.Home.pieces, "pieces", out)
				differ(before.Home.cases, after.Home.cases, "cases", out)
				differ(before.Home.mail, after.Home.mail, "mail", out)
				differ(before.Nests.jars, after.Nests.jars, "jars", out)
				for name in before.Nests.eggs do
					if not after.Nests.eggs[name] then
						table.insert(out, "egg " .. name .. " is gone")
					end
				end
				differ(before.HeroStudio.owned, after.HeroStudio.owned, "owned", out)
				differ(before.HeroStudio.looks, after.HeroStudio.looks, "looks", out)
				differ(before.Story.sewn, after.Story.sewn, "sewn", out)
				differ(before.Tasks.flags, after.Tasks.flags, "flags", out)
				differ(before.Bag.thing, after.Bag.thing, "thing", out)
				differ(before.Big.grants, after.Big.grants, "grants", out)
				differ(before.Caps.woken, after.Caps.woken, "woken", out)
				differ(before.Night.homes, after.Night.homes, "homes", out)
				expect(out).toEqual({})
			end)
		end
	end)

	describe("One bad value", function()
		-- The store of Roblox throws for what JSON cannot say, and nothing of that key is written.
		local function strict(adapters: any)
			local plain = adapters.DataStore.Update
			adapters.DataStore.Update = function(self, key, transform)
				local bad: string? = nil
				local ok, result = plain(self, key, function(old)
					local new = transform(old)
					bad = new and breaks(new, "row")
					return if bad then nil else new
				end)
				if bad then
					return false, "104: Cannot store " .. bad
				end
				return ok, result
			end
		end

		it("in one section leaves the others their save", function()
			local adapters = t.MockAdapters.new()
			strict(adapters)
			local h = t.TestKernel.new({ systems = { "bag", "settings" }, adapters = adapters })
			local p = h:Join(USER)
			h:System("Bag"):Add(p, "star", "all", 500, "test")
			h:Section(p, "Settings").music = 0 / 0 -- as a division by zero in any one of 35 systems would
			h:Advance(200)
			h:Leave(p)
			h:Advance(400)
			local row = adapters.store["player_" .. USER]
			expect(row.data and row.data.Bag and row.data.Bag.star.all).toBe(500)
		end)
	end)

	describe("A swap", function()
		-- Both saves are asked for at once, but they are two keys: the server stops after the first.
		known(
			"leaves each friend once when the server dies between the two saves",
			"expected 0 to be 1",
			function()
				local h = t.TestKernel.new({ systems = { "big", "friends" } })
				local a, b = h:Join(USER), h:Join(USER + 1)
				local Friends = h:System("Friends")
				local id = Friends:Join(a, { line = "budling", stuff = "ink", way = "giveBack" })
				Friends:Leave(a, id)
				h:Advance(100)
				local store = h.adapters.store
				local function count(): number
					local n = 0
					for _, user in { USER, USER + 1 } do
						for _, one in store["player_" .. user].data.Friends.monsters do
							n += if one.line == "budling" then 1 else 0
						end
					end
					return n
				end
				expect(count()).toBe(1)
				local plain, calls = h.adapters.DataStore.Update, 0
				h.adapters.DataStore.Update = function(...)
					calls += 1
					if calls > 1 then
						return false, "the server is gone"
					end
					return plain(...)
				end
				local new, why = Friends:Move(a, id, b)
				if not new then
					error("NOT MOVED " .. tostring(why))
				end
				h:Advance(5)
				expect(count()).toBe(1)
			end
		)
	end)
end
