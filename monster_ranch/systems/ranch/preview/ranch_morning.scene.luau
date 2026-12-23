-- The first time a day: gold light, socks, a yawn that blows hats off, stretching. python tools/shot.py ranch/ranch_morning --strip 3
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local c, _, _, Ranch, plot = home({
		pets = {
			{ "staticat", 9 },
			{ "budling", 40 },
			{ "inklet", 3 },
			{ "cometkit", 14 },
			{ "bubblin", 2 },
			{ "pebblet", 6 },
		},
		jump = { "budling" },
		open = 3,
		hours = 9,
		wait = 0.2,
	})
	local me = plot * CFrame.new(20, 0, -8) * CFrame.Angles(0, math.rad(50), 0)
	c.character:PivotTo(me * CFrame.new(0, 3, 0))
	s:Avatar(me)
	s:Camera(plot * CFrame.lookAt(Vector3.new(30, 12, 4), Vector3.new(-20, 8, 16)), 68)
	s:Step(6)
	c.world:Run(function()
		Ranch:_parts().morning:Play()
	end)
	for _, wait in { 0.5, 1.4, 0.9, 0.9, 0.9, 4 } do
		s:Step(wait)
		s:Shot(string.format("%.1f s", Ranch:_parts().morning.t or 99))
	end
end
