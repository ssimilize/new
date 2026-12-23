-- One plot at 1, 6 and 12 lines, 0, 1 and 3 pages. python tools/shot.py ranch/ranch_grows --strip 2
return function(s)
	local Lines = s.Content.Lines
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	for _, row in { { 1, 0 }, { 6, 1 }, { 12, 3 } } do
		local list, pages = {}, {}
		for index = 1, row[1] do
			list[index] =
				{ Lines.List[(index * 5 - 5) % 36 + 1].id, 20 * 1.33 ^ index, index % 4, nil, index % 3 }
		end
		for index = 1, row[2] do
			pages[index] = index
		end
		local _, _, _, Ranch = home({
			pets = list,
			jump = { list[1][1] },
			jar = 100,
			pages = pages,
			open = math.max(1, row[2]),
			hours = math.min(8, row[1] / 3),
			mama = false,
			wait = 2.5,
		})
		local air = Ranch:_parts().air
		air:Hour("day")
		air:Weather(false)
		s:Camera(plot * CFrame.lookAt(Vector3.new(26, 30, -118), Vector3.new(-2, 4, -10)), 60)
		s:Step(0.8)
		s:Shot(row[1] .. " lines, " .. row[2] .. " pages")
		s:Camera(plot * CFrame.lookAt(Vector3.new(34, 22, 2), Vector3.new(-14, 2, 12)), 70)
		s:Step(0.3)
		s:Shot("inside")
	end
end
