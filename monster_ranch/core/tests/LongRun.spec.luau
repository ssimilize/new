-- What carries the hundred hours after the first ten: the patch of a land, the guests of the week.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Calendar, Hearts, Lands, Lines =
		t.Content("Calendar"), t.Content("Hearts"), t.Content("Lands"), t.Content("Lines")

	describe("Hearts", function()
		it("is full with all but one of the big pieces, and a piece counts once", function()
			local all = 0
			for _, row in Hearts.List do
				all = Hearts.sew(all, row.id)
			end
			expect(Hearts.count(all)).toBe(10)
			for _, row in Hearts.List do
				if row.twelfths <= 12 then
					expect(Hearts.count(all - (Hearts.sew(0, row.id)))).toBe(10)
				end
			end
			local once, new = Hearts.sew(0, "hill")
			local twice, again = Hearts.sew(once, "hill")
			expect(new).toBe(true)
			expect(again).toBe(false)
			expect(twice).toBe(once)
			expect(Hearts.count(once)).toBe(1)
		end)

		it("can be filled without the ring since there are more pieces than a patch needs", function()
			local bits = 0
			for _, row in Hearts.List do
				if row.by ~= "folk" then
					bits = Hearts.sew(bits, row.id)
				end
			end
			expect(Hearts.count(bits)).toBe(10)
		end)

		it("has ten silver goals", function()
			expect(#Hearts.Silver).toBe(10)
		end)
	end)

	describe("Calendar with folded lands", function()
		local function each(number, fn)
			local order = table.clone(Lands.FIRST)
			for _, id in Lands.NEXT do
				table.insert(order, id)
			end
			local open = {}
			for i = 1, number do
				open[i] = order[i]
			end
			Lands.choose(open)
			fn(open)
			Lands.choose(Lands.FIRST)
		end

		it(
			"sends all eighteen to the open lands: the nine that creep out early, the rest visit each other",
			function()
				each(3, function(open)
					local early = 0
					for _, land in { "foil", "film", "moon" } do
						early += if table.find(open, land) then 0 else 3
					end
					for from = 20790, 20790 + 30 do
						local came, count, crept, lands = {}, 0, 0, {}
						for day = from, from + 27 do
							local seen = {}
							for _, land in Lands.List do
								local here = Calendar.guests(day, land.id)
								expect(#here > 0).toBe(table.find(open, land.id) ~= nil)
								for _, line in here do
									expect(seen[line]).toBe(nil)
									expect(table.find(land.homes, line)).toBe(nil)
									expect(Lines.ById[line].rarity < 4).toBe(true) -- a legend stays a secret
									lands[line .. land.id] = true
									seen[line] = true
									count += if came[line] then 0 else 1
									crept += if not came[line] and not Lands.open(Lines.ById[line].world)
										then 1
										else 0
									came[line] = true
								end
							end
						end
						expect(count >= 18).toBe(true)
						expect(crept >= early).toBe(true)
						local places = 0
						for _ in lands do
							places += 1
						end
						expect(places >= 36).toBe(true) -- none comes back to one land for ever
					end
				end)
			end
		)

		it("lets one of nine out from under its blanket every second day of her own", function()
			Lands.choose(Lands.FIRST)
			for own = 0, 20 do
				local out, days = 0, {}
				for _, row in Lines.List do
					local left = Calendar.due(row.id, own)
					if Calendar.creeps(row.id) then
						expect(row.rarity < 4).toBe(true)
						out += if left then 0 else 1
						table.insert(days, left)
					else
						expect(left).toBe(nil)
					end
				end
				expect(out).toBe(math.min(9, own // 2 + 1))
				table.sort(days)
				expect(days[1] == nil or days[1] <= 2).toBe(true)
			end
			for day = 20790, 20790 + 30 do -- each of the nine is somewhere every day, so her next one always lies beside a road
				for _, row in Lines.List do
					if Calendar.creeps(row.id) then
						expect(Lands.open((Calendar.visits(day, row.id)) :: any)).toBe(true)
					end
				end
			end
		end)

		it("keeps eighteen, three days each, six a morning, however many are open", function()
			for number = 3, 8 do
				each(number, function()
					for day = 20790, 20790 + 40 do
						local new, seen, count, most = Calendar.came(day), {}, 0, 0
						expect(#new).toBe(6)
						for _, one in new do
							expect({ Calendar.visits(day + 2, one.line) }).toEqual({ one.land, day })
							local next, since = Calendar.visits(day + 3, one.line)
							expect(since ~= day).toBe(true)
							if number == 3 then -- with the first three lands every guest goes straight on to another one
								expect(next ~= nil and next ~= one.land).toBe(true)
							end
						end
						for _, land in Lands.List do
							local guests = Calendar.guests(day, land.id)
							most = math.max(most, #guests)
							for _, line in guests do
								expect(Lands.open(land.id)).toBe(true)
								expect(seen[line]).toBe(nil)
								expect(table.find(land.homes, line)).toBe(nil)
								seen[line] = true
								count += 1
							end
						end
						expect(count).toBe(18)
						expect(most <= 8).toBe(true) -- so many open places a land has (wild, GUESTS)
					end
				end)
			end
		end)
	end)

	describe("Calendar", function()
		Lands.choose() -- all nine
		it("begins a day at five and a week on Saturday", function()
			local saturday = 1798261200 -- Sat 26 Dec 2026, 05:00 UTC
			expect(Calendar.week(saturday) - Calendar.week(saturday - 1)).toBe(1)
			expect(Calendar.week(saturday + 7 * 86400 - 1)).toBe(Calendar.week(saturday))
			expect(Calendar.day(saturday) - Calendar.day(saturday - 1)).toBe(1)
			expect(Calendar.day(saturday + 86399)).toBe(Calendar.day(saturday))
		end)

		it("has 18 families visiting every day, none in two places, none in its own land", function()
			for day = 20790, 20790 + 200 do
				local seen, count = {}, 0
				for _, land in Lands.List do
					for _, line in Calendar.guests(day, land.id) do
						expect(Lines.ById[line] ~= nil).toBe(true)
						expect(seen[line]).toBe(nil)
						expect(table.find(land.homes, line)).toBe(nil)
						expect((Calendar.visits(day, line))).toBe(land.id)
						seen[line] = true
						count += 1
					end
				end
				expect(count).toBe(18)
			end
		end)

		it("brings six new ones every morning, and each stays three days", function()
			for day = 20790, 20790 + 60 do
				local new = Calendar.came(day)
				expect(#new).toBe(6)
				for _, one in new do
					expect(table.find(Calendar.guests(day - 1, one.land), one.line)).toBe(nil)
					for later = 0, 2 do
						expect(table.find(Calendar.guests(day + later, one.land), one.line) ~= nil).toBe(true)
						expect({ Calendar.visits(day + later, one.line) }).toEqual({ one.land, day })
					end
					expect(table.find(Calendar.guests(day + 3, one.land), one.line)).toBe(nil)
				end
			end
		end)

		it("brings every family to every other land within 48 days", function()
			local pages, count = {}, 0
			for day = 20790, 20790 + 17 * 3 do
				for _, land in Lands.List do
					for _, line in Calendar.guests(day, land.id) do
						local page = line .. " " .. land.id
						count += if pages[page] then 0 else 1
						pages[page] = true
					end
				end
			end
			expect(count).toBe(288)
		end)

		it("lets all 27 champions walk within nine weeks", function()
			local met, count = {}, 0
			for week = 2970, 2978 do
				for _, who in Calendar.champions(week) do
					local key = who.land .. who.n
					expect(met[key]).toBe(nil)
					met[key] = true
					count += 1
				end
			end
			expect(count).toBe(27)
		end)

		it("lets champions walk only where somebody can go, and all of them soon", function()
			for _, lands in { { "toon", "plush", "jelly" }, { "toon", "plush", "jelly", "painted" } } do
				Lands.choose(lands)
				local met, count = {}, 0
				for week = 2970, 2969 + #lands do
					local here = {}
					for _, who in Calendar.champions(week) do
						expect(table.find(lands, who.land) ~= nil).toBe(true)
						expect(here[who.land]).toBe(nil)
						expect(met[who.land .. who.n]).toBe(nil)
						here[who.land], met[who.land .. who.n] = true, true
						count += 1
					end
				end
				expect(count).toBe(3 * #lands)
			end
			Lands.choose()
		end)
	end)
end
