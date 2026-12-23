-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_comic/city --strip 3 --size 1136x640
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
	shot("tower", {
		{ "storey_one", 0, -60, 0, 14 },
		{ "storey_two", 0, 0, 0, -10 },
		{ "storey_one", 0, 60, 0, 100 },
	}, V(30, -50, 150), V(0, 25, 0), 66)
	shot("books", {
		{ "book", -30, 14, 0, 14 },
		{ "hero_cat", -36, 14, 4, 14, 1.8 },
		{ "book", 26, 24, -10, -24 },
		{ "hero_bunny", 26, 24, -4, -14, 1.8 },
		{ "bang_zap", 0, -6, 10, 0 },
	}, V(0, -14, 62), V(0, 12, 0), 62)
	shot("houses and pages", {
		{ "block", 0, -50, 0, 0 },
		{ "page_one", -110, 0, -10, 20 },
		{ "page_two", 110, 0, -10, -20 },
	}, V(0, -40, 210), V(0, 0, 0), 62)
end
