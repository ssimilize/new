-- The lids that give way to a head, seen from inside as the flyer does. python tools/shot.py world_jelly/dough --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local names = {
		"jelly/dough",
		"jelly/dough_nap",
		"jelly/dough_wide",
		"toon/dough",
		"toon/dough_nap",
		"toon/dough_wide",
	}
	Kit:Ready(names, 100)
	for index, name in names do
		local at = Vector3.new(index * 400, 300, 0)
		Kit:Put(name, CFrame.new(at), {})
		s:Step(0.2)
		for _, low in { -60, -12 } do
			s:Camera(
				CFrame.lookAt(at + Vector3.new(0, low, 5), at + Vector3.new(0, 100, -8), Vector3.zAxis),
				80
			)
			s:Shot(name .. " from " .. low)
		end
	end
end
