-- At the Moon, in the silence of the first flight: the player sees who flies there, once, big and from the front.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	describe("Opening client, who flies there", function()
		it(
			"shows the flyer from the front for two seconds, gives the camera back, then the egg comes",
			function()
				local me = Child.join()
				local c = me.c
				local Flight = c.kernel:Get("Flight")
				local camera = c.world.workspace.CurrentCamera
				me.until_("throw", 14)
				local function phase(): string?
					local now = Flight:Now()
					return now and now.phase
				end
				local waited = 0
				while phase() ~= "gift" and waited < 60 do
					me.wait(0.05)
					waited += 0.05
				end
				expect(phase()).toBe("gift")
				-- Seconds in which the face is looked at from near: the camera on the side the figure turns to.
				local seen, silence, nearest = 0, 0, math.huge
				while phase() == "gift" and silence < 6 do
					local frame = Flight:Now().frame
					local way = camera.CFrame.Position - frame.Position
					if way.Magnitude < 11 and way.Unit:Dot(frame.YVector) > 0.85 then
						seen += 0.05
					end
					nearest = math.min(nearest, way.Magnitude)
					me.wait(0.05)
					silence += 0.05
				end
				expect({ seen >= 1.5, nearest > 6, silence < 4.1 }).toEqual({ true, true, true })
				expect(phase()).toBe("dive")
				me.wait(1)
				for _, take in c.kernel.Core.Stage.Camera._takes do
					expect(take.name ~= "OpeningShot").toBe(true)
				end
				me.until_("egg", 30)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
