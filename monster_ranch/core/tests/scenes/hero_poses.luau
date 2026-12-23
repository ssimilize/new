-- Twelve poses in the real light.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local function step(hero, seconds)
		for _ = 1, math.ceil(seconds * 30) do
			s:Step(1 / 30)
			hero:Step(1 / 30)
		end
	end
	local V = Vector3.new
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero.Floor = 0
	hero:Place(CFrame.new())
	s:Camera(CFrame.lookAt(V(5.5, 3.8, -13), V(0, 3.1, 0)), 38)
	for _, name in
		{ "stand", "run", "hop", "fly", "dive", "carry", "land", "cheer", "power", "star", "wave", "sit" }
	do
		hero:Pose(name)
		hero:Wind(if name == "fly" or name == "dive" then V(0, 0, 24) else nil)
		step(hero, 1.35)
		s:Shot(name)
	end
end
