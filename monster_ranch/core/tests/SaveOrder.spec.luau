--[[
	What is kept by its place in a list. A save says "the second coat", "piece 14 of the patch", "colour 31": whoever puts a row into
	the middle of such a list, takes one out or swaps two changes what every old save means, and no error tells.

	Today's order is written down in lib/SaveOrder.luau. New rows at the end are welcome; write them down as well with
		SAVE_ORDER=1 lune run scripts/runtime/worker -- core/tests/SaveOrder.spec.luau
	which only ever adds. A row of that file is changed by hand only together with a Migrate that turns the old saves round.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs = require("@lune/fs")
	local process = require("@lune/process")
	local FILE = "core/tests/lib/SaveOrder.luau"
	local WAS: { [string]: string } = if fs.isFile(FILE) then require("./lib/SaveOrder") else {}

	local function words(text: string): { string }
		return if text == "" then {} else string.split(text, " ")
	end

	local function ids(list: { any }): { string }
		local out = {}
		for n, row in list do
			out[n] = if type(row) == "table" then row.id else tostring(row)
		end
		return out
	end

	local function numbered(word: string, count: number): { string }
		local out = {}
		for n = 1, count do
			out[n] = word .. n
		end
		return out
	end

	-- "520:-1640" is still the same place when somebody has moved it a little.
	local function near(a: string, b: string): boolean
		local ax, az = string.match(a, "^(%-?%d+):(%-?%d+)$")
		local bx, bz = string.match(b, "^(%-?%d+):(%-?%d+)$")
		return ax ~= nil and bx ~= nil and math.abs(ax - bx) <= 100 and math.abs(az - bz) <= 100
	end

	-- nil: all that was written down stands where it stood. Else what is wrong, and what to do instead.
	local function changed(where: string, keeps: string, was: { string }, now: { string }): string?
		for place, id in was do
			local is = now[place]
			if is ~= id and not (is and near(is, id)) then
				return string.format(
					"%s, place %d: it was %s, now it is %s. %s keeps the place, so old saves would mean something else. "
						.. "Put new rows at the END of the list. What shall go stays in its place under its old id, with a mark "
						.. "(retired = true) for whoever gives it out. Another order needs a new Version and a Migrate.",
					where,
					place,
					id,
					is or "nothing",
					keeps
				)
			end
		end
		return nil
	end

	-- { name in the file, where it stands, what keeps the place, today's list, how many the save can tell apart }
	local LISTS: { { any } } = {}
	local function list(name: string, where: string, keeps: string, now: { string }, most: number?)
		table.insert(LISTS, { name = name, where = where, keeps = keeps, now = now, most = most })
	end

	local Hearts, Lands = t.Content("Hearts"), t.Content("Lands")
	list("coats", "content/Coats.List", "Friends.book (bits)", ids(t.Content("Coats").List), 31)
	list("hearts", "content/Hearts.List", "Story.sewn (bits)", ids(Hearts.List), 32)
	list("silver", "content/Hearts.Silver", "Story.silver (bits)", ids(Hearts.Silver), 32)
	local Tasks = t.Shared("Tasks", "Config")
	for _, land in Lands.List do
		local name = land.id
		list("homes " .. name, "content/Lands homes of " .. name, "Story.sewn (family1 to 4)", land.homes, 4)
		local holes, beds, champions = {}, {}, {}
		for _, row in Tasks.PLACES[name] or {} do
			if row.kind == "hole" then
				table.insert(holes, row.id)
			end
		end
		for _, bed in Lands.BEDS do
			if bed.land == name then
				table.insert(beds, string.format("%d:%d", bed.x, bed.z))
			end
		end
		for who, row in t.Shared("Folk", "Cast").Champions do
			if row.land == name then
				champions[row.n] = who
			end
		end
		list("holes " .. name, "Tasks Config.PLACES, the holes of " .. name, "Story.sewn (hole1 to 6)", holes)
		list("beds " .. name, "content/Lands LEVEL of " .. name, "Walk.bed (b_" .. name .. "_1 ..)", beds)
		list("champions " .. name, "Folk Cast, n in " .. name, "Story.sewn (champion1 to 3)", champions, 3)
	end

	local turns = {}
	for n, row in t.Shared("Folk", "Turns").List do
		turns[n] = row.icon
	end
	list("turns", "Folk Turns.List", "Folk.cup.belt (r1 ..)", turns)
	list(
		"steps",
		"Home Config.STEPS",
		"Home.step (a number)",
		numbered("step", #t.Shared("Home", "Config").STEPS)
	)
	list("toes", "Jelly Toe.COUNT", "Jelly.toes (bits)", numbered("toe", t.Shared("Jelly", "Toe").COUNT), 32)

	local flags = {}
	for name, bit in t.Server("Tasks", "Flags") do
		if type(bit) == "number" then
			flags[math.log(bit, 2) + 1] = name
		end
	end
	list("flags", "Tasks Flags.DONE, WELL, CLEAN", "Tasks.flags.won (bits)", flags, 32)

	-- The habit: which of its 68 numbers counts what, asked by letting it learn.
	local habit = {}
	local function learnt(mine: number, its: number)
		for body = 0, 3 do
			local row = table.create(68, 0)
			t.Shared("Ring", "Brains").learn(row, mine, its, body)
			habit[table.find(row, 1)] = string.format("%d/%d/%d", mine, its, body)
		end
	end
	learnt(-1, -1)
	for mine = 0, 3 do
		for its = 0, 3 do
			learnt(mine, its)
		end
	end
	list("habit", "Ring Brains.learn (mine/its/body)", "Ring.habit (68 numbers)", habit, 68)

	-- An outfit is kept as a short code: places in the lists of colours, slots and pieces.
	local Colours = t.Shared("HeroStudio", "Colours")
	local CODE = "HeroStudio.looks (the code of an outfit)"
	local skins = {}
	for n, hex in Colours.SKINS do
		skins[n] = string.format("%06x", hex)
	end
	list("skins", "HeroStudio Colours.SKINS", CODE, skins, 32)
	list("box", "HeroStudio Colours.BOX", CODE, ids(Colours.BOX), 64)
	list("clothes", "HeroStudio Colours.CLOTHES", CODE, ids(Colours.CLOTHES), 64)
	for name, parts in { HAIR = { "hair", "tip", "brow" }, EYES = { "eye", "eye2" } } do
		local rows = {}
		for n, row in Colours[name] do
			local places = {}
			for i, part in parts do
				places[i] = row[part]
			end
			rows[n] = table.concat(places, "/")
		end
		list(string.lower(name), "HeroStudio Colours." .. name, CODE, rows, 32)
	end
	list("slots", "HeroStudio Slots.LIST", CODE, ids(t.Shared("HeroStudio", "Slots").LIST), 61)
	for slot, pieces in t.Shared("HeroStudio", "Numbers") do
		list("pieces " .. slot, "HeroStudio Numbers." .. slot, CODE, pieces)
	end

	describe("What a save keeps by its place", function()
		for _, row in LISTS do
			it(row.name .. ": stands where it stood", function()
				if process.env.SAVE_ORDER and not WAS[row.name] then
					return
				end
				if not WAS[row.name] then
					error(row.where .. " is not written down yet: see the head of this spec", 0)
				end
				local wrong = changed(row.where, row.keeps, words(WAS[row.name]), row.now)
				if wrong then
					error(wrong, 0)
				end
			end)

			it(row.name .. ": fits into its number, and names nothing twice", function()
				if row.most and #row.now > row.most then
					error(
						string.format(
							"%s has %d rows, %s can tell %d apart: the next ones need a number of their own",
							row.where,
							#row.now,
							row.keeps,
							row.most
						),
						0
					)
				end
				local seen = {}
				for _, id in row.now do
					if row.keeps ~= CODE or string.find(row.name, "pieces ", 1, true) then
						expect({ id, seen[id] }).toEqual({ id })
					end
					expect(string.find(id, " ", 1, true)).toBeNil()
					seen[id] = true
				end
			end)
		end

		it("nothing that was written down is gone altogether", function()
			local now = {}
			for _, row in LISTS do
				now[row.name] = true
			end
			for name in WAS do
				expect({ name, now[name] }).toEqual({ name, true })
			end
		end)
	end)

	describe("The rule itself", function()
		local was = { "thunder", "frost", "rainbow" }
		it("lets rows come at the end", function()
			expect(changed("L", "S", was, { "thunder", "frost", "rainbow", "neon" })).toBeNil()
		end)
		for name, case in
			{
				["put into the middle"] = {
					{ "thunder", "neon", "frost", "rainbow" },
					"place 2: it was frost, now it is neon",
				},
				["taken out"] = { { "thunder", "rainbow" }, "place 2: it was frost, now it is rainbow" },
				["taken from the end"] = {
					{ "thunder", "frost" },
					"place 3: it was rainbow, now it is nothing",
				},
				["renamed"] = { { "thunder", "ice", "rainbow" }, "place 2: it was frost, now it is ice" },
				["swapped"] = {
					{ "frost", "thunder", "rainbow" },
					"place 1: it was thunder, now it is frost",
				},
			}
		do
			it("says what is wrong and what to do: " .. name, function()
				local said = changed("L", "S", was, case[1]) or ""
				expect(said).toContain(case[2])
				expect(said).toContain("at the END")
				expect(said).toContain("retired")
			end)
		end
		it("a bed may be moved a little, not to another place", function()
			expect(changed("L", "S", { "520:-1640" }, { "530:-1600" })).toBeNil()
			expect(changed("L", "S", { "520:-1640" }, { "-535:-1640" }) ~= nil).toBe(true)
		end)
	end)

	if process.env.SAVE_ORDER then
		local names, all = {}, table.clone(WAS)
		for _, row in LISTS do
			if not changed(row.where, row.keeps, words(WAS[row.name] or ""), row.now) then
				local old = words(WAS[row.name] or "")
				all[row.name] = table.concat(table.move(row.now, #old + 1, #row.now, #old + 1, old), " ")
			end
		end
		for name in all do
			table.insert(names, name)
		end
		table.sort(names)
		local out = {
			"-- Written by core/tests/SaveOrder.spec.luau (SAVE_ORDER=1), which only adds at the ends. Never sort it, never mend it by hand",
			"-- without a Migrate: this is what the saves of today mean.",
			"return {",
		}
		for _, name in names do
			table.insert(out, string.format("\t[%q] = %q,", name, all[name]))
		end
		table.insert(out, "}")
		fs.writeFile(FILE, table.concat(out, "\n") .. "\n")
	end
end
