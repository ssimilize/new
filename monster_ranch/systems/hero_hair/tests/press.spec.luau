-- A hat presses down the hair that comes after it (Build/Press): it borrows the worker's Put for that, and gives it back.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Palettes = t.Shared("HeroWings", "Palettes")

	describe("HeroHair Press", function()
		it("hair that fails under a hat costs the hair, not the whole hero", function()
			local look = table.clone(Palettes.wobble)
			look.pieces = { "hat/emergencypudding", "hair/broken" }
			local broken = {
				id = "broken",
				slot = "hair",
				front = function()
					error("a fault in the hair")
				end,
				back = function() end,
			}
			local hero = Wear.dress(look, function(path: string): any
				return if path == "hair/broken"
					then broken
					else t.Shared("HeroHair", "Wear.hat.emergencypudding")
			end)
			expect(#hero.failed).toBe(1)
			expect(string.find(hero.failed[1], "a fault in the hair", 1, true) ~= nil).toBe(true)
			expect(hero.triangles > 1000).toBe(true)
		end)
	end)
end
