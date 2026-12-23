--# selene: allow(unused_variable)
-- The first picture: what a new player sees, and the plot from the gate and from above, morning and evening.
return function(s)
	local Sky = s.Content.Sky
	local plot = Sky.plot(1)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local c, h, player, Ranch =
		home({ pets = { { "staticat", 21 } }, jump = { "staticat" }, hours = 0.2, cover = true, wait = 1.2 })
	s:Avatar(plot * CFrame.new(47, 0.1, 10) * CFrame.Angles(0, math.rad(41.7), 0))
	local function look(label, view, fov)
		s:Camera(view, fov or 65)
		s:Step(0.6)
		s:Shot(label)
	end
	local function round(when)
		look("first look " .. when, Ranch.View(plot), 70)
		look("from the gate " .. when, plot * CFrame.lookAt(Vector3.new(5, 15, -96), Vector3.new(0, 8, -40)))
		look("from above " .. when, plot * CFrame.lookAt(Vector3.new(70, 62, 76), Vector3.new(-4, 0, -4)))
	end
	if s.size.X < 700 then
		look("first look", Ranch.View(plot), 70)
		s:Avatar(plot * CFrame.new(20, 0.1, -40))
		c.character:PivotTo(plot * CFrame.new(20, 3, -40))
		look("at the seesaw", plot * CFrame.lookAt(Vector3.new(30, 9, -22), Vector3.new(16, 5, -50)))
		return
	end
	Ranch:_parts().air:Hour("day")
	s:Step(1)
	round("day")
	Ranch:_parts().air:Hour("evening")
	s:Step(3)
	round("evening")
end
