-- Flight, the phone: the trick shows of three worlds at all four strengths, measured frame by frame (see Shows.luau).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local shows = require("./Shows")(t)

	describe("Flight shows 2", function()
		it("every show is short, in the picture, and never hides the way for long", function()
			local rows, c = shows.watch({ "plush", "foil", "painted" }, { 1, 2, 3, 4 })
			expect(#rows).toBe(48)
			local wrong = {}
			for _, row in rows do
				if
					row.seconds > 2.5
					or row.hidden > 0.4
					or row.seen < row.frames * 0.9
					or row.frames < 25
				then
					local said = "%s: %.2f s, hides the way %.2f s, seen %d of %d"
					table.insert(
						wrong,
						string.format(said, row.name, row.seconds, row.hidden, row.seen, row.frames)
					)
				end
			end
			expect(wrong).toEqual({})
			expect(c:Problems()).toEqual({})
		end)
	end)
end
