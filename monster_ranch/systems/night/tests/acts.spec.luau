-- One table: the first verb a thing has by day says what it does at night.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Acts = t.Shared("Night", "Acts")
	-- The 22 verbs of home/BUILDING.md 4. Lane tools writes them for `chain`; when its table is there, read them from it.
	local VERBS =
		"bounce slide spin ride throw water pour wind roll ring light rest room tunnel bridge hide feed paint wear show call fall"

	describe("Acts", function()
		it("gives each of the 22 verbs a family, and no other word", function()
			local count, seen = 0, {}
			for verb in string.gmatch(VERBS, "%a+") do
				expect(Acts.ById[Acts.FAMILY[verb]] ~= nil).toBe(true)
				seen[Acts.FAMILY[verb]] = true
				count += 1
			end
			for _ in Acts.FAMILY do
				count -= 1
			end
			expect(count).toBe(0)
			for act in Acts.ById do -- each of the twelve can be met
				expect(seen[act]).toBe(true)
			end
		end)

		it("reads the first verb of a thing; one without verbs is plain", function()
			expect(Acts.of({ "pour", "hide" })).toBe("wet")
			expect(Acts.of({ "ring", "call" })).toBe("music")
			expect(Acts.of({ "spin", "rest" }, "throw")).toBe("throw") -- the swing
			expect(Acts.of({ "spin" }, "yodel")).toBe("spin")
			expect(Acts.of({})).toBe("plain")
			expect(Acts.of({ "yodel" })).toBe("plain")
			expect(Acts.ById.plain.dull).toBe(true)
		end)
	end)
end
