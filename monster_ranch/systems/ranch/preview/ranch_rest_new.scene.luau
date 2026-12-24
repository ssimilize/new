--# selene: allow(unused_variable)
-- Grown pets that came into the game on 24 December sit, lie, sleep and eat on the grass of the ranch. python tools/shot.py ranch/ranch_rest_new --strip 4
return function(s)
	local plot = s.Content.Sky.plot(1)
	local home, _, rests = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local _, _, _, Ranch =
		home({ pets = { { "staticat", 21 } }, jump = { "staticat" }, hours = 0.2, hero = false })
	for _, line in { "cindlet", "gravitoad", "twinklet", "mossbun" } do
		rests(Ranch, 3, 5.4, nil, line)
	end
end
