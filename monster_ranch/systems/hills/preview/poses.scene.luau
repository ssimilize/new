-- The hill body of a line, 150 studs high when it stands, in what it can do lying down. python tools/shot.py hills/poses --strip 4
return function(s)
	local C = s.Core.Critters
	local acts = { "sleep", "curl", "lie", "sit", "yawn", "stretch" }
	local pet =
		C.New({ line = "staticat", form = 4, size = 150, still = true, quiet = true, detail = "full" })
	pet:Place(CFrame.Angles(0, math.pi + 0.6, 0))
	s:Avatar(CFrame.new(-60, 0, 110) * CFrame.Angles(0, math.pi, 0))
	s:Camera(CFrame.lookAt(Vector3.new(0, 70, 380), Vector3.new(0, 55, 0)), 42)
	s:Step(1)
	for _, act in acts do
		local doing = pet:Do(act)
		s:Step(6)
		s:Shot(act)
		doing:Stop()
		s:Step(1.5)
	end
end
