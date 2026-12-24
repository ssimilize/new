-- Two powers in one place (README, Meetings A): each happens here once, through the player's own door.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")
	local Lines, Meetings = t.Content("Lines"), t.Shared("Powers", "Meetings")

	local lineOf = {}
	for _, line in Lines.List do
		lineOf[line.trick] = lineOf[line.trick] or line.id
	end

	describe("Meetings", function()
		it("1 to 12: two powers in one place are a wonder, one body larger", function()
			expect(#Meetings.List).toBe(12)
			for _, row in Meetings.List do
				local w = World.new(t, {})
				local a = w:Join({ line = lineOf[row.pair[1]], size = 1, x = 0, z = 0 })
				local b = w:Join({ line = lineOf[row.pair[2]], size = 0, x = 5, z = 0 })
				w:Cast(a, 0, -30)
				w.h:Advance(1)
				w:Cast(b, 5, -15)
				expect(#w.met).toBe(1)
				expect(w.met[1].meet).toBe(row.id)
				expect(w.met[1].users).toEqual({ a.UserId, b.UserId })
				local last = w.casts[#w.casts]
				expect(last.power).toBe(row.gives)
				expect(last.size).toBe(2)
				expect(last.meet).toBe(row.id)
				-- Once, and not again and again by a third.
				w.h:Advance(9)
				w:Cast(b, 5, -15)
				expect(#w.met).toBe(1)
			end
		end)

		it("a pair without a wonder is a heart: both hang longer", function()
			local w = World.new(t, {})
			local a = w:Join({ line = lineOf.slam, size = 2, x = 0, z = 0 })
			local b = w:Join({ line = lineOf.copy, size = 2, x = 5, z = 0 })
			w:Cast(a, 0, -30)
			w:Cast(b, 0, -30)
			expect(#w.met).toBe(0)
			w.h:Advance(25)
			expect(#w.h:System("Powers"):Airs(0, 0, 10)).toBe(2)
			w.h:Advance(6)
			expect(#w.h:System("Powers"):Airs(0, 0, 10)).toBe(0)
		end)
	end)
end
