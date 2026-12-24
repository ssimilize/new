-- Somebody else, near and in the crowd: painted clothes on the left, only colours in the corners on the right. Three looks, from as
-- near as nobody of the crowd ever is, and from where they are.
-- python tools/shot.py hero/crowd --strip 2 --size 1136x640
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Look = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Look)
	s.Core.Stage.Light:Look("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(400, 2, 400), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	for i = 1, 3 do
		for n, detail in { "far", "crowd" } do
			local hero = Hero.New({
				look = Look.dress(Look.born(1000 + i * 37)),
				detail = detail,
				now = true,
				stage = s.Core.Stage,
			})
			hero.Floor = 0
			hero:Place(CFrame.new(-((i - 2) * 6.4 + n * 2.9 - 4.35), 0, 0) * CFrame.Angles(0, 0.4, 0))
			hero:Pose("stand")
			for _ = 1, 20 do
				hero:Step(1 / 30)
			end
		end
	end
	for _, far in { 17, 48 } do
		s:Camera(CFrame.lookAt(Vector3.new(0, 4, -far), Vector3.new(0, 2.6, 0)), 50)
		s:Step(1 / 60)
		s:Shot(far .. " studs")
	end
end
