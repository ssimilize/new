-- Who is at the feast.
-- python tools/shot.py world_shrine/folk --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("shrine", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			if row[8] then
				cframe = CFrame.new(0, 300, 0) * row[8]
			end
			names[index] = "shrine/" .. row[1]
			made[index] = Kit:Put(names[index], cframe, { scale = row[6], shadow = false, colour = row[7] })
		end
		Kit:Ready(names, 60)
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, 300, 0), look + Vector3.new(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local V = Vector3.new
	shot("small", {
		{ "foxlet", -9, 1, 0, 14 },
		{ "umbrella", 0, 0, 0, -8 },
		{ "drummer", 9.5, 0, 0, -16 },
	}, V(0, 2, 24), V(0, 4.4, 0), 48)
	shot(
		"the cat",
		{ { "cat", 0, 0, 0, 10 }, { "cat_arm", -5.8, 10.4, 2.6, 10 } },
		V(4, 2, 40),
		V(0, 10, 0),
		48
	)
	local RED, BLUE, PINK =
		Color3.fromRGB(244, 80, 60), Color3.fromRGB(63, 98, 216), Color3.fromRGB(244, 111, 168)
	local list = {}
	for i, colour in { RED, BLUE, PINK } do
		local y = 14 - i * 9.4
		table.insert(list, { "carp", -10 + i, y, 0, 52, 1, colour })
		local back = CFrame.new(-10 + i, 0, 0)
			* CFrame.Angles(0, math.rad(52), 0)
			* CFrame.new(-1.45, 0, -10.2)
		table.insert(list, { "carp_tail", back.X, y, back.Z, 58, 1, colour })
	end
	for _, at in { { 14, 5, 0, -52, 1.5 }, { 10, -9, -6, -30, 1.1 } } do
		table.insert(list, { "crane", at[1], at[2], at[3], at[4], at[5] })
		local wing = CFrame.new(at[1], at[2], at[3]) * CFrame.Angles(0, math.rad(at[4]), 0)
		table.insert(list, {
			"crane_wing",
			0,
			0,
			0,
			0,
			at[5],
			nil,
			wing * CFrame.new(0.4, 0.6, 0) * CFrame.Angles(0, 0, 0.5),
		})
		table.insert(list, {
			"crane_wing",
			0,
			0,
			0,
			0,
			at[5],
			nil,
			wing * CFrame.new(-0.4, 0.6, 0) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0, 0, 0.5),
		})
	end
	shot("in the air", list, V(0, -8, 36), V(1, -1, 0), 56)
end
