-- The first minute with hands that steer.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = require("./Film")(t)
	local world, FRAME = Film.world, Film.FRAME

	describe("the first minute", function()
		it(
			"goes on straight for whoever only pushes forward, although the picture stands beside her",
			function()
				local free, forward = world(), world()
				free.until_("ride", 5)
				forward.until_("ride", 5)
				local function look(w): any
					return w.c.globals.workspace.CurrentCamera.CFrame.LookVector
				end
				for _ = 1, 100 do
					local way = look(forward)
					local flat = math.sqrt(way.X * way.X + way.Z * way.Z)
					forward.push(way.X / flat, way.Z / flat)
					free.c:Advance(FRAME, FRAME)
					forward.c:Advance(FRAME, FRAME)
				end
				expect(look(free):Dot(look(forward)) > 0.94).toBe(true) -- 20 degrees
				expect(forward.c:Problems()).toEqual({})
			end
		)

		it("is steered from the third second on, and pulling back helps for a moment", function()
			local free, steered = world(), world()
			free.until_("ride", 5)
			steered.until_("ride", 5)
			steered.push(1, 0)
			for _ = 1, 80 do
				free.c:Advance(FRAME, FRAME)
				steered.c:Advance(FRAME, FRAME)
			end
			local a = free.c.globals.workspace.CurrentCamera.CFrame.Position
			local b = steered.c.globals.workspace.CurrentCamera.CFrame.Position
			expect((a - b).Magnitude > 25).toBe(true)
			steered.push(0, 0)
			free.until_("pull", 60)
			steered.until_("pull", 60)
			local _, idle = free.until_("sneeze", 12)
			steered.push(1, 0)
			local _, fought = steered.until_("sneeze", 14)
			expect(fought.pull > idle.pull + 0.8).toBe(true)
			expect(steered.c:Problems()).toEqual({})
		end)
	end)
end
