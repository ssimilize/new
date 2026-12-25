--!nolint LocalUnused
-- scripts/lib/strip: what only people read goes, and the compiler sees no difference.

return function(t)
	local strip = require("../../scripts/lib/strip")
	local describe, it, expect = t.describe, t.it, t.expect

	-- the texts are put together here, so that this file itself has no odd strings
	local LINES = {
		"--!strict",
		"--[[ a head",
		"\t\tover two lines ]]",
		'local a = "no -- comment" -- a comment',
		"local b = 'it\\'s [[ not ]] long' --[[ in between ]] .. a",
		"local c = [==[",
		"\t\tkeeps its -- blanks   ",
		"]==]",
		'local d = `x {a .. `y {b}` .. "}"} -- {#c}`',
		"\tlocal e = - -1 --[=[ ]] ]=] + 2",
		"\t\treturn a, b, c, d, e   ",
	}

	describe("Strip", function()
		it("keeps strings, lines and the word to the compiler", function()
			local source = table.concat(LINES, "\n") .. "\n"
			local short = strip.text(source)
			expect(strip.same(source, short)).toBe(true)
			expect(#string.split(short, "\n")).toBe(#string.split(source, "\n"))
			expect(string.sub(short, 1, 9)).toBe("--!strict")
			expect(string.find(short, "\t\tkeeps its -- blanks   ", 1, true) ~= nil).toBe(true)
			expect(string.find(short, "a comment", 1, true) == nil).toBe(true)
			expect(string.find(short, "in between", 1, true) == nil).toBe(true)
			expect(string.find(short, "\n\t+return") == nil).toBe(true)
		end)
		it("says so when something else is gone", function()
			expect(strip.same("return 1", "return 2")).toBe(false)
			expect(strip.same("local a = 1\nreturn a", "local a = 1 return a")).toBe(false)
			expect(strip.same("return (", "return (")).toBe(false)
		end)
	end)
end
