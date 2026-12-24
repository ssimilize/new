-- What Land makes for the hem and for Plush Hills, each beside a hero: python tools/shot.py systems/land/preview/parts.scene.luau --strip 2 --size 960x540
return function(s)
	local Kit = s.Core.World.Kit
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position = true, Vector3.new(900, 1, 900), Vector3.new(0, 299.5, 0)
	floor.Color, floor.Material = Color3.fromRGB(125, 181, 87), Enum.Material.SmoothPlastic
	floor.Parent = s.workspace
	local function show(name, eye, goal, rows)
		local down = {}
		for _, row in rows do
			table.insert(
				down,
				Kit:Put(row[1], CFrame.new(row[2], 300 + row[3], row[4]) * (row[5] or CFrame.identity), {
					scale = row[6] or 1,
					colour = row[7],
				})
			)
		end
		s:Camera(CFrame.lookAt(eye, goal), 50)
		s:Step(0.2)
		Kit:Ready(nil, 30)
		s:Step(0.1)
		s:Shot(name)
		for _, thing in down do
			Kit:Drop(thing)
		end
	end
	s:Avatar(CFrame.new(-10, 300, 60))
	show("needle", Vector3.new(-70, 316, 150), Vector3.new(-14, 338, 0), {
		{ "toon/fold_needle", 0, 33, 0 },
		{ "toon/fold_thread", 0, 33, 0, nil, nil, Color3.fromRGB(255, 111, 168) },
		{ "toon/fold_stitch", -50, 0, 20, nil, nil, Color3.fromRGB(104, 172, 246) },
	})
	show("desk", Vector3.new(-120, 352, 70), Vector3.new(0, 312, -8), {
		{ "toon/ink_ramp", -40, 0, 0, CFrame.Angles(0, math.pi / 2, 0) },
		{ "toon/ink_table", 40, 0, 0, CFrame.Angles(0, math.pi / 2, 0) },
	})
	show("duck", Vector3.new(15, 312, 34), Vector3.new(0, 306, 0), {
		{ "toon/duck", 0, 1, 0, CFrame.Angles(0, 0.5, 0), 2.6 },
		{ "toon/lily", 13, 0.4, 8, CFrame.Angles(0, 1, 0), 2.6 },
		{ "toon/lily", -14, 0.4, 2, CFrame.Angles(0, -1, 0), 3.4 },
		{ "toon/duck", 11, 1, -9, CFrame.Angles(0, -0.8, 0), 1 },
	})
	show("pond", Vector3.new(-14, 326, 58), Vector3.new(4, 303, 4), {
		{ "plush/button_pond", 0, 0, 0 },
		{ "plush/rope", 34, 7, 0, CFrame.Angles(0, math.pi / 2, 0), 1.4 },
		{ "plush/rope_end", 34, 7, 0, CFrame.Angles(0, 0, -1.2), 1.4 },
	})
	show("cords", Vector3.new(0, 306, 26), Vector3.new(0, 304, 0), {
		{ "plush/cord_thread", -9, 12, 0, CFrame.Angles(math.pi / 2, 0, 0), 0.25 },
		{ "plush/cord_ring", -9, 3.6, 0, nil, 0.7 },
		{ "plush/cord_lace", -3, 12, 0, CFrame.Angles(math.pi / 2, 0, 0), 0.25 },
		{ "plush/cord_ring", -3, 3.6, 0, nil, 0.9 },
		{ "plush/rope", 4, 12, 0, CFrame.Angles(math.pi / 2, 0, 0), 0.25 },
		{ "plush/rope_end", 4, 3.6, 0, nil, 0.45 },
	})
	show("sheet", Vector3.new(-30, 312, 80), Vector3.new(0, 314, 0), {
		{ "toon/bedsheet", 0, 0, 0 },
		{ "toon/scarecrow", 4, 0, 12, nil, 3 },
	})
end
