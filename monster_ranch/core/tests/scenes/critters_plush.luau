-- All 36 in plush, then in frost, the weather with the most shine: cloth is matt, nothing may have a white spot.
--		python tools/line.py stuff + shot critters_plush --strip 2 --size 900x506 --scale 1 --limit 1500 --out build/shots/plush36
return function(s)
	local C = s.Core.Critters
	require(s.c.core.Cover).Share = function() -- nobody plays here: a body may take its seconds in one go
		return 2
	end
	local pets = {}
	for i, row in require(game:GetService("ReplicatedStorage").Content.Lines).List do
		local pet = C.New({ line = row.id, form = 1, stuff = "plush", size = 3, still = true, role = "wild" })
		local column, back = (i - 1) % 9, (i - 1) // 9
		pet:Place(CFrame.new((column - 4) * 4.4, back * 2.6, -back * 5) * CFrame.Angles(0, math.pi, 0))
		pets[i] = pet
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 14, 26), Vector3.new(0, 4.5, -6)), 50)
	for _ = 1, 90 do
		s:Step(1)
		local all = true
		for _, pet in pets do
			all = all and pet.mesh ~= nil
		end
		if all then
			break
		end
	end
	s:Shot("all in plush")
	for _, pet in pets do
		pet:Coat("frost", true)
	end
	s:Step(3)
	s:Shot("all in plush, frost")
end
