return function(s)
	W.open(s)
	local C = s.Core.Critters
	W.part(V(400, 1, 400), CFrame.new(0, -0.5, 0), W.hex(0x7ED957))
	local lines = {}
	for _, row in s.Content.Lines.List do
		table.insert(lines, row.id)
	end
	for page = 0, 2 do
		local pets = {}
		for i = 1, 12 do
			local id = lines[page * 12 + i]
			for f = 1, 4 do
				local size = ({ 2, 3, 4, 6 })[f]
				local x, z = ((i - 1) % 6) * 17 + ({ 0, 2.6, 6, 11 })[f], ((i - 1) // 6) * -16
				table.insert(
					pets,
					C.New({ line = id, form = f, size = size, still = true, own = true, detail = "full" })
				)
				pets[#pets]:Place(CFrame.new(x - 48, ((i - 1) // 6) * 2, z) * CFrame.Angles(0, pi, 0))
			end
		end
		s:Camera(CFrame.lookAt(V(0, 22, 62), V(0, 4, -6)), 52)
		s:Step(1.2)
		local t = {}
		for i = 1, 12 do
			table.insert(t, lines[page * 12 + i])
		end
		s:Shot(table.concat(t, " "))
		print(table.concat(t, " "))
		for _, p in pets do
			p:Destroy()
		end
	end
end
