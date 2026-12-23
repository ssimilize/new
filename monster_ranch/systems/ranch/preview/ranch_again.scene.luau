-- Big Mama woke a second time on the first day: what tells the player. python tools/shot.py ranch/ranch_again
return function(s)
	local Ranch = s.Content.Ranch
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local plot = s.Content.Sky.plot(1)
	local c, h, player =
		home({ pets = { { "staticat", 340 } }, jump = { "staticat" }, open = 2, mama = false })
	c.character:PivotTo(plot * CFrame.new(Ranch.PAD + Vector3.new(-6, 3, 6)))
	s:Avatar(plot * CFrame.new(Ranch.PAD + Vector3.new(-6, 0.1, 6)))
	s:Camera(c.kernel:Get("Ranch").View(plot), 70)
	h:Section(player, "Ranch").mama = 0
	s:Step(5)
	s:Shot("awake again")
	s:Step(2)
	s:Shot("two seconds later")
end
