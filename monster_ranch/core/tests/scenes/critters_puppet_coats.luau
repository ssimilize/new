-- Coats on a body from the workshop: only the skin takes the colour, face and cloud stay.
return function(s)
	local C = s.Core.Critters
	local x = 0
	for i, coat in { "", "gilded", "frost", "shadow" } do
		local pet = C.New({ line = "staticat", form = 1 + i % 3, size = 6, still = true, detail = "full" })
		if coat ~= "" then
			pet:Coat(coat)
		end
		pet:Place(CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi + 0.35, 0))
		x += 6.5
	end
	s:Camera(CFrame.lookAt(Vector3.new(9.7, 5, 24), Vector3.new(9.7, 3.6, 0)), 34)
	s:Step(3)
	s:Shot("coats")
end
