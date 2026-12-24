-- Baron Most as he is built: himself large, then on his vacuum with hose and bag, from the front and from the side.
return function(s)
	local w = require("../tests/Stage")()
	w.options.save = function(server, player)
		server:Call(player, "Story.Seen", { step = "mama" }) -- no film, only he
	end
	s:Play(w.options)
	local Kit = s.Core.World.Kit
	local Cast = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Story.Minute.Most)
	local O = Vector3.new(3000, 0, 3000) -- out of the land
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position = true, Vector3.new(900, 1, 900), O - Vector3.new(0, 0.5, 0)
	floor.Color, floor.Material = Color3.fromRGB(112, 204, 84), Enum.Material.SmoothPlastic
	floor.Parent = s.workspace
	Kit:Ready(Cast.THINGS, 8)
	local most = Cast.new(s.Core, s.workspace)
	most:Place(CFrame.new(O) * CFrame.Angles(0, math.rad(180), 0))
	most:Aim(O + Vector3.new(-6, 30, 60))
	s:Avatar(CFrame.new(O + Vector3.new(-30, 0, 14)))
	local function step(seconds)
		for _ = 1, math.floor(seconds * 30) do
			most:Step(1 / 30)
			s:Step(1 / 30, 1 / 30)
		end
	end
	local function look(from, at, fov)
		s:Camera(CFrame.lookAt(O + from, O + at), fov)
	end
	look(Vector3.new(-14, 34, 26), Vector3.new(0, 28.5, 0), 34)
	step(0.5)
	look(Vector3.new(-14, 34, 26), Vector3.new(0, 28.5, 0), 34)
	s:Shot("himself")
	look(Vector3.new(-44, 26, 74), Vector3.new(0, 20, 0), 46)
	step(0.3)
	look(Vector3.new(-44, 26, 74), Vector3.new(0, 20, 0), 46)
	s:Shot("arrives")
	most:Fill(0.6)
	most:Mood("greedy")
	step(0.8)
	look(Vector3.new(-44, 26, 74), Vector3.new(0, 20, 0), 46)
	s:Shot("has the mill")
	most:Fill(1)
	most:Mood("laugh")
	step(0.8)
	look(Vector3.new(95, 30, 60), Vector3.new(0, 30, 0), 50)
	s:Shot("has her")
end
