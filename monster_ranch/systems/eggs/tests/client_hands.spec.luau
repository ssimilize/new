-- Eggs, the phone: hands and keys, reduced motion, a bad line.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local nest = require("./Nest")(t)
	local start, draw, land, till, tap, count =
		nest.start, nest.draw, nest.land, nest.till, nest.tap, nest.count

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end

	describe("Eggs client, hands and lines", function()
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
