-- The quiet aura, near, from the front, from above and from behind.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero.Floor = 0
	hero:Place(CFrame.Angles(0, math.pi - 0.3, 0))
	hero:Effect("aura/starstorm")
	hero:Pose("float")
	for i, one in
		{
			{ Vector3.new(0, 3.4, 13), "front" },
			{ Vector3.new(6, 9, 9), "above" },
			{ Vector3.new(3, 3, -12), "behind" },
		}
	do
		s:Camera(CFrame.lookAt(one[1], Vector3.new(0, 2.8, 0)), 40)
		for _ = 1, 40 + i * 3 do
			s:Step(1 / 30)
			hero:Step(1 / 30)
		end
		s:Shot(one[2])
	end
end
