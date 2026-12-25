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

		-- The own days of somebody who starts on `start`, goes to everything that calls her and is ready for it as `grows` says: { [id] = own day }.
		local function play(start: number, days: number, grows: (number) -> any, joins: any?): any
			local own: any = { began = {} }
			for day = 0, days do
				for name, value in grows(day) do
					own[name] = value
				end
				own.day = day
				Opening.pretend(start + day)
				for id, on in joins or {} do
					if on == day and not own.began[id] then
						own.began[id] = day
					end
				end
				local id = Opening.invite(0, own)
				if id then
					expect(Opening.open(id, 0, own)).toBe(true)
					own.began[id] = day
				end
			end
			return own.began
		end
		local function regular(day: number): any
			return {
				step = math.min(10, 1 + day // 2),
				winners = math.min(9, day // 3),
				small_cups = day // 14,
			}
		end
		local MORE = { "care", "raft", "train", "warm", "kites" }
		local function without(fn: () -> ())
			for _, id in MORE do
				Opening.ById[id].built = false
			end
			fn()
		end

		it("knows for every row when it calls", function()
			local calls = {}
			for _, id in Opening.Calls do
				expect(calls[id]).toBe(nil)
				calls[id] = true
				expect(Opening.ById[id] ~= nil).toBe(true)
			end
			for _, row in Opening.List do
				expect(calls[row.id]).toBe(true)
			end
		end)

		it("calls whoever is there from the first day to each thing on its day", function()
			all(function()
				local began = play(0, 130, regular)
				for _, row in Opening.List do
					expect(row.id .. " " .. began[row.id]).toBe(row.id .. " " .. row.day)
				end
			end)
		end)

		it("calls whoever starts on day 75 as the page says (NUMBERS.md 22.25)", function()
			all(function()
				without(function()
					local began = play(75, 40, regular)
					local list = {}
					for _, id in
						{
							"dusk",
							"night",
							"small_cup",
							"painted",
							"dreams",
							"shops",
							"fluff",
							"plans",
							"clay",
						}
					do
						table.insert(list, began[id])
					end
					expect(list).toEqual({ 5, 8, 11, 14, 17, 20, 23, 26, 30 })
				end)
			end)
		end)

		it("never two within three own days, never two lands within seven, whenever she starts", function()
			all(function()
				for _, start in { 20, 60, 90, 150, 400 } do
					for _, slow in { 1, 3 } do -- somebody who has a quarter of an hour a day needs three times as long
						local began = play(start, 220, function(day)
							return regular(day // slow)
						end)
						local list = {}
						for _, row in Opening.List do
							expect(began[row.id] ~= nil).toBe(true)
							expect(start + began[row.id] >= row.day).toBe(true)
							table.insert(list, { day = began[row.id], land = row.land })
						end
						table.sort(list, function(a, b)
							return a.day < b.day
						end)
						local land = -7
						for i, one in list do
							expect(i == 1 or one.day >= list[i - 1].day + Opening.CALM).toBe(true)
							if one.land then
								expect(one.day >= land + Opening.APART).toBe(true)
								land = one.day
							end
						end
					end
				end
			end)
		end)

		it("passes over what she is not ready for, and ticks off what she has joined by herself", function()
			all(function()
				without(function()
					local none = play(75, 30, function()
						return { step = 1, winners = 0 }
					end)
					expect(none.night).toBe(nil)
					expect(none.small_cup).toBe(nil)
					expect(none.dusk).toBe(5)
					expect(none.painted).toBe(8)
					local joined = play(75, 30, regular, { night = 1 })
					expect(joined.night).toBe(1)
					expect(joined.dusk).toBe(5)
					expect(joined.painted).toBe(8) -- not three winners yet: passed over, and next
					expect(joined.small_cup).toBe(11)
				end)
			end)
		end)

		it("calls nobody to where this server cannot take her", function()
			all(function()
				Opening.pretend(400)
				local own = {
					day = 9,
					began = { dusk = 5 },
					there = function(id)
						return id == "raft"
					end,
				}
				expect(Opening.invite(0, own)).toBe("raft")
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
