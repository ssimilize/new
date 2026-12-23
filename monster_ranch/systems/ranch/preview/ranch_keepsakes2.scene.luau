-- Keepsakes 4, 5, 6 while they do their thing. python tools/shot.py ranch/ranch_keepsakes2 --strip 3
return function(s)
	local _, shows = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	shows({ 4, 5, 6 })
end
