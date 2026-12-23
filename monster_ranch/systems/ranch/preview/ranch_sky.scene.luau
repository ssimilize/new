-- Weather, evening and night over the ranch. python tools/shot.py ranch/ranch_sky --strip 3
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	local pets = {}
	for index, line in
		{ "staticat", "budling", "inklet", "cometkit", "bubblin", "pebblet", "cindlet", "eclipsette" }
	do
		pets[index] = { line, 14 * 1.9 ^ index, index % 3, nil, index % 3 }
	end
	local c, _, _, Ranch =
		home({ pets = pets, jump = { "eclipsette" }, open = 3, pages = { 1, 2 }, hours = 3, mama = false })
	local air = Ranch:_parts().air
	local at = plot * CFrame.new(20, 0.1, 22) * CFrame.Angles(0, math.rad(60), 0)
	c.character:PivotTo(at * CFrame.new(0, 3, 0))
	s:Avatar(at)
	local function shot(label, seconds)
		s:Camera(plot * CFrame.lookAt(Vector3.new(38, 9, 34), Vector3.new(-4, 7, -14)), 68)
		s:Step(seconds or 2.4)
		s:Shot(label)
	end
	air:Hour("day")
	for _, coat in { "thunder", "frost", "rainbow", "candy", "aurora", "ember" } do
		air:Weather(coat)
		shot(coat)
	end
	air:Weather(false)
	s:Step(3)
	air:Hour("evening")
	shot("evening", 6)
	shot("lamps", 10)
	air:Hour("night")
	shot("night", 3)
end
