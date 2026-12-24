-- What visitors think of, side by side: a ride on his back, and three lands to sleep in. Can one read it?
-- python tools/shot.py village/thoughts --size 1136x640
return function(s)
	local c = s:Play({ systems = {}, clients = { "folk" } })
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local middle = Vector3.new(0, 60, 600)
	c.character:PivotTo(CFrame.new(0, 3, 900))
	for index, name in { "umble_up", "umble_toon", "umble_plush", "umble_jelly" } do
		local at = CFrame.new(middle + Vector3.new((index - 2.5) * 9.4, 0, 0))
		s.Core.World.Kit:Put("folk/thought", at, {})
		s.Core.World.Kit:Put("village/" .. name, at * CFrame.new(-1.25, -1.75, 0.9), { scale = 0.72 })
	end
	s.Core.World.Kit:Ready(nil, 60)
	s:Step(1 / 30)
	s:Camera(CFrame.lookAt(middle + Vector3.new(0, 1, 32), middle), 46)
	s:Shot("four thoughts")
end
