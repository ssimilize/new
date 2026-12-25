-- The calico kitten on a server: with one, two and twenty, and when somebody leaves in the middle; and nobody is a mouse who only lies there.
return function(t)
	local Rng = t.Package("Rng")
	local describe, it, expect = t.describe, t.it, t.expect
	describe("The kitten on the server", function()
		require("./Evening")(t).all("kitten")

		it("does not count somebody who stands still under the paw, nor her friend beside her", function()
			local Mouse = t.Shared("Dusk", "Wishes").ById.mouse
			local visit = { see = { x = 0, z = 0, fx = 0, fz = -1, step = 1 }, rng = Rng.new(3), help = {} }
			Mouse.begin(visit, 0)
			local folk = {
				{ user = 1, x = 0, z = 100, up = 0, size = 0, moved = 0 },
				{ user = 2, x = 20, z = 100, up = 0, size = 0, moved = 0 },
			}
			local work, facts = 0, {}
			for tick = 1, 240 do
				work += Mouse.step(visit, tick / 4, 0.25, folk, facts, function() end)
			end
			expect(work).toBe(0)
			expect(#facts > 5).toBe(true)
			expect(facts[1].what).toBe("flat")
		end)
	end)
end
