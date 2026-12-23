-- Clothes on the four bodies of a line, near.
return function(s)
	local C = s.Core.Critters
	for form = 1, 4 do
		local pet = C.New({
			line = "staticat",
			form = form,
			size = 6,
			still = true,
			detail = "full",
			outfit = { scarf = true, hat = "crown" },
		})
		pet:Place(CFrame.new((form - 1) * 7, 0, 0) * CFrame.Angles(0, math.pi + 0.5, 0))
	end
	s:Camera(CFrame.lookAt(Vector3.new(10.5, 5, 25), Vector3.new(10.5, 3.8, 0)), 36)
	s:Step(2)
	s:Shot("dressed")
end
