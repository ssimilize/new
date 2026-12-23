-- One hero, the sun in one place, she turns: she has to look alike whichever way she stands to the light, from in front and
-- from behind, from low and from where the camera of the game sits. SCENE of design/HERO.md, section 2.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero.Floor = 0
	for _, row in { { "front", 180, 8 }, { "back", 0, 28 }, { "low", 60, 3 } } do
		for turn = 0, 270, 90 do
			hero:Place(CFrame.Angles(0, math.rad(turn), 0))
			for _ = 1, 24 do
				s:Step(1 / 30)
				hero:Step(1 / 30)
			end
			local a, up = math.rad(turn + row[2] + 28), math.rad(row[3])
			local at = Vector3.new(0, 3.1, 0)
			local way = Vector3.new(math.sin(a) * math.cos(up), math.sin(up), math.cos(a) * math.cos(up))
			s:Camera(CFrame.lookAt(at + way * 11, at), 36)
			s:Step(1 / 30)
			s:Shot(row[1] .. " " .. turn)
		end
	end
	hero:Destroy()
end
