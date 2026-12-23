-- The plank snaps up under 20 kg, 200 kg, 2 t, 20 t and 100 t, seen from where the player stands.
--   python tools/shot.py fx_bangs --strip 4 --size 640x360
return function(s)
	local Stage, Worlds = s.Core.Stage, s.Content.Worlds
	s:Avatar(CFrame.new(-4, 0, 3) * CFrame.Angles(0, math.rad(150), 0))
	s.workspace.Ground.Color = Worlds.ById.toon.colours.base
	s.workspace.Ground.Material = Enum.Material.SmoothPlastic
	local filming = Stage.Camera:Take({
		name = "scene",
		blend = 0,
		step = function()
			return CFrame.lookAt(Vector3.new(3, 9, 32), Vector3.new(0, 8, 0)), 60
		end,
	})
	s:Step(2)
	for _, kg in { 20, 200, 2000, 20000, 100000 } do
		Stage.Moment("bang", Vector3.new(0, 0.5, 0), { kg = kg, ground = 0 })
		local before = 0
		for _, at in { 0.05, 0.18, 0.4, 0.9 } do
			s:Step(at - before, 1 / 60)
			before = at
			s:Shot(string.format("%d kg, %.2f s", kg, at))
		end
		s:Step(3)
	end
	filming:Release(0)
end
