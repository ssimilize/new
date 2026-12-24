-- The first minute with a thumb that only pushes forward.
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
	end)
end
