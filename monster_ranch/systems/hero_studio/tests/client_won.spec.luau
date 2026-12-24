-- Something new to wear: a card in the tray, one tap, and she has it on. And a wish has a mark where it is made.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Look = t.Shared("HeroStudio", "Look")
	local Rows = t.Shared("HeroStudio", "Rows")
	local start, FRAME = require("./lib/Wild")(t), 1 / 15

	describe("HeroStudio client: what she has won", function()
		it(
			"lies in the tray and is on her with one tap; a wish is marked; what was tried on goes back",
			function()
				local w = start({ known = true })
				local studio, Hud = w.h:System("HeroStudio"), w.c.kernel:Get("Hud")
				local one, two = Rows.From["hill/g_toon_1"][1], Rows.From["hill/g_toon_2"][1]
				studio:Give(w.p, one.path, "hill")
				studio:Give(w.p, two.path, "hill")
				w.c:Advance(1, FRAME)
				expect(Hud:Find("tray").Name).toBe("Won")
				w.click("PutOn", 1.5)
				expect(Look.read(studio:Code(w.p)).wear[one.slot]).toBe(one.id)
				expect(Hud:Find("tray").Name).toBe("Won") -- the second one
				w.click("PutOn", 1.5)
				expect(Hud:Find("tray")).toBeNil()
				expect(Look.read(studio:Code(w.p)).wear[two.slot]).toBe(two.id)
				-- She tries on the first piece of the tailor over it, wishes for it, and closes.
				local before = studio:Code(w.p)
				local wanted = Rows.From["tailor/toon"][1]
				w.own:Open("outfit")
				w.c:Advance(1, FRAME)
				w.c.world:Run(function()
					w.own.State:Put(wanted.path)
				end)
				w.c:Advance(0.5, FRAME)
				w.click("Get", 0.6)
				expect(w.h:Section(w.p, "HeroStudio").wish).toBe(wanted.path)
				w.click("Close", 1.5)
				expect(studio:Code(w.p)).toBe(before)
				expect(#Hud:Marks()).toBe(1)
				studio:Give(w.p, wanted.path, "tailor")
				w.c:Advance(1, FRAME)
				expect(#Hud:Marks()).toBe(0)
				expect(w.c:Problems({ "left out" })).toEqual({})
			end
		)
	end)
end
