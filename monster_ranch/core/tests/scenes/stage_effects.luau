-- Every effect at three moments, each in a world of its own colours, beside a figure as tall as a player. Then what
-- runs until it is stopped, on something that moves, with its trail; then what is drawn on the screen.
-- The big moments with camera, held picture and light: stage_moments.luau.
return function(s)
	local Stage = s.Core.Stage
	local Effects = s.c:require(s.c.core.Stage.Effects)
	local Worlds = s.Content.Worlds
	local HIGH = { stars = 4, ring = 4, chain = 4, coin = 4, sparks = 4, comet = 4, rocket = 4, fever = 4 }
	local FLAT = { ring = true, comet = true, rocket = true }
	local WIDE = { legendary = 34, birth = 34, impact = 26, wave = 26, evolve = 24, fever = 24, rare = 20 }
	local COLOURS = {
		rare = Color3.fromRGB(77, 163, 255),
		legendary = Color3.fromRGB(255, 181, 46),
		hatch = Color3.fromRGB(255, 138, 208),
		evolve = Color3.fromRGB(255, 226, 122),
		birth = Color3.fromRGB(187, 166, 255),
	}

	s:Avatar(CFrame.new(-4.5, 0, 0) * CFrame.Angles(0, math.rad(150), 0))
	s.workspace.Ground.Material = Enum.Material.SmoothPlastic
	s:Step(3) -- the little pictures are drawn

	local function look(index: number, wide: number)
		local world = Worlds.List[(index - 1) % #Worlds.List + 1]
		s.workspace.Ground.Color = world.colours.base
		Stage.Light:Look(world.id, 0)
		Stage.Fx:World(world.id)
		s:Camera(CFrame.lookAt(Vector3.new(1, wide * 0.38, wide), Vector3.new(0, wide * 0.17, 0)), 55)
	end

	local names, loops = {}, {}
	for name, recipe in Effects do
		table.insert(names, name)
		for _, element in recipe do
			if element.rate and not table.find(loops, name) then
				table.insert(loops, name)
			end
		end
	end
	table.sort(names)
	table.sort(loops)

	for index, name in names do
		look(index, WIDE[name] or 13)
		local length = 0
		for _, element in Effects[name] do
			if element.life then
				length = math.max(length, (element.delay or 0) + element.life[2] * 0.75)
			end
		end
		Stage.Fx:Burst(name, Vector3.new(0, HIGH[name] or 0.3, 0), {
			size = if name == "impact" then 1.6 else 1,
			colour = COLOURS[name],
			normal = if FLAT[name] then Vector3.new(0.3, 0.5, 0.8).Unit else nil,
		})
		local before = 0
		for moment, at in { 0.07, math.max(0.17, length * 0.35), length * 0.72 } do
			s:Step(at - before, 1 / 60)
			before = at
			s:Shot(name .. " " .. moment)
		end
		Stage.Fx:Clear()
	end

	for index, name in loops do
		look(index, 13)
		local ball = Instance.new("Part")
		ball.Shape, ball.Size = Enum.PartType.Ball, Vector3.new(1.6, 1.6, 1.6)
		ball.Color, ball.Material = Color3.fromRGB(255, 240, 214), Enum.Material.SmoothPlastic
		ball.Anchored, ball.Position = true, Vector3.new(-9, 4, 0)
		ball.Parent = s.workspace
		local loop, trail = Stage.Fx:Loop(name, ball), Stage.Fx:Trail(ball, { width = 1.2 })
		for frame = 1, 66 do
			local u = frame / 66
			ball.Position = Vector3.new(-9 + 15 * u, 3 + math.sin(u * math.pi) * 3, 0)
			s:Step(1 / 60)
			if frame == 24 or frame == 44 or frame == 66 then
				s:Shot(name .. " loop " .. frame // 22)
			end
		end
		loop:Stop()
		trail:Stop()
		ball:Destroy()
		Stage.Fx:Clear()
	end

	-- On the screen.
	look(1, 13)
	local jar = Vector2.new(s.size.X - 40, 40)
	local function filmed(label: string, moments: { number }, start: () -> ())
		start()
		local before = 0
		for moment, at in moments do
			s:Step(at - before, 1 / 60)
			before = at
			s:Shot(label .. " " .. moment)
		end
		s:Step(2)
	end
	filmed("fly", { 0.25, 0.7, 1.2 }, function()
		Stage.Fx:Fly({ from = Vector3.new(-3, 3, 0), to = jar, count = 40, kind = "star" })
	end)
	filmed("pop", { 0.06, 0.2, 0.8 }, function()
		Stage.Fx:Pop("PERFECT", Vector3.new(0, 7, 0), { colour = Color3.fromRGB(255, 207, 56), size = 2 })
		Stage.Fx:Pop("+12 kg", Vector3.new(3, 4, 0))
	end)
	filmed("confetti", { 0.2, 0.7, 1.6 }, function()
		Stage.Fx:Confetti()
	end)
	filmed("lines and edge", { 0.1, 0.3, 0.6 }, function()
		Stage.Fx:Lines(1)
		Stage.Fx:Edge(Color3.fromRGB(255, 207, 56), 0.6)
	end)
	Stage.Fx:Lines(0)
	Stage.Fx:Edge(Color3.new(1, 1, 1), 0)
end
