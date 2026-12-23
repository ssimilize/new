-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_neon/gallery --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("neon", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local function shot(label: string, list: { any }, eye: Vector3, look: Vector3, fov: number)
		local names, made = {}, {}
		for index, row in list do
			local cframe = CFrame.new(row[2], 300 + (row[3] or 0), row[4] or 0)
				* CFrame.Angles(math.rad(row[7] or 0), math.rad(row[5] or 0), 0)
			names[index] = "neon/" .. row[1]
			made[index] = Kit:Put(names[index], cframe, { scale = row[6], shadow = false, colour = row[8] })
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
	shot("items", {
		{ "star", -11, 1, 6, 10, 1.4 },
		{ "ring", -1, -1, 0, -10 },
		{ "glow", 12, 0, 0, -14 },
	}, V(0, -2, 26), V(0, 1, 0), 50)
	shot("more items", {
		{ "amp", -9, 0, 0, 14 },
		{ "nest", 0, -4, 3, 0 },
		{ "cell", 10, 1, 0, -10 },
	}, V(0, 2, 22), V(0, -0.6, 0), 50)
	shot("fans", {
		{ "fan_cat", -7, -5, 0, 12 },
		{ "fan_bear", 1, -5, 1, 0 },
		{ "fan_bunny", 9, -5, 0, -14 },
	}, V(0, -2, 20), V(1, 0, 0), 50)
	shot("tower", {
		{ "storey_look", 0, -60, 0, 10 },
		{ "storey_sing", 0, 0, 0, -12 },
		{ "storey_look", 0, 60, 0, 20 },
	}, V(30, -50, 130), V(0, 20, 0), 60)
	shot("record", {
		{ "record", -16, 22, 0, 0 },
		{ "record", 32, 40, -30, 60 },
		{ "fan_cat", 0, 22, 12, 20 },
		{ "fan_bear", -14, 22, 20, 0 },
	}, V(0, -8, 48), V(0, 18, 0), 62)
	shot("screens", {
		{ "screen_kitten", -56, 26, -10, 16 },
		{ "screen_frog", 0, 30, -20, 0 },
		{ "screen_chick", 56, 26, -10, -16 },
		{ "ball", 28, 10, 20, 0 },
	}, V(0, -10, 100), V(0, 20, 0), 60)
	shot("beams", {
		{ "beam", -40, -30, -40, 0, 1, 0, Color3.fromRGB(255, 80, 180) },
		{ "beam", 0, -30, -60, 0, 1, 0, Color3.fromRGB(60, 230, 255) },
		{ "beam", 40, -30, -40, 0, 1, 14, Color3.fromRGB(150, 110, 255) },
		{ "screen_heart", 0, 20, 0, 0 },
	}, V(0, -20, 100), V(0, 30, 0), 66)
end
