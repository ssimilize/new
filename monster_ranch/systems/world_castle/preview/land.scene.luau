-- The things of the Dragon Castles, a few at a time. python tools/shot.py world_castle/land --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("castle", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local V = Vector3.new
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			names[index] = "castle/" .. row[1]
		end
		Kit:Ready(names, 60)
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(math.rad(row[7] or 0), math.rad(row[5] or 0), 0)
			made[index] = Kit:Put(names[index], cframe, { scale = row[6], shadow = false })
		end
		s:Camera(CFrame.lookAt(eye + V(0, 300, 0), look + V(0, 300, 0)), fov)
		s:Step(0.2)
		s:Shot(label)
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
	shot("tower", {
		{ "storey_gate", 0, 0, 0, 10 },
		{ "storey_hall", 0, 56, 0, 10 },
		{ "hoard", 0, 112, 0, 0 },
	}, V(0, 30, 190), V(0, 66, 0), 50)
	shot("near", {
		{ "isle", -30, 0, 0, 0 },
		{ "fir", -12, -4, -6, 0, 0.8 },
		{ "post", 26, 6, 0, 0 },
		{ "puff", 0, -30, 0, 0 },
	}, V(0, -10, 110), V(0, -20, 0), 50)
	shot("wall", { { "wall", 0, 0, 0, 0 } }, V(0, 10, 190), V(0, -5, 0), 50)
	shot(
		"far",
		{ { "castle", -70, 0, 0, 14 }, { "bridge", 80, 0, -30, -16 } },
		V(0, 30, 270),
		V(0, 14, 0),
		50
	)
	shot("floor", {
		{ "gate_lion", -50, 0, 0, 0 },
		{ "gate_crest", 50, 0, 0, 0 },
		{ "gate_open", 0, 0, -86, 0 },
		{ "torch", 0, -14, 20, 0 },
	}, V(0, -110, 70), V(0, 0, -18), 60)
	shot("moon", {
		{ "moon", -60, 0, 0, 0 },
		{ "moon_asleep", -60, 0, 2, 0 },
		{ "moon", 60, 0, 0, 0 },
		{ "moon_awake", 60, 0, 2, 0 },
	}, V(0, 0, 200), V(0, 0, 0), 50)
end
