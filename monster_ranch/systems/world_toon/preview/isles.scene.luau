-- The islands of Toon Meadows as a flyer sees them: from below. python tools/shot.py world_toon/isles --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	local list = { "toon/isle_root", "toon/isle_lamp", "toon/isle_fall" }
	Kit:Ready(list, 100)
	for index, name in list do
		local at = Vector3.new(index * 500, 400, 0)
		Kit:Put(name, CFrame.new(at), {})
		s:Step(0.1)
		s:Camera(CFrame.lookAt(at + Vector3.new(8, -50, 46), at + Vector3.new(0, -8, 0)), 45)
		s:Shot(name)
		s:Camera(CFrame.lookAt(at + Vector3.new(-40, -40, -30), at + Vector3.new(0, -8, 0)), 45)
		s:Shot(name .. ", other side")
	end
end
