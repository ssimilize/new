-- Everything this world is made of, a few at a time, from a little below. python tools/shot.py world_comic/gallery --strip 3 --size 1136x640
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
	local function comet(x: number, turn: number): { any }
		local c = CFrame.Angles(0, math.rad(turn), 0)
		local arm = c * V(14.5, 53, 0)
		return {
			{ "comet_cape", x, 60, 0, turn },
			{ "comet_body", x, 0, 0, turn },
			{ "comet_head", x, 58, 0, turn },
			{ "comet_arm", x + arm.X, arm.Y, arm.Z, turn },
		}
	end
	shot("comet", comet(0, 0), V(0, 20, 150), V(0, 52, 0), 50)
	shot("comet, side", comet(0, 48), V(0, 30, 150), V(0, 52, 0), 50)
	shot("comet, near", comet(0, -14), V(0, 60, 80), V(0, 72, 0), 50)
	shot("heroes", {
		{ "hero_cat", -17, 0, 0, 14 },
		{ "hero_bunny", -6, 0, 0, 4 },
		{ "fly_cat", 5, 0, 0, -8 },
		{ "fly_bear", 17, 1, 0, -20 },
	}, V(0, 3, 32), V(0, 6, 0), 46)
	shot("items", {
		{ "star", -11, 4, 2, 14, 1.4 },
		{ "ring", -3, 1, 0, -10 },
		{ "glow", 9, 1, 0, -10 },
		{ "bomb", -11, -5, 0, 14 },
		{ "nest", 0, -9, 2, 0 },
		{ "cell", 10, -7, 0, -10 },
	}, V(0, -2, 28), V(0, -1.5, 0), 50)
end
