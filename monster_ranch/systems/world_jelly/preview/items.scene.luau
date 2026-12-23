-- The flight items of Jelly Lagoon: near, and as a flyer sees them 60 studs ahead. python tools/shot.py world_jelly/items --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local names = { "star", "ring", "glow", "wall", "nest", "cell" }
	local list = {}
	for i, name in names do
		list[i] = "jelly/" .. name
	end
	for i, name in list do
		Kit:Put(name, CFrame.new((i - 3.5) * 11, 300, 0) * CFrame.Angles(0, (i % 2 - 0.5) * 0.7, 0))
	end
	s:Avatar(CFrame.new(-33, 297.5, 0))
	Kit:Ready(list, 30)
	s:Camera(CFrame.lookAt(Vector3.new(0, 302, 44), Vector3.new(0, 300, 0)), 50)
	s:Step(0.2)
	s:Shot("near")
	local steep = CFrame.new(0, 400, 0) * CFrame.Angles(math.rad(50), 0, 0)
	for i, name in list do
		Kit:Put(name, steep * CFrame.new((i - 3.5) * 9, 6, -60))
		Kit:Put(name, steep * CFrame.new((i - 3.5) * 9, -9, -30))
	end
	s:Camera(steep, 80)
	for _, world in { "jelly", "toon", "moon" } do
		s.Core.Stage.World(world, 0)
		s:Step(0.1)
		s:Shot("60 and 30 studs, " .. world)
	end
end
