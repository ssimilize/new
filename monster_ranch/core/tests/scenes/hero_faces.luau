-- All looks of the face, close.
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
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero.Floor = 0
	hero:Place(CFrame.new())
	step(hero, 0.6)
	s:Camera(CFrame.lookAt(Vector3.new(1.3, 4.35, -6), Vector3.new(0, 4.3, 0)), 34)
	for _, name in
		{ "neutral", "happy", "joy", "determined", "surprised", "wink", "sad", "sleepy", "power", "blink" }
	do
		hero:Face(name, 9)
		step(hero, 0.3)
		s:Shot(name)
	end
end
