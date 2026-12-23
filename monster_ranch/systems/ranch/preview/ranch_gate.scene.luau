-- The gate from the plaza, from inside, close by, and with somebody under it. python tools/shot.py ranch/ranch_gate
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	local c = home({ pets = { { "staticat", 21 } }, jump = { "staticat" } })
	local function look(label, stand, from, at)
		c.character:PivotTo(plot * CFrame.new(stand + Vector3.new(0, 3, 0)))
		s:Avatar(plot * CFrame.new(stand))
		s:Camera(plot * CFrame.lookAt(from, at), 60)
		s:Step(1.3)
		s:Shot(label)
	end
	look("from the plaza", Vector3.new(10, 0, -84), Vector3.new(15, 8, -98), Vector3.new(0, 11, -60))
	look("from inside", Vector3.new(-10, 0, -40), Vector3.new(-15, 8, -22), Vector3.new(0, 11, -60))
	look("under it", Vector3.new(1, 0, -62), Vector3.new(-12, 6, -78), Vector3.new(0, 12, -60))
	look("face", Vector3.new(4, 0, -76), Vector3.new(4, 15, -82), Vector3.new(0, 15, -60))
end
