-- The hero beside the approved thunder cat, in the light of the first world: is she the poorer one?
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local cat = s.Core.Critters.New({
		line = "staticat",
		form = 2,
		size = 5.4,
		still = true,
		detail = "full",
		outfit = { scarf = true, hat = "crown" },
	})
	cat:Place(CFrame.new(-3.1, 0, 0) * CFrame.Angles(0, math.pi + 0.35, 0))
	local hero = Hero.New({ look = Looks.storm, now = true, own = true })
	hero.Floor = 0
	hero:Place(CFrame.new(3, 0, 0) * CFrame.Angles(0, math.pi - 0.4, 0))
	for _ = 1, 40 do
		hero:Step(1 / 30)
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.4, 15), Vector3.new(0, 2.9, 0)), 32)
	s:Step(1)
	s:Shot("beside")
	hero:Pose("float")
	hero:Place(CFrame.new(3, 0, 0) * CFrame.Angles(0, 0.5, 0))
	cat:Place(CFrame.new(-3.1, 0, 0) * CFrame.Angles(0, -0.4, 0))
	for _ = 1, 40 do
		hero:Step(1 / 30)
	end
	s:Step(0.05)
	s:Shot("behind")
end
