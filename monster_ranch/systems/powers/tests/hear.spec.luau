-- Each of the twelve wonders is heard, by sounds the Stage really has, each differently.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Hear, Meetings = t.Shared("Powers", "Hear"), t.Shared("Powers", "Meetings")
	local source = require("@lune/fs").readFile("core/client/Stage/Sounds.luau")

	describe("What a wonder says", function()
		it("all twelve have a sentence of their own, and every word of it is a sound of the Stage", function()
			local seen = {}
			for _, row in Meetings.List do
				local words = Hear.of(row.id, 1)
				expect(words ~= nil and #words >= 2).toBe(true)
				local whole = {}
				for _, word in words do
					expect(string.find(source, "\n\t" .. word.name .. " = ") ~= nil).toBe(true)
					expect(word.delay < 1.5).toBe(true)
					table.insert(whole, word.name)
				end
				local key = table.concat(whole, " ")
				expect(seen[key]).toBe(nil)
				seen[key] = true
			end
			expect(Hear.of("heart", 1)).toBe(nil)
		end)
		it("a hill says it lower and slower than a kitten", function()
			local small, large = Hear.of("strike", 0), Hear.of("strike", 3)
			for n = 2, #small do
				expect(large[n].pitch < small[n].pitch and large[n].delay > small[n].delay).toBe(true)
			end
		end)
	end)
end
