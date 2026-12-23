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
		it("the frame she comes out in paints no portrait: that was done before", function()
			local w = start({})
			local critters = w.c.kernel.Core.Critters
			local portrait, state, painted = critters.Portrait, nil, {}
			critters.Portrait = function(...)
				state = w.Eggs.Show().Now and w.Eggs.Show().Now.state
				table.insert(painted, state)
				return portrait(...)
			end
			land(w, true)(draw(w, { new = true }))
			till(w, "love")
			w.c:Advance(0.2)
			critters.Portrait = portrait
			expect(#painted).toBe(1)
			expect(painted[1] ~= "love" and painted[1] ~= "glow").toBe(true)
			local born = w.c.playerGui:FindFirstChild("Born", true)
			expect(born ~= nil and born.Visible).toBe(true)
			till(w, nil)
			fine(w)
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
