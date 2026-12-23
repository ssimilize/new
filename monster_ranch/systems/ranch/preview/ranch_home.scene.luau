--# selene: allow(unused_variable)
-- The first look at home: a new player, and one who has come far. python tools/shot.py ranch/ranch_home --strip 4
return function(s)
	local Lines, Sky = s.Content.Lines, s.Content.Sky
	local plot = Sky.plot(1)

	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local function first(c, view)
		local root = c.character.PrimaryPart
		s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(41.7), 0))
		s:Camera(view, 70)
		s:Step(1)
	end

	local c, h, player, Ranch = home({ pets = { { "staticat", 21 } }, jump = { "staticat" }, hours = 0.2 })
	first(c, Ranch.View(plot))
	s:Shot("new player")

	local list = {}
	for index = 1, 12 do
		local line = Lines.List[(index * 5 - 5) % 36 + 1].id
		list[index] =
			{ line, 20 * 1.95 ^ (index * 13 / 12), index % 4, index % 5 == 0 and "golden" or nil, index % 3 }
	end
	c, h, player, Ranch = home({
		pets = list,
		jump = { list[2][1], list[4][1], list[6][1], list[9][1] },
		fly = { list[1][1] },
		jar = 480000,
		pages = { 1, 2, 3, 4, 5 },
		open = 6,
		hours = 7.5,
	})
	first(c, Ranch.View(plot))
	s:Shot("rich player")
	local function look(label, from, at, fov)
		s:Camera(plot * CFrame.lookAt(from, at), fov or 65)
		s:Step(0.6)
		s:Shot(label)
	end
	look("from the gate", Vector3.new(6, 16, -72), Vector3.new(-2, 0, 20))
	look("from above", Vector3.new(70, 62, 76), Vector3.new(-4, 0, -4))
	look("pond", Vector3.new(-14, 9, 10), Vector3.new(-42, 1, -10))
	look("gate", Vector3.new(4, 6, -36), Vector3.new(2, 9, -62))
end
