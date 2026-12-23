-- What nobody asked for. python tools/shot.py ranch/ranch_odd --strip 3
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	local pets = {}
	for index, line in { "staticat", "budling", "inklet", "cometkit", "bubblin", "pebblet" } do
		pets[index] = { line, 1 + index * index * 1.2, 0, nil, index % 3 }
	end
	local c, _, _, Ranch = home({ pets = pets, jump = { "staticat" }, open = 1, hours = 1, mama = false })
	local parts = Ranch:_parts()
	parts.air:Hour("day")
	parts.air:Weather(false)
	local things = parts.odd.things
	local function me(x, z, turn)
		local at = plot * CFrame.new(x, 0.1, z) * CFrame.Angles(0, math.rad(turn), 0)
		c.character:PivotTo(at * CFrame.new(0, 3, 0))
		s:Avatar(at)
	end
	local function shot(label, from, to, wait)
		s:Camera(plot * CFrame.lookAt(from, to), 58)
		s:Step(wait or 0.3)
		s:Shot(label)
	end
	me(26, 22, -50)
	for _ = 1, 4 do
		things.carrot.act()
		s:Step(0.3)
	end
	shot("carrot", Vector3.new(16, 7, 34), Vector3.new(32, 6, 16), 0.1)
	me(-26, 2, 60)
	for _ = 1, 4 do
		things.duck.act()
		s:Step(0.2)
	end
	shot("duck", Vector3.new(-22, 7, 12), Vector3.new(-40, 2, -6))
	me(22, 6, 60)
	things.sprinkler.act()
	shot("sprinkler", Vector3.new(27, 7, 20), Vector3.new(12, 2, 2), 3)
	me(30, -12, 0)
	shot("sunflower, gnome", Vector3.new(20, 6, -3), Vector3.new(32, 3, -18), 5)
	me(42, -30, 40)
	shot("scarecrow", Vector3.new(34, 7, -20), Vector3.new(47, 4, -37), 1)
	me(8, 14, 150)
	shot("cloud, mole, butterfly", Vector3.new(8, 8, 30), Vector3.new(8, 4, 12), 9)
	-- The round grass, where pets are looked at and filmed (labs/film), and a camera that stands in a butterfly.
	me(3.5, -8.8, 200)
	s:Camera(plot * CFrame.lookAt(Vector3.new(10, 4, 5), Vector3.new(3.5, 2.2, -8.8)), 42)
	s:Step(0.5)
	s:Shot("round grass")
	s:Step(7) -- she holds still: the butterfly sits down
	shot("butterfly on her head", Vector3.new(7, 6.5, -2), Vector3.new(3.5, 5.4, -8.8), 0.3)
	local bug = things.butterflies.list[2]
	shot("camera in a butterfly", bug.place, bug.place + Vector3.new(-4, 0.4, -8), 0.5)
end
