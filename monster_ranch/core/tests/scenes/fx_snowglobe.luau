-- A giant lands and everything small on the ranch hops, a wave of it; then her footprints in the nine worlds.
--   python tools/shot.py fx_snowglobe --strip 5 --size 640x360
return function(s)
	local Stage, Worlds, Critters, Kit = s.Core.Stage, s.Content.Worlds, s.Core.Critters, s.Core.World.Kit
	local look = CFrame.lookAt(Vector3.new(26, 15, 50), Vector3.new(0, 9, -4))
	local filming = Stage.Camera:Take({
		name = "scene",
		blend = 0,
		step = function()
			return look, 58
		end,
	})
	s.workspace.Ground.Color = Worlds.ById.toon.colours.base
	s.workspace.Ground.Material = Enum.Material.SmoothPlastic
	local THINGS = {
		"film/decor_bananas",
		"clay/decor_cookie",
		"clay/decor_totem1",
		"film/decor_gramophone",
		"clay/decor_snail",
		"film/decor_director",
		"film/decor_pianola",
		"clay/decor_drum",
	}
	Kit:Ready(THINGS, 40)
	local spots = {}
	for i = 1, 16 do
		local angle, far = i * 2.4, 11 + i * 1.5
		spots[i] = Vector3.new(math.cos(angle) * far, 0, math.sin(angle) * far * 0.9 + 6)
	end
	for i, at in spots do
		if i % 3 == 0 then
			local names = { "budling", "mochibun", "cindlet", "bubblin", "pebblet" }
			local pet =
				Critters.New({ line = names[i // 3 % 5 + 1], form = 1, size = 3, still = true, own = true })
			local home = CFrame.new(at) * CFrame.Angles(0, math.pi + 0.5, 0)
			pet:Place(home)
			Stage.Ground:Add(function(rise, tilt)
				pet:Place((home + Vector3.new(0, rise, 0)) * tilt)
			end)
		else
			local thing = Kit:Put(
				THINGS[i % #THINGS + 1],
				CFrame.new(at) * CFrame.Angles(0, i, 0),
				{ parent = s.workspace }
			)
			Stage.Ground:Add(thing)
		end
	end
	local giant = Critters.New({ line = "yetikit", form = 3, size = 19, still = true, own = true })
	local place = CFrame.new(0, 0, -8) * CFrame.Angles(0, math.pi + 0.25, 0)
	giant:Place(place + Vector3.new(0, 14, 0))
	s:Step(1.5)
	s:Shot("in the air")
	giant:Place(place)
	giant:Squash(0.5)
	Stage.Moment("land.giant", place.Position, { size = 1.6, ground = 0 })
	local before = 0
	for _, at in { 0.12, 0.26, 0.42, 0.7 } do
		s:Step(at - before, 1 / 60)
		before = at
		s:Shot(string.format("%.2f s", at))
	end
	s:Step(3)
	giant:Destroy()

	look = CFrame.lookAt(Vector3.new(-7, 16, 21), Vector3.new(0, 0, 0))
	for _, thing in s.workspace:GetChildren() do
		if string.find(thing.Name, "decor") then
			thing.Parent = nil
		end
	end
	for _, world in Worlds.List do
		s.workspace.Ground.Color = world.colours.base
		Stage.World(world.id, 0)
		s:Step(0.6)
		for step = 1, 4 do
			local side = if step % 2 == 0 then 3 else -3
			Stage.Ground:Print(
				CFrame.new(side + step - 2, 0, 11 - step * 5.5) * CFrame.Angles(0, -0.2, 0),
				5,
				{ craft = world.id }
			)
			s:Step(0.35, 1 / 60)
		end
		s:Shot(world.name)
		Stage.Ground:Clear()
		s:Step(0.4)
	end
	filming:Release(0)
end
