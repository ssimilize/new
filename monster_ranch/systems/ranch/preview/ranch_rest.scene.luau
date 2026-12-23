--# selene: allow(unused_variable)
-- She sits, lies, sleeps and eats on the ground beside the player: close, and as the player sees it. python tools/shot.py ranch/ranch_rest --strip 2
return function(s)
	local plot = s.Content.Sky.plot(1)
	local home, _, rests = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local _, _, _, Ranch = home({ pets = { { "staticat", 21 } }, jump = { "staticat" }, hours = 0.2 })
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(41.7), 0))
	rests(Ranch, 3, 5.4, Ranch.View(plot))
end
