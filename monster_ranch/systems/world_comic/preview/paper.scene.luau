-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_comic/paper --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("comic", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			names[index] = "comic/" .. row[1]
		end
		Kit:Ready(names, 60)
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(math.rad(row[7] or 0), math.rad(row[5] or 0), 0)
			made[index] = Kit:Put(names[index], cframe, { scale = row[6], shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, 300, 0), look + Vector3.new(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local V = Vector3.new
	shot("pages of act 1", {
		{ "leaf", -72, 0, 0, 0 },
		{ "plug_pow", -72, 0, 0, 0 },
		{ "leaf", 72, 0, 0, 0 },
	}, V(0, 0, 190), V(0, 0, 0), 60)
	shot("the floor from below", {
		{ "pane_star", -138, 40, -20, 30 },
		{ "pane_bang", 0, 40, -20, 0 },
		{ "pane_open", 138, 40, -20, -30 },
		{ "pane_in", 0, 40, 120, 0 },
	}, V(0, -120, 150), V(0, 40, 20), 76)
	shot("the artist", {
		{ "hand", -46, -16, 0, 0 },
		{ "hand_thumb", 34, -4, 0, 0 },
		{ "blot", -44, -30, -14, 0 },
		{ "bubble", 34, 40, 0, 0 },
	}, V(0, 0, 130), V(0, 2, 0), 56)
end
