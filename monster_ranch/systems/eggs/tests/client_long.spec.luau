-- Eggs, the phone: every ending.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local nest = require("./Nest")(t)
	local start, draw, land, till, tap, count =
		nest.start, nest.draw, nest.land, nest.till, nest.tap, nest.count

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end

	describe("Eggs client, long", function()
		it("every ending, for every rarity, new and twin", function()
			local w = start({ lines = { "bubblin", "brassling" } })
			local endings = { "hat", "roll", "back", "upside", "spin", "plain", "helper" }
			for index, ending in endings do
				w.Eggs.Show().Ending = ending
				land(w, true)(draw(w, { rarity = 1 + index % 4, nest = 2 + index % 7, new = true }))
				till(w, nil)
				w.c:Advance(0.5)
				land(w, true)(draw(w, { rarity = 1 + index % 4, nest = 2 + index % 7, new = false }))
				till(w, nil)
				expect({ ending, w.c:Problems() }).toEqual({ ending, {} })
			end
			expect(count(w, "Hatched")).toBe(14)
			-- Everybody who came to look has gone home.
			local pets = w.c.kernel:Get("Pets")
			for _, line in { "bubblin", "brassling" } do
				local body = pets:Borrow(line, "spec")
				expect(body ~= nil).toBe(true)
				pets:GiveBack(line)
			end
		end)
	end)
end
