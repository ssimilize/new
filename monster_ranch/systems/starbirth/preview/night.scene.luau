-- All 36 constellations over one ranch, by night and by day, and the star egg close by.
return function(s)
	local Night = s.c:require(s.game:GetService("ReplicatedStorage").Systems.Starbirth.Night)
	local Kit = s.Core.World.Kit
	local plot = s.Packages and s.Content.Sky.plot(1)
	local lines = s.Content.Lines.List
	local names = {}
	for slot, line in lines do
		table.insert(names, "birth/" .. line.id)
	end
	Kit:Ready(names, 40)
	for slot, line in lines do
		Kit:Put("birth/" .. line.id, plot * Night.at(slot), { shadow = false })
	end
	Kit:Ready({ "birth/egg", "birth/egg_top", "birth/egg_cup", "birth/spark" }, 20)
	local lookAt = s.c.globals.CFrame.lookAt
	local function look(turn, up, fov)
		local eye = plot * CFrame.new(0, 7, 20)
		s:Camera(
			CFrame.new(eye.Position)
				* plot.Rotation
				* CFrame.Angles(0, math.rad(turn), 0)
				* CFrame.Angles(math.rad(up), 0, 0),
			fov or 70
		)
	end
	local night = s.Core.Stage.Light:Push("birth", nil, 0)
	s:Step(1)
	look(0, 26)
	s:Shot("night, over the tower")
	look(60, 34)
	s:Shot("night, left")
	look(180, 60)
	s:Shot("night, behind")
	night:Release(0)
	s:Step(1)
	look(0, 26)
	s:Shot("day")
	Kit:Put("birth/egg", CFrame.new(0, 4000, 0) * CFrame.Angles(0, 0.4, 0), {})
	Kit:Put("birth/egg_cup", CFrame.new(5, 4000, 0) * CFrame.Angles(0.3, 0.4, 0), {})
	Kit:Put("birth/egg_top", CFrame.new(9, 4000, 0) * CFrame.Angles(0.3, 0.4, 0.5), {})
	s:Camera(lookAt(Vector3.new(4.5, 4002, 13), Vector3.new(4.5, 4000, 0)), 50)
	s:Step(0.5)
	s:Shot("egg")
end
