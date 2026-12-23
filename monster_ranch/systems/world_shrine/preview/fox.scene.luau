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
	shot("head", { { "fox_head", 0, 0, 0, 0 } }, V(16, -6, 58), V(0, 3, 6), 50)
	shot(
		"content, from the side",
		{ { "fox_head", 0, 0, 0, 0 }, { "fox_lids", 0, 0, 0, 0 } },
		V(-40, -10, 34),
		V(0, 3, 6),
		50
	)
	-- All of her, along one line that waves.
	local Ribbon = require(game:GetService("ReplicatedStorage").Systems.WorldShrine.Ribbon)
	local line = Ribbon.wave(V(0, 300, 6), 170, 26, 0.6)
	local names, made = {}, {}
	for index, cframe in Ribbon.lay(line, 0.6) do
		local piece = Ribbon.PIECES[index]
		names[index] = piece.name
		made[index] = Kit:Put(piece.name, cframe, { scale = piece.scale, shadow = false })
	end
	Kit:Ready(names, 60)
	s:Camera(CFrame.lookAt(V(158, 278, 56), V(0, 300, -8)), 62)
	s:Step(0.2)
	s:Shot("all of her")
end
