-- The lanterns: dark by day, warm in the evening and at night. python tools/shot.py ranch/ranch_lamps --strip 4
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	local _, _, _, Ranch = home({
		pets = { { "staticat", 40 }, { "nullkit", 300 }, { "bubblin", 90 } },
		jump = { "staticat" },
		open = 3,
		pages = { 1 },
		hours = 2,
		mama = false,
		wait = 2,
	})
	local air = Ranch:_parts().air
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(51.9), 0))
	for _, hour in { "day", "evening", "night" } do
		air:Weather(false)
		air:Hour(hour)
		s:Step(if hour == "evening" then 16 else 3)
		s:Camera(Ranch.View(plot), 70)
		s:Step(0.2)
		s:Shot(hour)
		s:Camera(plot * CFrame.lookAt(Vector3.new(38, 9, 34), Vector3.new(10, 2, -6)), 60)
		s:Step(0.2)
		s:Shot(hour .. ", the meadow")
	end
end
