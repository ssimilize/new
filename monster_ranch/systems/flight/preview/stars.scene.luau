-- The star of every world: near, and as a flyer meets it. python tools/shot.py flight/stars --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local worlds =
		{ "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon", "shrine", "flight" }
	local list = {}
	for i, world in worlds do
		list[i] = world .. "/star"
		local column, row = (i - 1) % 6, (i - 1) // 6
		Kit:Put(
			list[i],
			CFrame.new((column - 2.5) * 5, 302 - row * 5, 0) * CFrame.Angles(0, (column % 2 - 0.5) * 0.6, 0)
		)
	end
	Kit:Ready(list, 30)
	s:Camera(CFrame.lookAt(Vector3.new(0, 299.5, 16), Vector3.new(0, 299.5, 0)), 55)
	s:Step(0.2)
	s:Shot("near")
	local steep = CFrame.new(0, 400, 0) * CFrame.Angles(math.rad(50), 0, 0)
	for i, name in list do
		Kit:Put(name, steep * CFrame.new((i - 6) * 6, 5, -60))
		Kit:Put(name, steep * CFrame.new((i - 6) * 4, -5, -30))
	end
	s:Camera(steep, 80)
	for _, world in { "toon", "moon" } do
		s.Core.Stage.World(world, 0)
		s:Step(0.1)
		s:Shot("60 and 30 studs, " .. world)
	end
end
