-- Big Mama: asleep, one eye open, poked, the leap. python tools/shot.py ranch/ranch_mama --strip 4
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local pets = { { "staticat", 60 }, { "budling", 900 }, { "inklet", 40 }, { "cometkit", 25 } }
	local c, _, _, Ranch, plot =
		home({ pets = pets, jump = { "budling" }, fly = { "staticat" }, open = 2, mama = false })
	local function look(label, from, at, fov)
		s:Camera(plot * CFrame.lookAt(from, at), fov or 60)
		s:Step(0.1)
		s:Shot(label)
	end
	local HILL = Vector3.new(-36, 10, 36)
	look("asleep", Vector3.new(12, 9, 8), HILL)
	look("behind", Vector3.new(-62, 30, 74), HILL)
	c, _, _, Ranch, plot = home({ pets = pets, jump = { "budling" }, fly = { "staticat" }, open = 2 })
	c.character:PivotTo(plot * CFrame.new(-6, 3, 16))
	s:Avatar(plot * CFrame.new(-6, 0, 16) * CFrame.Angles(0, math.rad(60), 0))
	s:Step(1.5)
	look("one eye", Vector3.new(4, 7, 14), HILL)
	look("close", Vector3.new(-9, 9, -2), Vector3.new(-23, 14, 16), 60)
	local mama = Ranch:_parts().mama
	c.world:Run(function()
		mama:Tap()
	end)
	for _, wait in { 0.35, 0.6, 0.6, 0.6, 0.6, 0.45 } do
		s:Step(wait)
		s:Shot("leap")
	end
	s:Step(3)
	local up = mama.State
	look("home " .. up, Vector3.new(24, 16, 26), Vector3.new(-14, 8, 0), 75)
	s:Step(3)
	look("home " .. mama.State, Vector3.new(4, 14, 4), HILL, 75)
	s:Step(4)
	look("home " .. mama.State, Vector3.new(4, 9, 4), HILL, 75)
end
