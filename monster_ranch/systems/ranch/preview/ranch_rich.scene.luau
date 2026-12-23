--# selene: allow(unused_variable)
-- The same three looks at the ranch of somebody who has played for weeks. python tools/shot.py ranch/ranch_rich
return function(s)
	local plot = s.Content.Sky.plot(1)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local lines, pages = {}, {}
	for index, line in s.Content.Lines.List do
		if index <= 27 then
			lines[#lines + 1] = { line.id, 40 * 1.9 ^ (index % 14), 1 + index % 4 }
		end
	end
	for _, world in s.Content.Worlds.List do
		pages[world.id] = true
	end
	local jump = { lines[1][1], lines[2][1], lines[3][1] }
	local c, h, player, Ranch =
		home({ pets = lines, jump = jump, jar = 48000, pages = pages, open = 8, hours = 6, wait = 3 })
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(41.7), 0))
	local function look(label, view, fov)
		s:Camera(view, fov or 65)
		s:Step(0.6)
		s:Shot(label)
	end
	for _, when in { "day", "evening" } do
		Ranch:_parts().air:Hour(when)
		s:Step(3)
		look("rich, first look " .. when, Ranch.View(plot), 70)
		look(
			"rich, from the gate " .. when,
			plot * CFrame.lookAt(Vector3.new(5, 15, -96), Vector3.new(0, 8, -40))
		)
		if s.size.X > 900 then
			look(
				"rich, from above " .. when,
				plot * CFrame.lookAt(Vector3.new(70, 62, 76), Vector3.new(-4, 0, -4))
			)
		end
	end
end
