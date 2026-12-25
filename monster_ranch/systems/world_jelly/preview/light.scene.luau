-- Light through the land's jelly: a gummy bear, the whale, Medusa's face, the bay and a cup from the floor, by day and by night.
-- python tools/shot.py world_jelly/light --strip 2 --size 568x320
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Air = require(replicated.Systems.Land.Air)
	local Stage, Kit = s.Core.Stage, s.Core.World.Kit
	local ok, Hues = pcall(function()
		return require(replicated.Systems.WorldJelly.Hues)
	end)
	local V = Vector3.new
	Stage.World("jelly", 0)
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position = true, V(1600, 1, 1600), V(0, 299.5, 0)
	floor.Color, floor.Material = Color3.fromRGB(53, 221, 194), Enum.Material.SmoothPlastic
	floor.Parent = s.workspace
	local hour = 11
	Stage.Light:Hours(function(base)
		return Air.light(base, hour)
	end)
	local function put(row)
		local at = CFrame.new(row[2], 300 + row[3], row[4]) * CFrame.Angles(0, math.rad(row[5] or 0), 0)
		if row[7] then -- drawn standing, lies
			at *= CFrame.Angles(math.rad(row[7]), 0, 0)
		end
		local colour = if ok then Hues.of(row[1], row[2], row[4]) else nil
		return Kit:Put(row[1], at, { scale = row[6] or 1, colour = colour })
	end
	local whale = {
		{ "jelly/whale", 0, 52, 0 },
		{ "jelly/whale_lid", 0, 88, -96 },
		{ "jelly/whale_fin", 60, 32, 10 },
		{ "jelly/whale_fin", -60, 32, 10, 180 },
		{ "jelly/calf", 104, 14, 96, -20, 0.55 },
		{ "jelly/calf", 82, 10, 122, -34, 0.4 },
	}
	local pictures = {
		{
			"bears",
			V(6, 26, 74),
			V(0, 14, 0),
			{
				{ "jelly/bear_glad", -34, 15, 0, 14, 0.5 },
				{ "jelly/bear_glad", 0, 15, -6, 0, 0.5 },
				{ "jelly/bear", 34, 15, 0, -14, 0.5 },
				{ "jelly/gummy", 14, 5.6, 34, -10, 0.2 },
				{ "jelly/gum", -18, 4.5, 30, 0, 0.24 },
				{ "jelly/cherry", 24, 3.2, 40, 0, 0.7 },
			},
		},
		{ "whale", V(150, 70, 250), V(4, 46, 10), whale },
		{
			"the face",
			V(0, 120, 215),
			V(0, 12, 40),
			{ { "jelly/bell", 0, 12, 0, 0, 1, -90 }, { "jelly/gum", 0, 14, 116, 0, 0.7 } },
		},
		{
			"cups",
			V(2, 15, 30),
			V(1, 6, 0),
			{
				{ "jelly/old_cup", -8, 0, 0, 20 },
				{ "jelly/old_cup_lies", 11, 0, 2, -30 },
				{ "jelly/medusa", 26, 12, -30, 0, 0.9 },
				{ "jelly/octo", -30, 14, -44, 20, 0.36 },
			},
		},
		{
			"the bay",
			V(-60, 42, 120),
			V(4, 4, 0),
			{
				{ "jelly/bay_bed", 0, 0, 0, 0, 0.5 },
				{ "jelly/bay_water", 0, 1.4, 0, 0, 3 },
				{ "jelly/bay_foam", 0, 1.4, 0, 0, 3 },
				{ "jelly/foam_puff", 34, 1, 48, 0, 1 },
				{ "jelly/foam_puff", 20, 1, 55, 60, 0.8 },
				{ "jelly/foam_puff", 48, 1, 36, 140, 0.8 },
				{ "jelly/bay_finds", 0, 0, 0, 0, 0.5 },
				{ "jelly/calf", 20, 10, 6, -30, 0.5 },
				{ "jelly/pudding", -62, 19, -60, 20, 0.6 },
			},
		},
	}
	for _, row in pictures do
		local names, made = {}, {}
		for _, thing in row[4] do
			if Kit:Has(thing[1]) then -- the bay belongs to system story and changes
				table.insert(names, thing[1])
				table.insert(made, put(thing))
			end
		end
		Kit:Ready(names, 60)
		for _, at in { 11, 22 } do
			hour = at
			local up = V(0, 300, 0)
			s:Camera(CFrame.lookAt(row[2] + up, row[3] + up), 55)
			if Kit.Lit then -- the hearts of the deep jelly, all at once
				Kit:Lit(Air.dark(at), true)
			end
			s:Step(0.6)
			s:Shot(row[1] .. (if at == 11 then ", day" else ", night"))
		end
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
end
