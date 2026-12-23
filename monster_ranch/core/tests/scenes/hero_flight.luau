-- One flight: ready, up, through the air with the arms ahead, a dive, the landing on one knee.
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
	local hero = Hero.New({ look = Looks.storm, now = true, own = true, stage = s.Core.Stage })
	local time, was = 0, V(0, 0, 0)
	local function to(goal, pose, seconds, face, turn)
		hero:Pose(pose)
		if face then
			hero:Face(face, seconds)
		end
		local from, steps = was, math.ceil(seconds * 30)
		for i = 1, steps do
			local u = i / steps
			local at = from:Lerp(goal, u * u * (3 - 2 * u))
			time += 1 / 30
			hero:Place(CFrame.new(at) * CFrame.Angles(0, turn or -math.pi / 2, 0))
			s:Camera(CFrame.lookAt(at + V(2, 3.2, -14), at + V(0, 2.9, 0)), 42)
			s:Step(1 / 30)
			hero:Step(1 / 30)
		end
		was = goal
	end
	to(V(0, 0, 0), "ready", 0.7)
	s:Shot("ready")
	to(V(4, 30, 0), "brace", 0.5, "surprised")
	s:Shot("up")
	to(V(24, 48, 0), "fly", 0.8, "determined")
	s:Shot("fly")
	to(V(50, 54, 0), "fly", 0.8)
	s:Shot("glide")
	to(V(66, 30, 0), "dive", 0.6)
	s:Shot("dive")
	to(V(70, 0, 0), "land", 0.5)
	s:Shot("land")
end
