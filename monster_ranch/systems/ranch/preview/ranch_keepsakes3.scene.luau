-- Keepsakes 7, 8, 9 while they do their thing. python tools/shot.py ranch/ranch_keepsakes3 --strip 3
return function(s)
	local _, shows = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	shows({ 7, 8, 9 })
end
