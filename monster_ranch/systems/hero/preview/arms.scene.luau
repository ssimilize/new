-- Minute one in her arms: she sits in the grass, the kitten on her knees and in both her hands; it sniffs, sneezes, and she laughs.
-- python tools/shot.py hero/arms --strip 4 --size 568x320
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	s.Core.Stage.Light:Look("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(400, 2, 400), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	hero.Floor = 0
	hero:Place(CFrame.Angles(0, 0.5, 0))
	hero:Pose("sit")
	local kitten = s.Core.Critters.New({ line = "staticat", form = 1, size = 2, own = true, still = true })
	local function run(seconds: number)
		for _ = 1, math.ceil(seconds * 30) do
			hero:Step(1 / 30)
			local at = hero:Cradle()
			if at then
				kitten:Place(at)
			end
			s:Step(1 / 30)
		end
	end
	hero:Do("hold", { critter = kitten })
	kitten:Place(hero:Feet())
	run(6)
	s:Camera(CFrame.lookAt(Vector3.new(0.6, 3.1, -8.5), Vector3.new(0, 2.1, 0)), 42)
	run(0.1)
	s:Shot("she holds it")
	hero:Do("holdsneeze", { critter = kitten })
	run(0.2)
	kitten:Do("sneeze", { seconds = 0.9 })
	run(0.5)
	s:Shot("it sneezes")
	run(0.6)
	s:Shot("and she")
	run(1.6)
	hero:Do("holdcheek", { critter = kitten })
	run(0.8)
	s:Shot("cheek to cheek")
end
