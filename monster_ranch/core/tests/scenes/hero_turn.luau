-- The hero from all sides: front, three-quarter, side, back, from below. SCENE of the first look and the second.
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
	for _, name in { "storm", "fall" } do
		local hero = Hero.New({ look = Looks[name], now = true, own = true, stage = s.Core.Stage })
		hero.Floor = 0
		hero:Place(CFrame.new())
		step(hero, 1)
		for _, one in
			{
				{ "front", V(0, 3.2, -12.5) },
				{ "three-quarter", V(8, 3.6, -9.6) },
				{ "side", V(12.5, 3.2, 0) },
				{ "back", V(-3, 3.6, 12.2) },
				{ "below", V(3.4, 0.3, -8.6) },
			}
		do
			s:Camera(
				CFrame.lookAt(one[2], V(0, if one[1] == "below" then 3.3 else 3, 0)),
				if one[1] == "below" then 46 else 34
			)
			s:Step(1 / 30)
			s:Shot(name .. " " .. one[1])
		end
		hero:Destroy()
	end
end
