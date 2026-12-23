-- The awakening from the first breath to the quiet aura.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero.Floor = 0
	hero:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.6, 15), Vector3.new(0, 3.2, 0)), 40)
	s:Step(0.3)
	local show = hero:Awaken("awakening/starstorm", { film = true, say = "STARSTORM" })
	local time = 0
	for _, at in { 0.35, 0.95, 2.6, 3.6, 4.5, 5.1, 6.1, 7.5 } do
		while time < at do
			s:Step(1 / 30)
			hero:Step(1 / 30)
			time += 1 / 30
		end
		s:Shot(string.format("%.1f", at))
	end
	assert(show, "the awakening did not begin")
end
