-- The pagoda with its stair of gates, from where a flyer sees it.
-- python tools/shot.py world_shrine/tower --strip 3 --size 1136x640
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
	local rows = {}
	for i = 0, 3 do
		table.insert(rows, { "storey", 0, i * 50, 0, i * 45 })
		table.insert(rows, { if i % 2 == 0 then "window" else "window_moon", 0, i * 50, 0, i * 45 })
	end
	for i = 0, 9 do
		local a = i / 12 * 2 * math.pi
		table.insert(rows, { "stair", math.cos(a) * 66, i * 20, math.sin(a) * 66, 90 - math.deg(a) })
	end
	table.insert(rows, { "branch", 14, 62, 16, 40 })
	table.insert(rows, { "branch", -16, 118, 14, -40 })
	shot("from below", rows, V(40, 20, 190), V(-10, 100, 0), 75)
	shot(
		"one storey",
		{ { "storey", 0, 0, 0, 20 }, { "window", 0, 0, 0, 20 } },
		V(30, -10, 110),
		V(0, 24, 0),
		50
	)
	shot(
		"stair and branch",
		{ { "stair", -20, 0, 0, 0 }, { "branch", 24, 0, -10, 0 } },
		V(4, 0, 74),
		V(2, 8, 0),
		50
	)
end
