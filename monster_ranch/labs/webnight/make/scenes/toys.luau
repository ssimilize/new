-- The eight toys of the yard, each alone on nothing, from the camera of the yard. ARGS: ids (none = all)
return function(s)
	W.open(s)
	W.bare()
	local Rig = require(game:GetService("ReplicatedStorage").Systems.Decor.Rig)
	-- id, turn, how wide the picture is in studs, how high the middle is
	local list = {
		{ "toon_bouncer", 18, 14, 2.6 },
		{ "toon_slide", 24, 24, 5 },
		{ "toon_fountain", 16, 15, 3 },
		{ "toon_gong", 14, 16, 5 },
		{ "toon_cannon", 26, 16, 4 },
		{ "film_lamp", 14, 18, 6 },
		{ "toon_piano", 16, 18, 2.6 },
		{ "plush_bed", 24, 26, 4 },
	}
	for _, row in list do
		if ARGS[1] == "" or table.find(ARGS, row[1]) then
			local things, names = Rig.Put(W.Kit, row[1], CFrame.Angles(0, rad(row[2]), 0))
			for _, name in names do
				table.insert(W.names, name)
			end
			W.ready()
			W.run(0.3)
			local far, tilt = row[3] / 2 / math.tan(rad(11)), rad(34)
			W.cam(V(0, row[4] + far * sin(tilt), far * cos(tilt)), V(0, row[4], 0), 22)
			W.run(0.1)
			s:Shot(row[1])
			for _, thing in things do
				W.Kit:Drop(thing)
			end
		end
	end
end
