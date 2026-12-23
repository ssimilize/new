-- The nine looks and three of the Deep Sky over the same small still life: matt, shiny, glass, light, big and far things.
return function(s)
	local Stage = s.Core.Stage
	local Worlds = s.Content.Worlds
	local folder = Instance.new("Folder")
	folder.Parent = s.workspace

	local function part(shape: string, size: Vector3, at: Vector3, colour: Color3, material: string?)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType[shape]
		p.Size, p.Position, p.Color = size, at, colour
		p.Material = Enum.Material[material or "SmoothPlastic"]
		p.Anchored = true
		p.Parent = folder
		return p
	end

	local function still(world)
		folder:ClearAllChildren()
		local c = world.colours
		s.workspace.Ground.Color = c.base
		s.workspace.Ground.Material = Enum.Material.SmoothPlastic
		part("Block", Vector3.new(4, 4, 4), Vector3.new(-6, 2, -3), c.second)
		part("Ball", Vector3.new(4, 4, 4), Vector3.new(-1.4, 2, 0), c.accent)
		part("Ball", Vector3.new(2.4, 2.4, 2.4), Vector3.new(2, 1.2, 3), c.third, "Foil")
		part("Ball", Vector3.new(1.3, 1.3, 1.3), Vector3.new(-4, 0.65, 3.4), c.accent, "Neon")
		local glass = part("Ball", Vector3.new(3, 3, 3), Vector3.new(4.6, 1.5, -2), c.second)
		glass.Transparency = 0.4
		-- A giant behind the fence, a tower far away.
		part("Ball", Vector3.new(34, 30, 34), Vector3.new(38, 9, -80), c.third)
		part("Ball", Vector3.new(3, 4, 2), Vector3.new(31, 16, -65), c.ink)
		part("Ball", Vector3.new(3, 4, 2), Vector3.new(43, 16, -65), c.ink)
		part("Cylinder", Vector3.new(420, 60, 60), Vector3.new(-90, 210, -240), c.second).CFrame = CFrame.new(
			-90,
			210,
			-240
		) * CFrame.Angles(0, 0, math.pi / 2)
		for index = -4, 4 do
			part("Block", Vector3.new(0.6, 3, 0.6), Vector3.new(index * 5, 1.5, -20), c.third)
		end
		part("Block", Vector3.new(44, 0.6, 0.4), Vector3.new(0, 2.2, -20), c.third)
	end
	s:Avatar(CFrame.new(8, 0, 2) * CFrame.Angles(0, math.rad(160), 0))
	s:Camera(CFrame.lookAt(Vector3.new(1, 4.2, 17), Vector3.new(0.5, 4.6, -6)), 62)

	local function shot(look: any, world: any, label: string)
		still(world)
		Stage.Light:Look(look, 0)
		s:Step(0.1)
		s:Shot(label)
	end
	for _, world in Worlds.List do
		shot(world.id, world, world.id)
	end
	for _, pick in { { "toon", 1 }, { "clay", 3 }, { "film", 6 } } do
		shot(Stage.Light.deep(pick[1], pick[2]), Worlds.ById[pick[1]], "deep " .. pick[1] .. " " .. pick[2])
	end
end
