-- Eggs, the phone: every ending, hands and keys, reduced motion, a bad line.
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

		it("keys, pad and mouse crack it too", function()
			for _, how in { "Space", "ButtonA", "mouse" } do
				local w = start({ touch = false })
				land(w)(draw(w))
				till(w, "sit")
				for _ = 1, 3 do
					if how == "mouse" then
						tap(w)
					else
						w.c:Press(how)
						w.c:Advance(0.1)
					end
				end
				expect({ how, count(w, "Cracked") }).toEqual({ how, 3 })
				till(w, nil)
				fine(w)
			end
		end)

		it("reduced motion shows the same story", function()
			local w = start()
			w.c.kernel.Prefs.Motion(false)
			land(w)(draw(w, { new = true }))
			till(w, "sit")
			for _ = 1, 3 do
				tap(w)
			end
			till(w, nil)
			expect(count(w, "Hatched")).toBe(1)
			fine(w)
		end)

		it("on a slow line that loses every third message the shell is opened in the end", function()
			local w = start({ network = { lag = 0.6, loss = 0.33, seed = 5 } })
			for _ = 1, 4 do
				land(w, true)(draw(w))
				till(w, nil)
				w.c:Advance(3)
			end
			expect(count(w, "Hatched")).toBe(4)
			w.c.network.loss, w.c.network.lag = 0, 0
			land(w, true)(draw(w))
			till(w, nil)
			w.c:Advance(3)
			expect(nest.saved(w)).toBe(false)
			fine(w)
		end)
	end)
end
