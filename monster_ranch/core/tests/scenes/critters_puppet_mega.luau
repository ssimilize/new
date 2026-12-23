return function(s)
	local C = s.Core.Critters
	local pet = C.New({ line = "staticat", form = 4, size = 16, still = true, detail = "full" })
	pet:Place(CFrame.Angles(0, math.pi + 0.45, 0))
	s:Avatar(CFrame.new(-10, 0, 6) * CFrame.Angles(0, math.pi, 0))
	s:Camera(CFrame.lookAt(Vector3.new(0, 11, 46), Vector3.new(0, 9.5, 0)), 38)
	s:Step(3)
	s:Shot("mega")
end
