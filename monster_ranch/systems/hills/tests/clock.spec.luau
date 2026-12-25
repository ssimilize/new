-- One clock for everything great: nothing overlaps, nothing is lost, everybody gets the same answer.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Clock, Config = t.Shared("Hills", "Clock"), t.Shared("Hills", "Config")

	-- What design/wild/CALENDAR.md wants one day.
	local Wonders = t.Content("Wonders")
	local rows = {
		{ id = "gong", every = Config.EVERY, first = 0, long = 420, rank = 1 },
		{ id = "dusk", every = 4320, first = 900, long = 480, rank = 2 },
		{ id = "wonder", every = Wonders.HOUR, first = Wonders.FIRST, long = 720, rank = 3 },
	}
	local FROM = 1797000000

	describe("The clock of the great things", function()
		it("keeps the gong every twenty minutes as long as it is alone", function()
			local turn = Clock.next("gong", FROM)
			expect(turn.at % Config.EVERY).toBe(0)
			expect(turn.at - FROM <= Config.EVERY).toBe(true)
			expect(Clock.next("gong", turn.at).at).toBe(turn.at + Config.EVERY)
		end)

		it("lets every sleeper hear the gong a minute early, the one it wakes first", function()
			local one = Config.Rows[1]
			for _, row in Config.Rows do
				expect(Clock.pricks(one, row, Config.WARN + 1)).toBe(false)
				expect(Clock.pricks(one, row, 40)).toBe(true)
				expect(Clock.pricks(one, row, 0)).toBe(false)
				expect(Clock.pricks(one, row, Config.WARN - 0.1)).toBe(row == one)
			end
			expect(Clock.pricks(nil, one, 40)).toBe(false)
		end)

		it(
			"never wakes one land twice in a row, and shows all of them within a week to who plays an hour at the same time every day",
			function()
				local Event = t.Shared("Hills", "Event")
				local start = FROM // Config.EVERY
				local last
				for n = start, start + 1000 do
					local land = Event.pick(Config.Rows, n).land
					expect(land ~= last).toBe(true)
					last = land
				end
				for slot = 0, 86400, 7000 do
					local seen, count = {}, 0
					for d = 0, 6 do
						local first = math.ceil((FROM + slot + d * 86400) / Config.EVERY)
						for n = first, first + 2 do
							local key = Event.pick(Config.Rows, n).key
							if not seen[key] then
								seen[key], count = true, count + 1
							end
						end
					end
					expect(count).toBe(#Config.Rows)
				end
			end
		)

		it("never lets two of them meet in a week, and the greatest keeps its hour", function()
			local last, count = nil, {}
			for _, turn in Clock.plan(rows, FROM, FROM + 7 * 86400) do
				if last and turn.at < last.till + Clock.QUIET then
					error(turn.id .. " comes too soon after " .. last.id)
				end
				last = turn
				count[turn.id] = (count[turn.id] or 0) + 1
				if turn.id == "wonder" then
					expect(turn.at % Wonders.HOUR).toBe(Wonders.FIRST)
				end
			end
			expect(math.abs(count.wonder - 7 * 86400 / Wonders.HOUR) < 1).toBe(true)
			expect(count.gong > 250).toBe(true) -- of 504, beside all the others
			expect(count.dusk > 100).toBe(true) -- of 140
		end)

		it("says the same whenever one asks", function()
			for i = 0, 60 do
				local now = FROM + i * 977
				local one = Clock.next("gong", now, rows)
				local again = Clock.next("gong", one.at - 1, rows)
				expect(again).toEqual(one)
			end
		end)
	end)
end
