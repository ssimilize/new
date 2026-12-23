-- Eggs, the phone: nothing is said that is not there in Spanish and Portuguese.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local nest = require("./Nest")(t)
	local start, draw, land, till = nest.start, nest.draw, nest.land, nest.till

	describe("Eggs client, words", function()
		for language, locale in { Spanish = "es-mx", Portuguese = "pt-br" } do
			it("the hatch speaks " .. language, function()
				local w = start({ localeId = locale })
				for rarity = 1, 4 do
					local coat = if rarity == 2 then "frost" else nil
					land(w, true)(
						draw(w, { new = rarity < 4, rarity = rarity, nest = 2 * rarity, coat = coat })
					)
					till(w, nil)
				end
				land(w, true)(draw(w, { new = false, rarity = 1, nest = 2 }))
				till(w, nil)
				-- Eight paw prints: the card that says so, and the one they call.
				w.h:Section(w.p, "Eggs").prints.clay = 8
				w.h.kernel.State:Dirty(w.p, { "profile", "Eggs", "prints" })
				w.h.kernel.State:FlushAll()
				w.c:Advance(0.2)
				local stop = w.c.kernel.Core.UI.Mount(w.c.playerGui.Hud.Layer, function()
					return w.Eggs:Card({ Nest = 3, Size = 3, Best = true, Do = function() end })
				end)
				w.c:Advance(0.5)
				stop()
				local called = draw(w, { nest = 3 })
				expect(called.called).toBe(true)
				land(w, true)(called)
				till(w, nil)
				expect(w.c.kernel.Core.UI.Gaps()).toEqual({})
			end)

			it("the book speaks " .. language, function()
				local w = start({
					localeId = locale,
					lines = { "staticat", "budling", "inklet", "cometkit" },
					clients = { "eggs" },
				})
				for _, page in { 1, 3, 10, 2, 11, 0 } do
					if page == 2 then
						w.h:Section(w.p, "Worlds").open = 2
						w.h:Section(w.p, "Eggs").prints = { jelly = 8 }
						w.h.kernel.State:Dirty(w.p, { "profile", "Worlds", "open" })
						w.h.kernel.State:Dirty(w.p, { "profile", "Eggs", "prints" })
						w.h.kernel.State:FlushAll()
						w.c:Advance(0.2)
					elseif page == 0 then -- once more with one single pet: the page with the odds has a line for that
						w = start({ localeId = locale, lines = { "staticat" }, clients = { "eggs" } })
						page = 10
					end
					w.c.kernel.Router:Open("Eggs.Book", { place = math.min(page, 10) })
					w.c:Advance(0.6)
					w.c.kernel.Router:Close()
					w.c:Advance(0.4)
				end
				expect(w.c.kernel.Core.UI.Gaps()).toEqual({})
			end)
		end
	end)
end
