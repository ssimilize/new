-- The same hero at three heights, with her aura: nothing may come loose, and nothing may be as large as before.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local V = Vector3.new
	local heroes = {}
	for i, k in { 1, 0.5, 0.25 } do
		local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
		hero.Floor = 0
		hero:Size(k)
		hero:Place(CFrame.new(({ -3, 1.6, 4.2 })[i], 0, 0) * CFrame.Angles(0, 0.35, 0))
		hero:Effect("aura/starstorm")
		heroes[i] = hero
	end
	local function run(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			s:Step(1 / 30)
			for _, hero in heroes do
				hero:Step(1 / 30)
			end
		end
	end
	run(1)
	s:Camera(CFrame.lookAt(V(0, 3.4, -13), V(0, 2.4, 0)), 44)
	run(0.1)
	s:Shot("three")
	s:Camera(CFrame.lookAt(V(4.2, 1, -3.2), V(4.2, 0.72, 0)), 44)
	for _, hero in heroes do
		hero:Pose("run")
	end
	run(0.4)
	s:Shot("small, near, running")
end
