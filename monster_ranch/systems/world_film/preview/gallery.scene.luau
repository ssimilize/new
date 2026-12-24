-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_film/gallery --strip 3
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("film", 0)
	s.Core.Stage.Light:Push(
		"film.colour",
		s.c:require(s.game:GetService("ReplicatedStorage").Systems.WorldFilm.Cel).AIR,
		0.01
	)
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(0, math.rad(row[5] or 0), 0)
			names[index] = "film/" .. row[1]
			made[index] = Kit:Put(names[index], cframe, { scale = row[6] })
		end
		local avatar = s:Avatar(CFrame.new(eye + (look - eye) * 0.4 + Vector3.new(0, 294, 0)))
		Kit:Ready(names, 60)
		s:Camera(CFrame.lookAt(eye + Vector3.new(0, 300, 0), look + Vector3.new(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		avatar:Destroy()
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	local V = Vector3.new
	s:Step(3)
	if s.PaintedSky then
		s:PaintedSky()
	end
	shot("items", {
		{ "star", -27, 0, 4, 10 },
		{ "ring", -17, 0, 0, 15 },
		{ "glow", -5, 0, 0, -10 },
		{ "skip", 7, 0, 0, 10 },
		{ "nest", 17, -2, 0 },
		{ "cell", 28, 0, 0, -15 },
	}, V(0, 2, 40), V(0, 0, 0), 50)
	shot("tower", {
		{ "house_baker", -9, -11, 0, 8 },
		{ "house_night", -9, 0, 0, -6 },
		{ "house_cinema", 13, -11, 0, 10 },
		{ "house_clock", 13, -1, 0, -12 },
	}, V(2, -6, 34), V(2, 0, 0), 55)
	shot("the reel from above", {
		{ "reel", 0, 0, 0 },
		{ "lead_torn", 0, 0, 82 },
		{ "strip", -150, 0, 60 },
	}, V(0, 170, 170), V(0, 0, 10), 70)
	shot("what lies in its holes", {
		{ "eyeball", -70, 0, 0, 10 },
		{ "eyeball_shut", 70, 0, 0, -10 },
		{ "lead_3", -66, 64, 0 },
		{ "lead_2", 0, 64, 0 },
		{ "lead_1", 66, 64, 0 },
	}, V(0, 30, 190), V(0, 30, 0), 55)
	shot("islands and horizon", {
		{ "street", 6, 8, 0 },
		{ "hut", 2, 8.4, 4, -20 },
		{ "searchlight", 12, 8.4, 2, 10 },
		{ "steam", -24, -12, 0 },
		{ "block_chimney", 40, -10, -20, -10 },
		{ "block_bowler", -48, -10, -20, 10 },
	}, V(0, -14, 62), V(0, 3, 0), 60)
	shot("folk", {
		{ "cat", -18, -4, 0, 10 },
		{ "bulldog", -10, -4, 0, 5 },
		{ "frog", -1.5, -4, 0 },
		{ "flower", 5, -4, 0 },
		{ "teapot", 11, -3, 0 },
		{ "postbox", 18.5, -4, 0, -10 },
		{ "duck", 2, 6, 0, 40 },
	}, V(0, 1, 27), V(0, 0.5, 0), 55)
	shot("props", {
		{ "lamp", -18, -4 },
		{ "hydrant", -12.5, -4 },
		{ "clapper", -9.5, 3, 0, 0, 0.7 },
		{ "clapper_arm", -9.5, 3.2, 0, 0, 0.7 },
		{ "gramophone", 3, -4 },
		{ "alarm", 9.5, -4 },
		{ "phone", 15.5, -4, 0, -10 },
		{ "megaphone", -4, -3, 0, 40 },
		{ "glove", 21, -4, 0, 0, 0.8 },
	}, V(1, 1, 27), V(1, 0.5, 0), 55)
	shot("piano", {
		{ "piano", 0, 0 },
		{ "key", -14, -24, 4 },
		{ "key", -7, -24, 4 },
		{ "key", 0, -24, 4 },
		{ "key_black", -10.5, -24, 4 },
	}, V(20, -20, 150), V(0, 8, 0), 55)
	shot("railway", {
		{ "engine", 10, 0, 0, -30 },
		{ "wagon", -12, 0, 6, -30 },
		{ "smoke", 24, 0, -8, -10 },
		{ "rail", 0, 47, 0 },
	}, V(4, 3, 46), V(4, 6, 0), 55)
	shot("projector, blade", {
		{ "projector", -20, 0, 0, 50 },
		{ "beam", -20, 0, 0, 50 },
		{ "blade", 60, -40, -60 },
	}, V(0, 5, 90), V(10, 0, 0), 60)
end
