-- The worlds that have no pack yet, one island, tile and tower of each. python tools/shot.py worlds/plain --strip 4
return function(s)
	local Kit = s.Core.World.Kit
	for _, id in { "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
		if not Kit:Has(id .. "/plain_tower") then
			continue -- it has a pack
		end
		s.Core.Stage.World(id, 0)
		local at = CFrame.new(0, 600, 0)
		local made = {
			Kit:Put(id .. "/plain_tower", at * CFrame.new(-95, -40, -90)),
			Kit:Put(id .. "/plain_floor", at * CFrame.new(20, 64, -60)),
			Kit:Put(id .. "/plain_isle", at * CFrame.new(10, -4, 0)),
			Kit:Put(id .. "/plain_thing", at * CFrame.new(8, -3, 2)),
			Kit:Put(id .. "/plain_thing", at * CFrame.new(17, -3, -3), { scale = 0.6 }),
		}
		Kit:Ready(nil :: any, 0)
		s:Step(3)
		s:Camera(at * CFrame.lookAt(Vector3.new(-14, -16, 78), Vector3.new(-14, 8, 0)), 62)
		s:Step(0.1)
		s:Shot(id)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
end
