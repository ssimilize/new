-- The measuring post on the ranch, whole and from close by. python tools/shot.py ranch/ranch_post
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	local c = home({ pets = { { "staticat", 340 } }, jump = { "staticat" }, open = 3 })
	c.character:PivotTo(plot * CFrame.new(28, 3, -44))
	s:Avatar(plot * CFrame.new(28, 0.1, -44))
	local function look(label, from, at, fov)
		s:Camera(plot * CFrame.lookAt(from, at), fov)
		s:Step(1)
		s:Shot(label)
	end
	look("whole", Vector3.new(16, 14, -18), Vector3.new(23, 23, -55), 66)
	look("near", Vector3.new(29, 9, -36), Vector3.new(24, 12, -55), 56)
end
