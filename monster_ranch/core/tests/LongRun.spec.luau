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

		it("cannot be filled without the ring", function()
			local bits = 0
			for _, row in Hearts.List do
				if row.by ~= "folk" then
					bits = Hearts.sew(bits, row.id)
				end
			end
			expect(Hearts.count(bits)).toBe(8)
		end)

		it("has ten silver goals", function()
			expect(#Hearts.Silver).toBe(10)
		end)
	end)

	describe("Calendar", function()
		it("begins a day at five and a week on Saturday", function()
			local saturday = 1798261200 -- Sat 26 Dec 2026, 05:00 UTC
			expect(Calendar.week(saturday) - Calendar.week(saturday - 1)).toBe(1)
			expect(Calendar.week(saturday + 7 * 86400 - 1)).toBe(Calendar.week(saturday))
			expect(Calendar.day(saturday) - Calendar.day(saturday - 1)).toBe(1)
			expect(Calendar.day(saturday + 86399)).toBe(Calendar.day(saturday))
		end)

		it("sends 18 families visiting each week, none to two places, none to its own land", function()
			for week = 2970, 2990 do
				local seen, count = {}, 0
				for _, land in Lands.List do
					for _, line in Calendar.guests(week, land.id) do
						expect(Lines.ById[line] ~= nil).toBe(true)
						expect(seen[line]).toBe(nil)
						expect(table.find(land.homes, line)).toBe(nil)
						expect(Calendar.visits(week, line)).toBe(land.id)
						seen[line] = true
						count += 1
					end
				end
				expect(count).toBe(18)
			end
		end)

		it("brings every family to every other land within sixteen weeks", function()
			local pages, count = {}, 0
			for week = 2970, 2985 do
				for _, land in Lands.List do
					for _, line in Calendar.guests(week, land.id) do
						local page = line .. " " .. land.id
						expect(pages[page]).toBe(nil)
						pages[page] = true
						count += 1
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
