-- The whole hero in the light of the game: four sides, then poses. The proof beside the quick view of systems/hero/tools.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local looks = game:GetService("ReplicatedStorage").Systems.Hero.Looks
	local storm = require(looks).storm
	local heroes = {}
	for i, turn in { 180, 140, 90, 0 } do
		heroes[i] = Hero.New({ look = storm, now = true })
		heroes[i]:Place(CFrame.new((i - 1) * 7.6, 0, 0) * CFrame.Angles(0, math.rad(turn), 0))
	end
	print("triangles", heroes[1].Triangles)
	local function run(seconds)
		for _ = 1, math.ceil(seconds * 30) do
			for _, hero in heroes do
				hero:Step(1 / 30)
			end
		end
	end
	run(0.5)
	s:Camera(CFrame.lookAt(Vector3.new(11.4, 3.6, 24), Vector3.new(11.4, 2.8, 0)), 28)
	s:Step(0.05)
	s:Shot("stand")
	for i, name in { "fly", "cheer", "land", "power" } do
		heroes[i]:Pose(name)
		heroes[i]:Place(CFrame.new((i - 1) * 7.6, 0, 0) * CFrame.Angles(0, math.rad(150), 0))
	end
	run(1.3)
	s:Step(0.05)
	s:Shot("poses")
	for i, hero in heroes do
		hero:Pose("stand")
		hero:Place(
			CFrame.new((i - 1) * 7.6, 0, 0) * CFrame.Angles(0, math.rad(({ 180, 150, 150, 200 })[i]), 0)
		)
	end
	run(1)
	s:Camera(CFrame.lookAt(Vector3.new(0, 4.6, 9), Vector3.new(0, 4.1, 0)), 32)
	s:Step(0.05)
	s:Shot("head")
end
