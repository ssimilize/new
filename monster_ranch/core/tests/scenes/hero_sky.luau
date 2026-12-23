-- She in the hands of the flight (Hero.Flyer): seen from behind, laid down by who places her, leaning, falling, with an egg.
return function(s)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	s.Core.Stage.Light:Look("toon", 0)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local V = Vector3.new
	local flyer = Hero.Flyer({ look = Looks.storm, own = true, now = true, stage = s.Core.Stage })
	local at = V(0, 200, 0)
	local egg = Instance.new("Part")
	egg.Shape, egg.Size, egg.Color = Enum.PartType.Ball, V(2.6, 2.6, 2.6), Color3.fromRGB(255, 214, 92)
	egg.Anchored, egg.Transparency = true, 1
	egg.Parent = workspace
	local function run(name, seconds, up, vx, shot)
		flyer:Pose(name)
		for _ = 1, math.ceil(seconds * 30) do
			local way = if up then V(0, 0.55, -0.84).Unit else V(0, -0.82, -0.57).Unit
			at += way * (40 / 30)
			local frame = CFrame.lookAt(at, at + way)
			local lying = if up then CFrame.Angles(math.rad(-74), 0, 0) else CFrame.identity
			flyer:Pass(1 / 30)
			flyer:Wind(-way, vx, 0, frame.XVector, frame.YVector)
			flyer:Place(frame * lying * CFrame.new(0, -flyer.Doll.Height * 0.55, 0))
			s:Camera(CFrame.lookAt(at - way * 13 + V(0, 3.4, 0), at + way * 6), 55)
			s:Step(1 / 30)
		end
		s:Shot(shot)
	end
	run("fly", 1, true, 0, "fly")
	run("fly", 0.5, true, 34, "leans")
	run("fist", 0.6, true, 0, "fist")
	run("fall", 0.8, false, 0, "fall")
	egg.Transparency = 0
	flyer:Hold({
		Place = function(_, place)
			egg.CFrame = place
		end,
	})
	run("carry", 0.7, false, -20, "carry")
	run("open", 0.5, false, 0, "open")
end
