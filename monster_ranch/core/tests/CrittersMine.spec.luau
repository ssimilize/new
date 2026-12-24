-- The monster she rides is never a ball on its way: its four bodies come before everybody else's and stay (Critters.Mine).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)

	describe("Critters: her own four bodies", function()
		it("start at once, however many others stand in the line", function()
			local c = Help.client()
			local Meshes = c:require(c.core.Critters.Meshes)
			local line = Meshes.new()
			line.busy = 4 -- four strangers are being made and take their time
			line:Get("pebblet/3", false)
			line:Get("mossbun/3", false)
			line:Get("staticat/1", false) -- hers, but asked for by somebody else, before she took it
			c.world:Run(function()
				line:Mine({ { "staticat/2" }, { "staticat/1" }, { "staticat/3" }, { "staticat/4" } })
			end)
			local waits = {}
			for i, job in line.queue do
				waits[i] = job.key
			end
			expect(waits).toEqual({ "pebblet/3", "mossbun/3" })
			-- The one she is about to meet is the next in the line, but takes no place of hers.
			c.world:Run(function()
				line:Mine({ { "drizzlet/2" } }, "foe")
			end)
			expect(#line.queue).toBe(4)
			expect(line:_pick().form).toBe("drizzlet/2")
			expect(line:_pick().form).toBe("drizzlet/2")
			expect(line:_pick().form).toBe("pebblet/3")
			line:Destroy()
		end)

		it("come before a herd that asked first, and are never let go of", function()
			local c, Critters, g = Help.client()
			local herd = {}
			for i, line in
				{ "pebblet", "mossbun", "drizzlet", "inklet", "jellow", "twinklet", "yetikit", "cindlet" }
			do
				herd[i] = Critters.New({ line = line, form = 3, own = false, still = true })
				herd[i]:Place(g.CFrame.new(i * 6, 0, -20))
			end
			expect(Critters.Mine("staticat", nil, 2)).toBe(false)
			local waited = 0
			while not Critters.Mine("staticat", nil, 2) and waited < 30 do
				Help.steps(c, 0.1)
				waited += 0.1
			end
			expect(waited < 30).toBe(true)
			for _, one in herd do
				one:Destroy()
			end
			Help.steps(c, 130, 5) -- nobody wears them, nobody asks
			expect(Critters.Mine("staticat")).toBe(true)
			local pet = Critters.New({ line = "staticat", form = 4, own = true, still = true })
			pet:Place(g.CFrame.new())
			c:Advance(1 / 60, 1 / 60)
			expect(pet.egg == nil and pet.mesh ~= nil).toBe(true)
			pet:Destroy()
			Critters.Mine(nil)
			expect(Help.problems(c)).toBe("")
		end)
	end)
end
