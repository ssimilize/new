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
			"sends all eighteen to the open lands, out of the folded ones, each family within 28 days",
			function()
				each(3, function(open)
					for from = 20790, 20790 + 30 do
						local came, count, lands = {}, 0, {}
						for day = from, from + 27 do
							local seen = {}
							for _, land in Lands.List do
								local here = Calendar.guests(day, land.id)
								expect(#here).toBe(if table.find(open, land.id) then 6 else 0)
								for _, line in here do
									expect(seen[line]).toBe(nil)
									expect(Lands.open(Lines.ById[line].world)).toBe(false)
									expect(Lines.ById[line].rarity < 4).toBe(true) -- a legend stays a secret
									lands[line .. land.id] = true
									seen[line] = true
									count += if came[line] then 0 else 1
									came[line] = true
								end
							end
						end
						expect(count).toBe(18) -- three of each folded land
						local places = 0
						for _ in lands do
							places += 1
						end
						expect(places >= 36).toBe(true) -- none comes back to one land for ever
					end
				end)
			end
		)

		it("keeps eighteen, seven days each, two or three a morning, however many are open", function()
			for number = 3, 8 do
				each(number, function()
					for day = 20790, 20790 + 40 do
						local new, seen, count = Calendar.came(day), {}, 0
						expect(#new == 2 or #new == 3).toBe(true)
						for _, one in new do
							expect({ Calendar.visits(day + 6, one.line) }).toEqual({ one.land, day })
							expect(select(2, Calendar.visits(day + 7, one.line)) ~= day).toBe(true)
						end
						for _, land in Lands.List do
							for _, line in Calendar.guests(day, land.id) do
								expect(Lands.open(land.id)).toBe(true)
								expect(seen[line]).toBe(nil)
								expect(table.find(land.homes, line)).toBe(nil)
								seen[line] = true
								count += 1
							end
						end
						expect(count).toBe(18)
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

		it("brings two or three new ones every morning, and each stays seven days", function()
			for day = 20790, 20790 + 60 do
				local new = Calendar.came(day)
				expect(#new == 2 or #new == 3).toBe(true)
				for _, one in new do
					expect(table.find(Calendar.guests(day - 1, one.land), one.line)).toBe(nil)
					for later = 0, 6 do
						expect(table.find(Calendar.guests(day + later, one.land), one.line) ~= nil).toBe(true)
						expect({ Calendar.visits(day + later, one.line) }).toEqual({ one.land, day })
					end
					expect(table.find(Calendar.guests(day + 7, one.land), one.line)).toBe(nil)
				end
			end
		end)

		it("brings every family to every other land within sixteen weeks", function()
			local pages, count = {}, 0
			for day = 20790, 20790 + 17 * 7 do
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
	end)
end
