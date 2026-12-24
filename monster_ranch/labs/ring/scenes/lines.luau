return function(s)
	local C = s.Core.Critters
	for _, line in
		{ "staticat", "mossbun", "gravitoad", "yetikit", "inklet", "tempestray", "budling", "cindlet" }
	do
		local x, pets = -4, {}
		for form, size in { 4, 8, 16, 32 } do
			local pet =
				C.New({ line = line, form = form, size = size, still = true, own = true, detail = "full" })
			pet:Place(CFrame.new(x + size / 2, 0, 0) * CFrame.Angles(0, math.pi + 0.35, 0))
			x += size + 2
			pets[form] = pet
		end
		s:Camera(CFrame.lookAt(Vector3.new(28, 16, 80), Vector3.new(28, 15, 0)), 36)
		s:Step(1)
		s:Shot(line)
		for _, pet in pets do
			pet:Destroy()
		end
	end
end
