-- The strip on the ranch: what she holds, her dances and her poses, by hand; everybody around is told, nobody gets what is not hers.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rows = t.Shared("HeroStudio", "Rows")
	local start, FRAME = require("./lib/Client")(t), 1 / 15

	describe("HeroStudio client, the strip on the ranch", function()
		it("she uses what she holds as often as one likes, dances, and stops at the second tap", function()
			local dance
			for _, row in Rows.Slot.dance do
				dance = dance or row
			end
			local w = start({
				owned = { "hand/hammer", "hand/yoyo", dance.path },
				clients = { "pets", "ranch", "hero", "hero_studio" },
			})
			w.save.first = true
			w.c.world:Run(function()
				w.own:Open("outfit")
			end)
			w.c:Advance(1, FRAME)
			w.c.world:Run(function()
				w.own.State:Put("hand/hammer")
			end)
			w.click("Close", 1.4)
			local heroes = w.c.kernel:Get("Hero")
			for _ = 1, 60 do
				local mine = heroes:Mine()
				if mine and mine:Ready() and mine.Holds then
					break
				end
				w.c:Advance(0.2, FRAME)
			end
			expect(heroes:Mine().Holds).toBe(true)
			w.c.world:Run(function()
				w.own.Moves:Toggle()
			end)
			w.c:Advance(0.6, FRAME)
			expect(w.find("Move_hand_yoyo")).toBeNil() -- only what is in her hand
			for _ = 1, 2 do
				w.click("Move_hand_hammer", 0.4)
				expect(heroes:Mine()._mover.name).toBe("use")
				expect(w.h:LastEvent(w.p, "HeroStudio.Moved").payload.path).toBe("hand/hammer")
				w.c:Advance(2, FRAME)
				expect(heroes:Mine()._mover.name ~= "use").toBe(true)
			end
			w.click("Move_dance_" .. dance.id, 0.6)
			expect(heroes:Of():Dancing()).toBe(dance.id)
			w.click("Move_dance_" .. dance.id, 0.6)
			expect(heroes:Of():Dancing()).toBeNil()
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
