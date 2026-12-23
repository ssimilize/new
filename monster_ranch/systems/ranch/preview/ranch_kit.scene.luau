-- The odd things and what grows, side by side, with a player for size. python tools/shot.py ranch/ranch_kit
return function(s)
	local Kit = s.Core.World.Kit
	local names = {
		"toon/gnome",
		"toon/carrot",
		"toon/scarecrow",
		"toon/sprinkler",
		"toon/drizzle",
		"toon/flutter",
		"toon/lantern",
		"toon/lantern_light",
		"toon/duck",
		"toon/mole",
		"toon/snail",
		"toon/sunflower",
		"toon/bunting",
		"toon/treehouse",
		"toon/monument",
		"toon/rainbow",
		"toon/gate",
	}
	Kit:Ready(names, 60)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Color = true, Vector3.new(160, 1, 120), Color3.fromRGB(125, 220, 90)
	ground.CFrame = CFrame.new(0, -0.5, 0)
	ground.Parent = workspace
	local lift = {
		["toon/carrot"] = 13,
		["toon/drizzle"] = 3,
		["toon/flutter"] = 2,
		["toon/lantern_light"] = 1,
		["toon/bunting"] = 6,
	}
	for index, name in names do
		local x, z = -30 + (index - 1) % 6 * 11, 8 + (index - 1) // 6 * 9
		if index > 12 then
			x, z = -48 + (index - 13) * 24, -14
		end
		Kit:Put(name, CFrame.new(x, lift[name] or 0.1, z), {})
	end
	s:Avatar(CFrame.new(-36, 0, 12))
	s:Step(0.3)
	s:Camera(CFrame.lookAt(Vector3.new(0, 20, 58), Vector3.new(0, 5, 0)), 55)
	s:Step(0.2)
	s:Shot("all")
end
