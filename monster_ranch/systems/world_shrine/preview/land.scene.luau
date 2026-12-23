-- Trees, islands, what hangs and floats.
-- python tools/shot.py world_shrine/land --strip 3 --size 1136x640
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
			names[index] = "shrine/" .. row[1]
			made[index] = Kit:Put(names[index], cframe, { scale = row[6], shadow = false })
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
	shot("islands", {
		{ "isle", -20, 4, 0, 20 },
		{ "branch", -13, 4, -4, 60, 0.45 },
		{ "isle_fall", 22, 10, 0, -20 },
		{ "garland", 0, 24, -14, 0 },
		{ "lamp", 0, -8, 4 },
		{ "lamp", 40, 0, 4, 0, 1.6 },
	}, V(0, -26, 76), V(2, 0, 0), 60)
	shot("ponds from below", {
		{ "pond", -50, 60, 0 },
		{ "pond", 52, 62, -6, 70 },
		{ "pond", 0, 60, -86, 130 },
		{ "koi", 8, 44, 6, 60 },
	}, V(0, -40, 100), V(0, 40, -20), 75)
	shot("small ones", {
		{ "petals", -12, 6, 0, 10 },
		{ "paw", 0, 5, 0, 0 },
		{ "drum_torn", 11, 5, 0, -20, 1.5 },
		{ "koi", 0, -8, 0, 70, 0.7 },
	}, V(0, 0, 38), V(0, 0, 0), 50)
end
