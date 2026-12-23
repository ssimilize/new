-- Eggs, the rules: sizes, odds, nests, the book and the weather of the whole day.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Eggs", "Rules")
	local Weather = t.Shared("Eggs", "Weather")
	local Config = t.Shared("Eggs", "Config")
	local Lines = t.Content("Lines")
	local Coats = t.Content("Coats")
	local Worlds = t.Content("Worlds")

	local DAY = 86400 * 20000 -- a midnight

	describe("Eggs rules", function()
		it("the size grows every second place", function()
			local sizes = {}
			for place = 1, 10 do
				table.insert(sizes, Rules.size(place))
			end
			expect(sizes).toEqual({ 1, 1, 2, 2, 3, 3, 4, 4, 4, 4 })
			expect(Rules.size(120)).toBe(4)
		end)

		it("odds always add up to a hundred, and glow rings are paid by the common ones", function()
			for size = 1, 4 do
				local last = nil
				for glow = 0, 8 do
					local odds = Rules.odds(size, glow)
					expect(odds[1] + odds[2] + odds[3] + odds[4]).toBeCloseTo(100, 9)
					if last then
						expect(odds[1] < last[1] and odds[3] > last[3] and odds[4] > last[4]).toBe(true)
						expect(odds[2]).toBe(last[2])
					end
					last = odds
				end
			end
			local giant = Rules.odds(4, 8)
			expect(giant[4]).toBeCloseTo(1.8, 9)
			expect(giant[3]).toBeCloseTo(27, 9)
			expect(Rules.odds(4, 99)).toEqual(giant)
			-- However wild an event: no odds below zero.
			local wild = Rules.odds(4, 8, 50)
			expect(wild[1]).toBeCloseTo(0, 9)
			expect(wild[1] + wild[2] + wild[3] + wild[4]).toBeCloseTo(100, 9)
		end)

		it("a lower roll is never worse, and both ends are right", function()
			local odds = Rules.odds(1, 0)
			expect(Rules.rarity(odds, 0)).toBe(4)
			expect(Rules.rarity(odds, 0.000999)).toBe(4)
			expect(Rules.rarity(odds, 0.0011)).toBe(3)
			expect(Rules.rarity(odds, 0.0399)).toBe(3)
			expect(Rules.rarity(odds, 0.041)).toBe(2)
			expect(Rules.rarity(odds, 0.281)).toBe(1)
			expect(Rules.rarity(odds, 0.9999999)).toBe(1)
		end)

		it(
			"one single pet: her nest has no twin of her, everybody else keeps the odds to the last roll",
			function()
				expect(Rules.twin(1, {})).toBe(nil)
				expect(Rules.twin(1, { staticat = {} })).toBe(1)
				expect(Rules.twin(2, { staticat = {} })).toBe(nil)
				expect(Rules.twin(1, { staticat = {}, bubblin = {} })).toBe(nil)
				for size = 1, 4 do
					for twin = 1, 4 do
						local plain, odds = Rules.odds(size, 3), Rules.odds(size, 3, nil, twin)
						local other = if twin == 2 then 1 else 2
						expect(Rules.instead(twin)).toBe(other)
						expect(odds[1] + odds[2] + odds[3] + odds[4]).toBeCloseTo(100, 9)
						for rarity = 1, 4 do
							expect(odds[rarity]).toBe(
								if rarity == twin
									then 0
									elseif rarity == other then plain[other] + plain[twin]
									else plain[rarity]
							)
						end
					end
					local plain, odds = Rules.odds(size, 3), Rules.odds(size, 3, nil, 1)
					for step = 0, 5000 do
						local roll = math.min(step / 5000, 1 - 2 ^ -53)
						expect(Rules.rarity(odds, roll)).toBe(math.max(2, Rules.rarity(plain, roll)))
					end
				end
			end
		)

		it("every nest has a line of every rarity", function()
			local seen = {}
			for nest = 1, 9 do
				for rarity = 1, 4 do
					local line = Rules.line(nest, rarity)
					expect(Lines.ById[line].world).toBe(Worlds.List[nest].id)
					expect(seen[line]).toBe(nil)
					seen[line] = true
				end
			end
		end)

		it(
			"without a tap the highest nest is meant where twins can bring somebody, then a missing legendary",
			function()
				local here = {}
				expect(Rules.defaultNest(1, here)).toBe(1)
				expect(Rules.defaultNest(5, here)).toBe(5)
				expect(Rules.defaultNest(14, here)).toBe(9)
				for rarity = 1, 3 do
					here[Rules.line(5, rarity)] = true
				end
				expect(Rules.defaultNest(5, here)).toBe(4) -- up there only the legendary is missing
				for nest = 1, 4 do
					for rarity = 1, 3 do
						here[Rules.line(nest, rarity)] = true
					end
				end
				expect(Rules.defaultNest(5, here)).toBe(5)
				here[Rules.line(5, 4)] = true
				expect(Rules.defaultNest(5, here)).toBe(4)
				for _, row in Lines.List do
					here[row.id] = true
				end
				expect(Rules.defaultNest(5, here)).toBe(5)
			end
		)

		it("eight paw prints bring the lowest one who is missing, and never the legendary", function()
			for nest = 1, 9 do
				local id = Worlds.List[nest].id
				for mask = 0, 15 do
					local here, lowest = {}, nil
					for rarity = 4, 1, -1 do
						if bit32.btest(mask, 2 ^ (rarity - 1)) then
							here[Rules.line(nest, rarity)] = true
						elseif rarity < 4 then
							lowest = rarity
						end
					end
					expect(Rules.lacks(nest, here)).toBe(lowest)
					for count = 0, 8 do
						local prints = { [id] = count }
						expect(Rules.goal(nest, here)).toBe(if lowest then "friend" else "coat")
						expect(Rules.prints(nest, here, prints)).toBe(count)
						expect(Rules.dressed(nest, here, prints)).toBe(count == 8 and lowest == nil)
						local due = if count == 8 then lowest else nil
						expect(Rules.due(nest, here, prints)).toBe(due)
						local odds = Rules.chances(nest, 2, 3, here, prints)
						expect(odds[1] + odds[2] + odds[3] + odds[4]).toBeCloseTo(100, 9)
						if due then
							expect(odds[due]).toBe(100)
							expect(due < 4).toBe(true)
							for step = 0, 20 do
								expect(Rules.rarity(odds, math.min(step / 20, 1 - 2 ^ -53))).toBe(due)
							end
						else
							expect(odds).toEqual(Rules.odds(2, 3, nil, Rules.twin(nest, here)))
						end
					end
				end
			end
			-- A save from before, and one that somebody broke.
			expect(Rules.prints(1, {}, nil)).toBe(0)
			expect(Rules.prints(1, {}, { toon = "many" } :: any)).toBe(0)
			expect(Rules.prints(1, {}, { toon = 900 })).toBe(8)
			expect(Rules.nest("staticat")).toBe(1)
			expect(Rules.nest(Rules.line(9, 2))).toBe(9)
		end)

		it(
			"a nest that calls nobody brings coats, until there is none left, and leaves the legendary alone",
			function()
				local all = {}
				for index, coat in Coats.List do
					all[index] = coat.id
				end
				local prism = all[#all]
				for nest = 1, 9 do
					local full = { [Worlds.List[nest].id] = 8 }
					for mask = 0, 15 do -- who has every coat
						for _, legend in { false, true } do
							local here = {}
							for rarity = 1, if legend then 4 else 3 do
								here[Rules.line(nest, rarity)] = {
									coats = if bit32.btest(mask, 2 ^ (rarity - 1))
										then table.clone(all)
										else { "frost" },
								}
							end
							local plain, odds = Rules.odds(3, 2), Rules.chances(nest, 3, 2, here, full)
							expect(odds[4]).toBe(plain[4])
							expect(odds[1] + odds[2] + odds[3] + odds[4]).toBeCloseTo(100, 9)
							local rest = mask % 8 == 7
							expect(Rules.goal(nest, here)).toBe(if rest then nil else "coat")
							expect(Rules.prints(nest, here, full)).toBe(if rest then nil else 8)
							for rarity = 1, 3 do
								if rest then
									expect(odds[rarity]).toBe(plain[rarity])
								elseif bit32.btest(mask, 2 ^ (rarity - 1)) then
									expect(odds[rarity]).toBe(0)
								else
									expect(odds[rarity] >= plain[rarity]).toBe(true)
								end
							end
							for step = 0, 40 do
								expect(odds[Rules.rarity(odds, math.min(step / 40, 1 - 2 ^ -53))] > 0).toBe(
									true
								)
							end
						end
					end
				end
				-- First what nobody of the nest has, then what she lacks, the prism last.
				local pets = { staticat = { coats = { "frost" } }, budling = { coats = { "thunder" } } }
				local first = Rules.wardrobe("staticat", pets)
				expect(table.find(first, "frost") or table.find(first, "thunder") or table.find(first, prism)).toBe(
					nil
				)
				expect(#first).toBe(7)
				pets.budling.coats = table.clone(all)
				expect(#Rules.wardrobe("staticat", pets)).toBe(8)
				pets.staticat.coats = table.move(all, 1, 9, 1, {})
				expect(Rules.wardrobe("staticat", pets)).toEqual({ prism })
				expect(Rules.wardrobe("budling", pets)).toEqual({})
				expect(#Rules.wardrobe("inklet", pets)).toBe(9) -- the nest has seen them all, she has none
			end
		)

		it("the book reads its pages off the pets", function()
			local empty = Rules.book({})
			expect(#empty.pages).toBe(9)
			expect(empty.found).toBe(0)
			local pets = {}
			for _, row in Lines.List do
				pets[row.id] = { coats = { "frost" } }
			end
			pets.staticat.coats = { "frost", "prism" }
			local full = Rules.book(pets)
			expect(full.found).toBe(36)
			expect(full.coats).toBe(37)
			expect(full.pages[1].lines).toEqual({ "staticat", "budling", "inklet", "cometkit" })
			expect(full.pages[1].coats).toBe(5)
		end)
	end)

	describe("Weather", function()
		it("three worlds at a time, and all nine once within fifteen minutes", function()
			for round = 0, 200 do
				local start = DAY + round * 900
				local seen, count = {}, 0
				for slot = 0, 2 do
					local now = start + slot * 300 + 17
					local storms = 0
					for place, coat in Weather.sky(now) do
						expect(seen[place]).toBe(nil)
						expect(Coats.ById[coat] ~= nil).toBe(true)
						seen[place] = true
						storms += 1
						count += 1
					end
					expect(storms).toBe(3)
				end
				expect(count).toBe(9)
			end
		end)

		it("is the same for the same second and changes on the five minutes", function()
			for index = 0, 40 do
				local now = DAY + 1234 + index * 311
				local place = index % 9 + 1
				expect(Weather.at(place, now)).toBe(Weather.at(place, now))
				local to = Weather.changesAt(now)
				expect(to > now and to - now <= 300 and to % 300 == 0).toBe(true)
				expect(Weather.at(place, to - 0.01)).toBe(Weather.at(place, now))
			end
		end)

		it(
			"prism in the last ten minutes of the day and only then, and every other coat has its turn",
			function()
				local seen = {}
				for minute = 0, 24 * 60 * 6 - 1 do
					local now = DAY + minute * 60 + 30
					local late = minute % 1440 >= 1430
					for _, coat in Weather.sky(now) do
						expect(coat == "prism").toBe(late)
						seen[coat] = true
					end
				end
				expect(t.Package("TableUtil").count(seen)).toBe(#Coats.List)
			end
		)

		it("the forecast is what will be", function()
			local now = DAY + 777
			local slots = Weather.forecast(now, 3)
			expect(#slots).toBe(4)
			expect(slots[1].from <= now and slots[1].to > now).toBe(true)
			for _, slot in slots do
				for place = 1, 9 do
					expect(slot.sky[place]).toBe(Weather.at(place, slot.from + 1))
				end
			end
		end)

		it("closed worlds have none, the first storm waits, and Storm Season always has one", function()
			local now, calm, stormy = DAY + 100, nil, nil
			for place = 1, 9 do
				if Weather.at(place, now) then
					stormy = place
				else
					calm = place
				end
			end
			local new = { open = 2, hatched = 60, coats = 0 }
			expect(Weather.over(stormy, now, new)).toBe(nil)
			local young = { open = 3, hatched = 38, coats = 0 }
			expect(Weather.over(stormy, now, young)).toBe(Weather.at(stormy, now))
			expect(Weather.over(calm, now, young)).toBe(nil)
			local ready = { open = 3, hatched = Config.FIRST_COAT_EGG - 1, coats = 0 }
			expect(Weather.over(calm, now, ready)).toBe("thunder")
			expect(Weather.over(stormy, now, ready)).toBe(Weather.at(stormy, now))
			expect(Weather.over(calm, now, { open = 9, hatched = 90, coats = 1 })).toBe(nil)
			expect(Weather.over(calm, now, { open = 13, hatched = 90, coats = 1, storm = true })).toBe(
				"thunder"
			)
		end)
	end)
end
