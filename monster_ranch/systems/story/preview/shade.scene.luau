-- Under the giant washing at noon: before its shadow, at the rim, a third of the way in, and in the middle.
-- python tools/shot.py story/shade --strip 4 --size 800x450
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end)
	local W = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).WASHING
	local pet = s.Core.Critters.New({ line = "budling", form = 1, size = 11, stuff = "ink", still = true })
	local floor = g.floor.Height(W.x, W.z)
	local street = V(W.x, floor, W.z)
	g.look(street + V(-150, 16, 20), street, 66, 1)
	local sun = s.game:GetService("Lighting"):GetSunDirection()
	local dark = V(W.x - sun.X / sun.Y * 78, floor, W.z - sun.Z / sun.Y * 78)
	local function stand(step: number, what: string)
		local at = V(dark.X + step, g.floor.Height(dark.X + step, dark.Z), dark.Z)
		pet:Place(CFrame.lookAlong(at, V(1, 0, 0.1).Unit))
		g.look(at + V(-26, 15, 0), at + V(30, 9, 3), 66, 3)
		g.shot(what)
	end
	stand(-112, "in the sun, before it")
	stand(-62, "at the rim")
	stand(-46, "a third of the way in")
	stand(0, "in the middle")
end
