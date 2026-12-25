-- What of the game comes when (content/Opening): the calendar of the release and who starts later.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Opening, Lands, Calendar = t.Content("Opening"), t.Content("Lands"), t.Content("Calendar")

	-- Every row of this spec is built; the real table says which ones are.
	local function all(fn: () -> ())
		local was = {}
		for _, row in Opening.List do
			was[row.id], row.built = row.built, true
		end
		local ok, why = pcall(fn)
		for _, row in Opening.List do
			row.built = was[row.id]
		end
		Opening.pretend(nil)
		if not ok then
			error(why, 0)
		end
	end

	describe("Opening", function()
		it(
			"keeps the order of the days: the loud things on a Saturday, the small ones on the Tuesday after it",
			function()
				local last = 0
				for _, row in Opening.List do
					expect(row.day >= last).toBe(true)
					expect(row.day % 7 == 0 or (row.day % 7 == 3 and not row.land)).toBe(true)
					last = row.day
				end
				local lands = {}
				for _, row in Opening.List do
					if row.land then
						table.insert(lands, row.id)
					end
				end
				expect(table.concat(lands, " ")).toBe(table.concat(Lands.NEXT, " "))
			end
		)

		it("opens what is built as long as there is no date", function()
			expect(Opening.open("dreams", 0)).toBe(true)
			expect(Opening.open("moon", 0)).toBe(false)
			expect(Opening.open("ring", 0)).toBe(true) -- in no row: there from the start
			expect(#Opening.lands(0)).toBe(3)
			expect(#Opening.next(0, 5)).toBe(0)
		end)

		it("keeps back what comes later, first by the date and then by her own days and deeds", function()
			all(function()
				Opening.pretend(0)
				expect(Opening.lacks("night", 0, { day = 0, step = 5 })).toBe("date")
				Opening.pretend(14)
				expect(Opening.lacks("night", 0, { day = 14, step = 2 })).toBe("step")
				expect(Opening.open("night", 0, { day = 14, step = 3 })).toBe(true)
				expect(Opening.open("night", 0, { day = 0, guest = true })).toBe(true)
				Opening.pretend(200)
				expect(Opening.lacks("dreams", 0, { day = 14 })).toBe("day")
				expect(Opening.open("dreams", 0, { day = 15 })).toBe(true)
				expect(Opening.open("dreams", 0, { day = 0, guest = true })).toBe(true)
				expect(Opening.lacks("small_cup", 0, { day = 9, winners = 2 })).toBe("winners")
				expect(Opening.lacks("great_cup", 0, { day = 99, small_cups = 2 })).toBe("small_cups")
			end)
		end)

		it("says what comes next", function()
			all(function()
				Opening.pretend(20)
				local list = Opening.next(1000, 2)
				expect(list[1].id).toBe("painted")
				expect(list[1].at).toBe(1000 + 86400)
				expect(list[2].id).toBe("warm")
			end)
		end)

		it("has something new on each of the first six Saturdays", function()
			all(function()
				local days = {}
				for _, row in Opening.List do
					days[row.day] = true
				end
				for week = 1, 6 do
					expect(days[week * 7]).toBe(true)
				end
			end)
		end)

		-- Plays the own days of somebody who starts on `began` and gets the light of a new land `takes` days after it opened for her.
		local function play(began: number, takes: number, days: number): { [string]: number }
			local own = { day = 0, opened = {} }
			own.light = function(land)
				return own.day >= (own.opened[land] or 0) + takes
			end
			for day = 0, days do
				own.day = day
				Opening.pretend(began + day)
				local land = Opening.due(0, own)
				if land then
					own.opened[land] = day
				end
			end
			return own.opened
		end

		it("gives whoever is there from the first day each land on its Saturday", function()
			all(function()
				local opened = play(0, 3, 130)
				for _, land in Lands.NEXT do
					expect(opened[land]).toBe(Opening.ById[land].day)
				end
			end)
		end)

		it("gives a later one the lands one by one, never two within a week", function()
			all(function()
				for _, takes in { 0, 2, 9, 999 } do
					for _, began in { 30, 60, 150, 400 } do
						local opened = play(began, takes, 160)
						local last = -7
						for _, land in Lands.NEXT do
							expect(opened[land] ~= nil).toBe(true)
							expect(opened[land] >= last + 7).toBe(true)
							expect(began + opened[land] >= Opening.ById[land].day).toBe(true)
							last = opened[land]
						end
					end
				end
				expect(play(400, 999, 60).painted).toBe(21) -- no light: after three weeks all the same
				expect(play(400, 2, 60).painted).toBe(2)
			end)
		end)

		it("is played by the same clock as the calendar", function()
			-- A Saturday at 15:00 UTC lies inside the calendar's Saturday, so guests and a new land come on the same day.
			local saturday = 1801321200
			expect(Calendar.week(saturday) - Calendar.week(saturday - 11 * 3600)).toBe(1)
			expect(Calendar.week(saturday)).toBe(Calendar.week(saturday + 6 * 86400))
		end)
	end)
end
