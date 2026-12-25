-- The things of kites by themselves, no land: quick.  python tools/shot.py kites/kites_kit --size 1136x640
return function(s)
	local c = s:Play({ systems = {}, clients = {} })
	local Kit = s.Core.World.Kit
	local UP = CFrame.new(0, 400, 0)
	c.kernel.Core.UI.Hud:Mode("off")
	local names = {}
	for _, name in Kit:Names() do
		if string.find(name, "^kites/") then
			table.insert(names, name)
		end
	end
	Kit:Ready(names, 60)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(500, 1, 500)
	ground.CFrame = UP * CFrame.new(0, -0.5, 0)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace
	local function put(name, x, y, z, scale, colour)
		return Kit:Put("kites/" .. name, UP * CFrame.new(x, y, z), { scale = scale or 1, colour = colour })
	end
	local function shot(name, eye, at, wide)
		s:Camera(UP * c.globals.CFrame.lookAt(eye, at), wide)
		s:Step(0.3)
		s:Shot(name)
	end
	for n, name in { "letter", "letter_pink", "sock_red", "sock_blue", "shirt", "pants", "towel" } do
		put(name, (n - 4) * 5.6, 9, 0)
	end
	for n, name in { "hat_paper", "hat_party", "hat_top", "hat_straw", "hat_bobble" } do
		put(name, (n - 3.6) * 5.6, 4.2, 0)
	end
	put("sheep", 13, 2.6, 0)
	put("clip", 18, 3, 0)
	put("knot", 19.5, 2, 0, 1, Color3.fromRGB(255, 120, 150))
	shot("things", Vector3.new(0, 6, 30), Vector3.new(0, 4.6, 0), 44)
	put("reel", -10, 0, 60)
	put("reel_plush", -3, 0, 60)
	put("heap", 8, 0, 54)
	put("heap_plush", 24, 0, 54)
	put("post", -18, 0, 54)
	put("post_plush", -25, 0, 54)
	put("straw", 2, 0, 66)
	shot("hill", Vector3.new(0, 14, 92), Vector3.new(0, 5.5, 56), 52)
	put("far_star", -30, 30, -120)
	put("far_fish", 0, 30, -120)
	put("far_cloud", 30, 30, -120)
	shot("far", Vector3.new(0, 22, -40), Vector3.new(0, 28, -120), 56)
end
