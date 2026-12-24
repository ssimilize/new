-- content/Wardrobe: every piece has one place in the open world, none is chance, and no evening of the first two weeks is without
-- a new one, whoever one is and whatever one likes to do.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wardrobe, Lands, Hearts = t.Content("Wardrobe"), t.Content("Lands"), t.Content("Hearts")
	local Rows, Rules = t.Shared("HeroStudio", "Rows"), t.Shared("HeroStudio", "Rules")

	-- ─── A player on paper ───────────────────────────────────────────────────────────

	local function player()
		local me =
			{ save = { owned = {}, hands = {}, since = 86400 + 18000 }, stuff = {}, stars = 0, new = 0 }
		local function put(path)
			if path then
				assert(not Rules.owns(me.save, path), "twice " .. path)
				me.save.owned[path] = 1
				me.new += 1
			end
			return path ~= nil
		end
		function me.from(id)
			return put(Rules.from(me.save, id))
		end
		-- Buys what the offer shows until the pocket is empty.
		function me.buy(id, day, purse)
			local again, now = true, day * 86400 + 18000
			while again and Rules.hands(me.save, id, now) > 0 do
				again = false
				for _, path in Rules.offer(me.save, id, day) do
					local cost = Rows.ById[path].way.n
					if purse.n >= cost then
						purse.n -= cost
						again = put(path)
						Rules.sewn(me.save, id, now)
						break
					end
				end
			end
		end
		return me
	end

	-- plan(me, day) for fourteen evenings -> the evenings on which nothing new hung in the wardrobe
	local function empty(plan)
		Rows.use("wild")
		local me, bad = player(), {}
		for day = 1, 14 do
			me.new = 0
			plan(me, day)
			if me.new == 0 then
				table.insert(bad, day)
			end
		end
		return bad
	end

	local places, families = {}, {}
	for _, from in Wardrobe.List do
		if from.kind == "dream" then
			table.insert(places, from.id)
		end
	end
	for _, land in Lands.List do
		for _, line in land.homes do
			table.insert(families, "friend/" .. line)
		end
	end

	-- ─── The table ───────────────────────────────────────────────────────────────────

	describe("The wardrobe of the open world", function()
		it("has exactly one place for every piece, and knows every piece it names", function()
			local wrong, seen = {}, {}
			for _, from in Wardrobe.List do
				for _, path in from.pieces do
					local row = Rows.ById[path]
					if Wardrobe.COMING[path] then
						if row then
							table.insert(wrong, path .. " is there: take it out of COMING")
						end
					elseif not row then
						table.insert(wrong, from.id .. " names what does not exist: " .. path)
					elseif seen[path] then
						table.insert(wrong, path .. " is at " .. seen[path] .. " and at " .. from.id)
					elseif Wardrobe.free(path, row.slot, row.tier, row.set) then
						table.insert(wrong, path .. " is free and at " .. from.id)
					elseif row.set and Wardrobe.Sets[row.set] then
						table.insert(wrong, path .. " is at " .. from.id .. " and comes with its set")
					end
					seen[path] = from.id
				end
				if #Rows.From[from.id] == 0 and not Wardrobe.COMING[from.pieces[1]] then
					table.insert(wrong, from.id .. " has nothing to give")
				end
			end
			for _, row in Rows.List do
				if row.wild.lost then
					table.insert(wrong, row.path .. " has no place")
				end
			end
			expect(wrong).toEqual({})
		end)

		it("leaves nothing to chance: the same deeds give the same pieces, until all are there", function()
			Rows.use("wild")
			local me, left = player(), 0
			for _, from in Wardrobe.List do
				local list = Rows.From[from.id]
				for n = 1, #list do
					expect(Rules.from(me.save, from.id)).toBe(list[n].path)
					me.from(from.id)
				end
				expect(Rules.from(me.save, from.id)).toBeNil()
			end
			for _, row in Rows.List do
				if not Rules.owns(me.save, row.path) and row.way.kind ~= "set" then
					left += 1
				end
			end
			expect(left).toBe(0)
		end)

		it("asks only for what exists: pieces of the patch, lands, families", function()
			local wrong, pieces = {}, {}
			for _, list in { Hearts.List, Hearts.Silver } do
				for _, piece in list do
					pieces[piece.id] = true
				end
			end
			for _, from in Wardrobe.List do
				local nowhere = from.land and not Lands.ById[from.land]
				if nowhere or from.kind == "sewn" and not pieces[from.key] then
					table.insert(wrong, from.id)
				end
			end
			expect(wrong).toEqual({})
			expect(#families).toBe(36)
		end)

		-- ─── Two weeks ───────────────────────────────────────────────────────────────

		-- What one evening holds is from design/wild/NUMBERS.md, the low end of it.
		it("two weeks: somebody who does a bit of everything", function()
			expect(empty(function(me, day)
				me.from(families[day])
				if day % 3 == 0 then
					me.from("sewn/toon/hole" .. day // 3)
				end
				if day % 4 == 0 then
					me.from(places[day // 4])
				end
			end)).toEqual({})
		end)

		it("two weeks: somebody who only dreams, three floors an evening", function()
			expect(empty(function(me, day)
				me.from(places[(day - 1) % #places + 1])
			end)).toEqual({})
			expect(empty(function(me, day) -- and always of the same two places
				me.from(places[day % 2 + 1])
			end)).toEqual({})
		end)

		it("two weeks: somebody who only wakes Hills, or only makes friends", function()
			local hills = {}
			for _, from in Wardrobe.List do
				if from.kind == "hill" then
					table.insert(hills, from.id)
				end
			end
			expect(#hills).toBe(27)
			expect(empty(function(me, day)
				me.from(hills[day])
			end)).toEqual({})
			expect(empty(function(me, day)
				me.from(families[day])
			end)).toEqual({})
		end)

		it("two weeks: somebody who only gathers, and never leaves the first land", function()
			local purse = { n = 0 }
			expect(empty(function(me, day)
				purse.n += 45
				me.buy("tailor/toon", day, purse)
			end)).toEqual({})
		end)

		it(
			"two weeks in the first release: only Toon, Plush and Jelly are there, and their outfits lead",
			function()
				local first = { "toon", "plush", "jelly" }
				for n, set in { "stillwet", "readyornot", "wobble" } do
					expect(Rows.Sets[n].id).toBe(set)
					expect(Rows.From["tailor/" .. first[n]][1].set).toBe(set)
				end
				local friends, hills = {}, {}
				for _, land in first do
					for _, line in Lands.ById[land].homes do
						table.insert(friends, "friend/" .. line)
					end
				end
				for _, from in Wardrobe.List do
					if from.kind == "hill" and table.find(first, from.land) then
						table.insert(hills, from.id)
					end
				end
				expect(#hills).toBe(9)
				expect(empty(function(me, day) -- a friend, or a Hill when all twelve families are there
					me.from(friends[day] or hills[day - 12])
				end)).toEqual({})
				local purses = { { n = 0 }, { n = 0 }, { n = 0 } }
				expect(empty(function(me, day) -- gathers in a land after the other
					local n = (day - 1) % 3 + 1
					purses[n].n += 45
					me.buy("tailor/" .. first[n], day, purses[n])
				end)).toEqual({})
			end
		)

		-- NUMBERS.md 19: stars are for the home first, so the shop alone is no evening's work.
		it(
			"somebody who only collects stars gets one a week, and never waits longer than seven days",
			function()
				local purse, got = { n = 0 }, {}
				empty(function(me, day)
					purse.n += 5000
					me.buy("shop", day, purse)
					if me.new > 0 then
						table.insert(got, day)
						expect(day == 1 or me.new == 1).toBe(true)
					end
				end)
				expect(#got >= 2).toBe(true)
				for i, day in got do
					expect(day - (got[i - 1] or 1) <= 7).toBe(true)
				end
				expect(14 - got[#got] <= 7).toBe(true)
			end
		)

		it("the tailors sew one a day, all together, and what one did not take waits, up to three", function()
			local save = { owned = {}, hands = {}, since = 100 * 86400 }
			local function hands(day)
				return Rules.hands(save, "tailor/toon", (100 + day) * 86400)
			end
			expect(hands(0)).toBe(1)
			expect(hands(1)).toBe(2)
			expect(hands(30)).toBe(3)
			Rules.sewn(save, "tailor/toon", 130 * 86400)
			expect(hands(30)).toBe(2)
			expect(hands(31)).toBe(3)
			for _ = 1, 3 do
				Rules.sewn(save, "tailor/toon", 131 * 86400)
			end
			expect(hands(31)).toBe(0)
			expect(hands(32)).toBe(1)
			expect(Rules.hands(save, "tailor/jelly", 131 * 86400)).toBe(0) -- another one is no way around it
			expect(Rules.hands(save, "shop", 131 * 86400)).toBe(3)
		end)
		Rows.use(t.Content("Release").Set)
	end)
end
