-- On her clothes a part's button wears the colour that part has, and no word: "TERCEIRA" does not fit a phone's button.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start = require("./lib/Wild")(t) -- with the hud, as in the game: its buttons can wear a colour

	describe("HeroStudio client, parts of a piece", function()
		it("shows each part by its dot, and a new colour arrives on it", function()
			local w = start()
			w.own:Open("outfit")
			w.c:Advance(1, 1 / 15)
			w.click("Paint")
			w.click("Pot_3")
			local dot = w.find("Pick_main"):FindFirstChild("Dot", true)
			expect(dot.BackgroundColor3 == w.find("Pot_3").BackgroundColor3).toBe(true)
			expect(w.find("Pick_second"):FindFirstChild("Dot", true) ~= nil).toBe(true)
			expect(w.find("Pick_second"):FindFirstChild("Sewn", true)).toBeNil() -- no letters on it
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
