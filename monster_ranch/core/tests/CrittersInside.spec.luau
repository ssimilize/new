-- The camera in the middle of a body never sees a black sky: that body steps back until the camera is out (Critters/Inside).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Help = require("./CrittersHelp")(t)

	describe("Critters: the camera inside a body", function()
		it("fades the one it is in, nobody else, and gives her back when it is out", function()
			local c, Critters, g = Help.client()
			local function stand(x: number)
				local one =
					Critters.New({ line = "staticat", form = 4, own = false, still = true, size = 30 })
				one:Place(g.CFrame.new(x, 0, 0))
				return one
			end
			local big, other = stand(0), stand(200)
			Help.steps(c, 1)
			local camera = c.world.workspace.CurrentCamera
			local function faded(one: any): (number, number)
				local least, most = 1, 0
				for _, part in one.model:GetDescendants() do
					if part:IsA("BasePart") then
						least = math.min(least, part.LocalTransparencyModifier)
						most = math.max(most, part.LocalTransparencyModifier)
					end
				end
				return least, most
			end
			camera.CFrame = g.CFrame.new(0, 12, 90)
			Help.steps(c, 0.1)
			expect(select(2, faded(big))).toBe(0)

			camera.CFrame = big:Bounds()
			Help.steps(c, 1 / 60)
			expect(faded(big) > 0.8).toBe(true) -- at once, all of her
			expect(select(2, faded(other))).toBe(0)

			camera.CFrame = g.CFrame.new(0, 12, 90)
			Help.steps(c, 1 / 60)
			expect(faded(big)).toBe(1) -- a moment longer, then all of her at once: half of her would be torn ink
			for _ = 1, 30 do
				Help.steps(c, 1 / 60)
				local least, most = faded(big)
				expect(least == most and (most == 0 or most == 1)).toBe(true)
			end
			expect(select(2, faded(big))).toBe(0)
			expect(Critters.World.inside.Count).toBe(0)

			camera.CFrame = big:Bounds()
			Help.steps(c, 0.1)
			big:Destroy() -- she goes while the camera is in her
			Help.steps(c, 0.1)
			expect(Critters.World.inside.Count).toBe(0)
			other:Destroy()
			expect(Help.problems(c)).toBe("")
		end)
	end)
end
