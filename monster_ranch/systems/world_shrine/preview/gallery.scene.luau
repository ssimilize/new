-- Everything this world is made of, a few at a time, from a little below. Which: S.gallery below.
-- python tools/shot.py world_shrine/gallery --strip 3 --size 1136x640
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
	shot("gate", { { "gate", 0, 0, 0, 0 } }, V(24, -6, 86), V(0, 28, 0), 60)
	shot("items", { { "star", -7, 0, 0, 0 }, { "ring", 3, 0, 0, -12 } }, V(-1, -2, 19), V(-1, 0.6, 0), 50)
	shot("more items", {
		{ "glow", -9, 4, 0, 10 },
		{ "hazard", 0, 4, 0, 0 },
		{ "drum_small", 8, 4, 0, -24 },
		{ "nest", -5, -6, 0, 0 },
		{ "cell", 6, -6, 0, 0 },
	}, V(0, 2, 26), V(0, -0.6, 0), 52)
end
