--# selene: allow(unused_variable)
-- The baby and the teen sit, lie, sleep and eat on the ground beside the player. python tools/shot.py ranch/ranch_rest_young --strip 4
return function(s)
	local plot = s.Content.Sky.plot(1)
	local home, _, rests = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local _, _, _, Ranch = home({ pets = { { "staticat", 21 } }, jump = { "staticat" }, hours = 0.2 })
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(41.7), 0))
	rests(Ranch, 1, 2.6)
	rests(Ranch, 2, 3.9)
end
