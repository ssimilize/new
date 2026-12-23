-- A file of its own: what other tests leave to the garbage collector swings by megabytes and would hide a leak.

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)
	local client, steps = Help.client, Help.steps

	describe("Critters: nothing stays behind", function()
		it("leaves no part, connection or table behind after 100 lives", function()
			local c, Critters, g = client()
			local function life(count)
				for i = 1, count do
					local pet = Critters.New({
						line = "staticat",
						kg = 60,
						coat = if i % 2 == 0 then "thunder" else nil,
						rank = i % 10,
						outfit = { scarf = true, hat = "crown" },
					})
					pet:Place(g.CFrame.identity)
					pet:Do("cheer")
					pet:Anchor("head")
					c:Advance(1 / 30)
					pet:Destroy()
				end
			end
			life(5)
			steps(c, 0.5)
			local folder = Critters.World.folder
			expect(#folder:GetDescendants()).toBe(0)
			t.Collect()
			-- What leaks grows in every round.
			local before, least = gcinfo(), math.huge
			for _ = 1, 3 do
				life(100)
				steps(c, 0.5)
				expect(#folder:GetDescendants()).toBe(0)
				expect(#Critters.List()).toBe(0)
				t.Collect()
				local now = gcinfo()
				least, before = math.min(least, now - before), now
			end
			expect(least).toBeLessThan(100) -- 0 when this was written, for 100 pets
			Critters.Detach()
			expect(folder.Parent).toBe(nil)
		end)
	end)
end
