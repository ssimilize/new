-- The star pile in its nine sizes, and the burst of a big one. python tools/shot.py ranch/ranch_pile --strip 4
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local c, _, _, _, plot = home({
		pets = { { "staticat", 60 }, { "budling", 300 }, { "inklet", 4 }, { "cometkit", 25 } },
		jump = { "budling" },
		open = 3,
		hours = 9,
		mama = false,
	})
	local me = plot * CFrame.new(6, 0, 34) * CFrame.Angles(0, math.rad(-140), 0)
	c.character:PivotTo(me * CFrame.new(0, 3, 0))
	s:Avatar(me)
	s:Camera(plot * CFrame.lookAt(Vector3.new(-8, 10, 14), Vector3.new(14, 4, 44)), 60)
	s:Step(1)
	s:Shot("nine hours")
	local Kit = s.Core.World.Kit
	for size = 1, 9 do
		Kit:Put("toon/pile_" .. size, plot * CFrame.new(-34 + (size - 1) * 8.6, 0, -8 + (size % 2) * 3), {})
	end
	s:Camera(plot * CFrame.lookAt(Vector3.new(2, 20, -44), Vector3.new(0, 1, -4)), 62)
	s:Step(0.2)
	s:Shot("sizes")
	s:Camera(plot * CFrame.lookAt(Vector3.new(-8, 10, 14), Vector3.new(14, 6, 44)), 65)
	c.character:PivotTo(plot * CFrame.new(12, 3, 42))
	s:Avatar(plot * CFrame.new(8, 0, 38) * CFrame.Angles(0, math.rad(-140), 0))
	for _, wait in { 0.35, 0.5, 0.6, 0.8 } do
		s:Step(wait)
		s:Shot("burst")
	end
end
