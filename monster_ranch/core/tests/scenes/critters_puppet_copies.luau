-- The near copy beside the far one: how close may the far one come?
return function(s)
	local C = s.Core.Critters
	local x = 0
	for _, row in { { 1, "full" }, { 1, "light" }, { 3, "full" }, { 3, "light" } } do
		local pet = C.New({ line = "staticat", form = row[1], size = 6, still = true, detail = row[2] })
		pet:Place(CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi + 0.35, 0))
		x += 6.5
	end
	s:Camera(CFrame.lookAt(Vector3.new(9.7, 5, 24), Vector3.new(9.7, 3.6, 0)), 34)
	s:Step(2)
	s:Shot("near, far, near, far")
end
