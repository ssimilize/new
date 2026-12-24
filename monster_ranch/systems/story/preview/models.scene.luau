-- Models of the story that hang or grow somewhere, near and by themselves. python tools/shot.py story/models --strip 2 --size 960x540
return function(s)
	local w = require("../tests/Stage")()
	w.options.save = function(server, player)
		server:Call(player, "Story.Seen", { step = "mama" }) -- no film
	end
	s:Play(w.options)
	local Kit = s.Core.World.Kit
	local Thing = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Story.Minute.Thing)
	local O = Vector3.new(3000, 0, 3000) -- out of the land
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position = true, Vector3.new(900, 1, 900), O - Vector3.new(0, 0.5, 0)
	floor.Color, floor.Material = Color3.fromRGB(112, 204, 84), Enum.Material.SmoothPlastic
	floor.Parent = s.workspace
	local names = {
		"toon/undies",
		"toon/laundry",
		"plush/bed_bud",
		"jelly/bed_bud",
		"plush/bed_silver",
		"jelly/bed_silver",
	}
	for n = 1, 10 do
		table.insert(names, "plush/bed_" .. n)
		table.insert(names, "jelly/bed_" .. n)
	end
	Kit:Ready(names, 12)
	local things = {}
	local function put(name, x, y, z, turn, size)
		local thing = Thing.new(Kit, name, s.workspace, { shadow = true })
		thing:At(CFrame.new(O + Vector3.new(x, y, z)) * CFrame.Angles(0, math.rad(turn or 0), 0), size or 1)
		table.insert(things, thing)
	end
	local function shot(name, from, at, fov)
		s:Camera(CFrame.lookAt(O + from, O + at), fov)
		s:Step(0.4)
		s:Camera(CFrame.lookAt(O + from, O + at), fov)
		s:Shot(name)
		for _, thing in things do
			thing:Destroy()
		end
		table.clear(things)
	end
	put("toon/undies", 0, 84, 0)
	put("toon/laundry", 0, 84, 0)
	shot("underpants", Vector3.new(-40, 34, 150), Vector3.new(0, 52, 0), 48)
	put("toon/undies", 0, 84, 0)
	shot("from below", Vector3.new(-30, 6, 84), Vector3.new(0, 48, 0), 62)
	for n = 1, 4 do
		put("plush/bed_" .. n, (n - 2.5) * 30, 0, 0)
	end
	put("plush/bed_10", 0, 0, -46)
	put("plush/bed_silver", 15, 14, 0, 20)
	put("plush/bed_bud", 0, 0, 24)
	shot("plush", Vector3.new(-18, 42, 100), Vector3.new(0, 14, -6), 48)
	for n = 5, 8 do
		put("jelly/bed_" .. n, (n - 6.5) * 28, 0, 0)
	end
	put("jelly/bed_10", 0, 0, -42)
	put("jelly/bed_silver", 14, 13, 0, 20)
	put("jelly/bed_bud", 0, 0, 22)
	shot("jelly", Vector3.new(-18, 34, 86), Vector3.new(0, 11, -6), 48)
end
