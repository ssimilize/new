-- The things of nests, one by one: the plain egg, its cloth, boots, the nine fillings.  python tools/shot.py nests_kit --strip 2 --size 1136x640
return function(s)
	local c = s:Play({ systems = {}, clients = {} })
	local Kit = s.Core.World.Kit
	local look = c.globals.CFrame.lookAt
	local UP = CFrame.new(0, 400, 0)
	c.kernel.Core.UI.Hud:Mode("off")
	local names = { "toon/cradle", "toon/egg", "toon/egg_cup", "jelly/egg_cup" }
	for _, name in Kit:Names() do
		if string.find(name, "^nest/") then
			table.insert(names, name)
		end
	end
	Kit:Ready(names, 60)
	local ground = c.Instance.new("Part")
	ground.Anchored = true
	ground.Size = Vector3.new(80, 1, 160)
	ground.CFrame = UP * CFrame.new(0, -0.5, 0)
	ground.Color = Color3.fromRGB(116, 219, 76)
	ground.Material = Enum.Material.Grass
	ground.Parent = s.workspace
	local function put(name, x, y, z, turn, more)
		return Kit:Put(name, UP * CFrame.new(x, y, z) * CFrame.Angles(0, turn or 0, 0), more or {})
	end
	local family = Color3.fromRGB(94, 196, 92)
	for index, x in { -7.5, -2.5 } do
		put("nest/egg", x, 2, 0, index - 1)
		put("nest/marks", x, 2, 0, index - 1, { colour = family })
	end
	put("nest/sling", -2.5, 2, 0, 1)
	put("nest/egg", 2.5, 2.9, 0)
	put("nest/marks", 2.5, 2.9, 0, 0, { colour = Color3.fromRGB(255, 190, 60) })
	put("nest/hole", 2.5, 3.32, 1.47)
	put("nest/pupil", 2.6, 3.36, 1.6)
	for _, side in { -1, 1 } do
		put("nest/boot", 2.5 + side * 0.62, 0.8, 0)
	end
	put("nest/print", 5.4, 0.05, 1)
	put("nest/straps", 7.4, 1.6, 0, 0.7, { scale = 2 })
	s:Camera(UP * look(Vector3.new(0, 5.5, 14), Vector3.new(0, 1.9, 0)), 46)
	s:Step(0.3)
	s:Shot("egg")
	for index, land in { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
		local x, z = ((index - 1) % 5 - 2) * 7, 30 + (index - 1) // 5 * 9
		put("toon/cradle", x, 0, z)
		put("nest/skirt", x, 0, z)
		put("nest/fill_" .. land, x, 0, z)
		put("nest/basket_" .. land, x + 2.2, 0, z + 3.6)
	end
	put("nest/egg", 14, 0.62 + 2 * 0.84, 39, 0, { scale = 0.84 })
	s:Camera(UP * look(Vector3.new(0, 18, 56), Vector3.new(0, 0.5, 35)), 42)
	s:Step(0.3)
	s:Shot("fills")
end
