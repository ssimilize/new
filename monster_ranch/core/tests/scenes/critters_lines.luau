-- All 36 lines, baby, teen, adult and mega, nine lines a picture, all at one height so that shapes can be compared.
return function(s)
	local C = s.Core.Critters
	local lines = s.Content.Lines.List
	s:Camera(CFrame.lookAt(Vector3.new(0, 15, 62), Vector3.new(0, 8.6, 0)), 24)
	for page = 0, 3 do
		local pets = {}
		for column = 1, 9 do
			local line = lines[page * 9 + column]
			for form = 1, 4 do
				local pet = C.New({
					line = line.id,
					form = form,
					size = 3.6,
					still = true,
					own = true,
					detail = "full",
				})
				local back = form - 1
				pet:Place(
					CFrame.new((column - 5) * 5.1, back * 4.6, -back * 3) * CFrame.Angles(0, math.pi + 0.5, 0)
				)
				table.insert(pets, pet)
			end
		end
		s:Step(1.2)
		s:Shot(lines[page * 9 + 1].id .. " to " .. lines[page * 9 + 9].id)
		for _, pet in pets do
			pet:Destroy()
		end
		s:Step(0.3)
	end
end
