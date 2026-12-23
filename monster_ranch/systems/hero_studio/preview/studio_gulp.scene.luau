-- The wardrobe by itself, with somebody on its tongue.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toon", 0)
	local UP = CFrame.new(0, 400, 0)
	local things = {
		{ "stage", "toon/studio_stage", CFrame.new() },
		{ "body", "toon/gulp_body", CFrame.new(0, 0, -5) },
		{ "eaten", "toon/gulp_eaten", CFrame.new(0, 0, -5) },
		{ "top", "toon/gulp_top", CFrame.new(0, 9, -7.2) * CFrame.Angles(math.rad(-9), 0, 0) },
		{ "door", "toon/gulp_door2", CFrame.new(4.6, 5.4, -2.6) * CFrame.Angles(0, math.rad(55), 0) },
		{ "door2", "toon/gulp_door", CFrame.new(-4.6, 5.4, -2.6) * CFrame.Angles(0, math.rad(-55), 0) },
		{ "eye", "toon/gulp_eye", CFrame.new(-1.75, 12.1, -4.4) },
		{ "eye2", "toon/gulp_eye", CFrame.new(1.75, 12.1, -4.4) * CFrame.Angles(0.2, 0.2, 0) },
		{ "lid", "toon/gulp_lid", CFrame.new(-1.75, 12.1, -4.4) * CFrame.Angles(math.rad(-40), 0, 0.2) },
		{ "lid2", "toon/gulp_lid", CFrame.new(1.75, 12.1, -4.4) * CFrame.Angles(math.rad(-50), 0, -0.2) },
		{ "tongue", "toon/gulp_tongue", CFrame.new(0, 0, -5) },
	}
	local names = {}
	for _, thing in things do
		table.insert(names, thing[2])
		Kit:Put(thing[2], UP * thing[3], { parent = workspace })
	end
	Kit:Ready(names, 20)
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero.Floor = 400.4
	hero:Place(UP * CFrame.new(0, 0.5, 4) * CFrame.Angles(0, math.pi, 0))
	for _ = 1, 20 do
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
	s:Camera(UP * CFrame.lookAt(Vector3.new(2, 6, 26), Vector3.new(0, 5.6, 0)), 40)
	s:Step(0.1)
	s:Shot("front")
	s:Camera(UP * CFrame.lookAt(Vector3.new(16, 8, 18), Vector3.new(0, 5, -2)), 45)
	s:Step(0.1)
	s:Shot("side")
end
