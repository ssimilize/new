-- Through a floor in nine crafts, seen from behind the flyer: each world gives way like what it is made of.
--   python tools/shot.py fx_floors --strip 6 --size 640x360
return function(s)
	local Stage, Worlds = s.Core.Stage, s.Content.Worlds
	s.workspace.Ground.Transparency = 1
	s:Avatar(CFrame.new(0, 60, 0) * CFrame.Angles(math.rad(65), 0, 0))
	local filming = Stage.Camera:Take({
		name = "scene",
		blend = 0,
		step = function()
			return CFrame.lookAt(Vector3.new(0, 57, 17), Vector3.new(0, 64, -14)), 70
		end,
	})
	s:Step(1)
	for _, world in Worlds.List do
		Stage.World(world.id, 0)
		s:Step(0.2)
		Stage.Moment("floor", Vector3.new(0, 63, -5))
		s:Step(0.13, 1 / 60)
		s:Shot(world.id .. " 0.1 s")
		s:Step(0.27, 1 / 60)
		s:Shot(world.id .. " 0.4 s")
		s:Step(2.6)
	end
	filming:Release(0)
end
