-- The fox as long as a train: her face, and all of her stretched out.
-- python tools/shot.py world_shrine/fox --strip 3 --size 1136x640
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
			made[index] = Kit:Put(names[index], cframe, { scale = row[6] })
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
	shot("head", { { "fox_head", 0, 0, 0, 0 } }, V(16, -6, 58), V(0, 3, 6), 50)
	shot("content, from the side", { { "fox_nap", 0, 0, 0, 0 } }, V(-40, -10, 34), V(0, 3, 6), 50)
	local train = { { "fox_head", 0, 3, 14, 0 }, { "fox_neck", 0, 0, 6, 0 } }
	for i = 1, 7 do
		table.insert(
			train,
			{ if i % 3 == 0 then "fox_lamp" else "fox_body", 0, 2 * math.sin(i * 0.8), 6 - i * 12, 0 }
		)
	end
	for i = -2, 2 do
		table.insert(train, { "fox_tail", i * 2.5, 0, -82, i * 26 })
	end
	for _, x in { -6, 6 } do
		table.insert(train, { "fox_leg", x, -5, -6 })
		table.insert(train, { "fox_leg", x, -5, -66 })
	end
	shot("all of her", train, V(96, -26, 60), V(0, -2, -40), 60)
end
