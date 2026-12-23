-- Keepsakes 1, 2, 3 while they do their thing. python tools/shot.py ranch/ranch_keepsakes --strip 3
return function(s)
	local _, shows = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = shows({ 1, 2, 3 })
	for label, look in
		{
			all = { Vector3.new(4, 24, 26), Vector3.new(-40, 0, -8) },
			eyes = { Vector3.new(-6, 7, 6), Vector3.new(-42, 3, -6) },
		}
	do
		s:Camera(plot * CFrame.lookAt(look[1], look[2]), 66)
		s:Step(0.1)
		s:Shot(label)
	end
end
