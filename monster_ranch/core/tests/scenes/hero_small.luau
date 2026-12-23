-- As small as in the game: the storm hero near, and the same as somebody else sees her. Draw it with --size 256x256.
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
	for _, detail in { "own", "far" } do
		local hero = Hero.New({ look = Looks.storm, now = true, detail = detail, stage = s.Core.Stage })
		hero.Floor = 0
		hero:Place(CFrame.Angles(0, 0.35, 0))
		step(hero, 0.8)
		s:Camera(CFrame.lookAt(V(0, 3.6, -13), V(0, 3, 0)), 36)
		s:Step(1 / 30)
		s:Shot(detail)
		s:Camera(CFrame.lookAt(V(0, 8, -34), V(0, 3, 0)), 50)
		s:Step(1 / 30)
		s:Shot(detail .. " in the game")
		hero:Destroy()
	end
end
