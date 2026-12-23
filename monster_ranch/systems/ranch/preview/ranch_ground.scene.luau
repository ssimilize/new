-- The ground from close by: clumps, stones, turf, with a player for size. python tools/shot.py ranch/ranch_ground
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	home({ pets = { { "staticat", 21 } }, jump = { "staticat" } })
	s:Avatar(plot * CFrame.new(30, 0.1, 13) * CFrame.Angles(0, math.rad(-40), 0))
	for label, at in
		{
			flowers = { Vector3.new(54, 5, 19), Vector3.new(45, 0.6, 9) },
			stones = { Vector3.new(24, 6.5, 33), Vector3.new(20, 0, 20) },
			lawn = { Vector3.new(4, 9, 34), Vector3.new(-6, 0, 12) },
		}
	do
		s:Camera(plot * CFrame.lookAt(at[1], at[2]), 60)
		s:Step(0.3)
		s:Shot(label)
	end
end
