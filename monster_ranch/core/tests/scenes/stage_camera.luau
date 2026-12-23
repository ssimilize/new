--# selene: allow(mixed_table)
-- The camera of a flight as a strip: the ranch, the plank, the bang, the climb, the top, the dive, home. Made of one
-- prepared track and two cameras that follow, the way design/DIRECTION.md describes them. The flyer is a block with
-- arms, the worlds are slabs with a hole.
return function(s)
	local Stage = s.Core.Stage
	local Worlds = s.Content.Worlds
	local steps = s.kernel.Steps
	Stage.World("toon", 0)

	local function part(name: string, size: Vector3, cframe: CFrame, colour: Color3): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color = name, size, cframe, colour
		p.Material, p.Anchored = Enum.Material.SmoothPlastic, true
		p.Parent = s.workspace
		return p
	end
	-- A ranch: fence, barn, plank with its ramp; the tower of worlds straight ahead.
	for index = -5, 5 do
		part("Post", Vector3.new(0.6, 3, 0.6), CFrame.new(index * 6, 1.5, -26), Color3.fromRGB(255, 244, 220))
	end
	part("Rail", Vector3.new(62, 0.5, 0.4), CFrame.new(0, 2.2, -26), Color3.fromRGB(255, 244, 220))
	part("Barn", Vector3.new(16, 12, 12), CFrame.new(-26, 6, -14), Color3.fromRGB(230, 74, 74))
	part("Roof", Vector3.new(18, 1, 14), CFrame.new(-26, 12.5, -14), Color3.fromRGB(90, 62, 120))
	part("Pivot", Vector3.new(3, 1.6, 3), CFrame.new(0, 0.8, 0), Color3.fromRGB(120, 84, 60))
	local plank = part("Plank", Vector3.new(18, 0.5, 3), CFrame.new(0, 1.7, 0), Color3.fromRGB(255, 176, 66))
	for index, world in Worlds.List do
		local y = 60 + index * 70
		for side = 0, 3 do
			local turn = CFrame.Angles(0, side * math.pi / 2, 0)
			part(
				world.id,
				Vector3.new(90, 4, 60),
				CFrame.new(0, y, -80) * turn * CFrame.new(15, 0, 45),
				world.colours.base
			)
		end
		part("Nest", Vector3.new(10, 6, 10), CFrame.new(28, y + 5, -58), world.colours.accent)
	end

	local body = part("Flyer", Vector3.new(2, 4, 1.2), CFrame.new(8, 4, 0), Color3.fromRGB(52, 120, 246))
	local arms = part("Arms", Vector3.new(5, 0.9, 0.9), CFrame.new(8, 5, 0), Color3.fromRGB(255, 214, 170))
	local trail
	local flyer = CFrame.new(8, 4, 0)
	local function place(cframe: CFrame)
		flyer = cframe
		body.CFrame, arms.CFrame = cframe, cframe * CFrame.new(0, 1, 0)
	end
	place(flyer)

	-- The way: up through the holes, a turn over, down again. Seconds since the bang.
	local TOP, CLIMB = 420, 3.2
	local function way(t: number): Vector3
		if t < CLIMB then
			local u = t / CLIMB
			return Vector3.new(
				8 + math.sin(u * 9) * 8 * u,
				4 + (TOP - 4) * (1 - (1 - u) ^ 1.6),
				-80 * math.min(1, u * 5)
			)
		end
		local u = math.min(1, (t - CLIMB - 0.8) / 2.6)
		return Vector3.new(
			8 + 6 * math.max(0, u),
			4 + (TOP - 4) * (1 - math.max(0, u) ^ 1.5),
			-80 + 80 * math.max(0, u) ^ 3
		)
	end
	local clock, flying = 0, false
	-- First the flyer, then the camera: jobs run in the order they were added.
	steps:Add(function(dt)
		if flying then
			local before = clock
			clock += dt * Stage.Time()
			local at, ahead = way(clock), way(clock + 0.03) - way(clock)
			local up = if ahead.Magnitude > 0.01 then ahead.Unit else Vector3.yAxis
			local lean = (way(clock + 0.1).X - way(before).X) * 0.03
			place(CFrame.lookAt(at, at - Vector3.zAxis, up) * CFrame.Angles(0, 0, -lean))
		end
	end, { name = "Scene.Flyer" })

	-- Behind and below the back, 22 studs away, never steeper than 52 degrees; 60 percent of the sideways way.
	local side, roll, speed = 0, 0, 0
	local function climbing(dt: number)
		local at = flyer.Position
		local gone = way(clock + 0.05) - way(clock)
		speed += (math.clamp(gone.Magnitude / 0.05 / 220, 0, 1) - speed) * math.min(1, dt * 4)
		side += (at.X * 0.6 - side) * math.min(1, dt * 8)
		roll += (math.clamp(-gone.X * 0.6, -1, 1) * math.rad(8) - roll) * math.min(1, dt * 5)
		local steep = math.rad(52)
		local ahead = Vector3.new(0, math.sin(steep), -math.cos(steep))
		local from = Vector3.new(side, at.Y, at.Z) - ahead * 22
		-- Looks a little past the flyer, who stays in the lower third.
		local cframe = CFrame.lookAlong(from, ahead) * CFrame.Angles(math.rad(9), 0, roll)
		return cframe, 76 + 14 * speed, at
	end
	local function diving(_dt: number)
		local at = flyer.Position
		local steep = math.rad(-68)
		local ahead = Vector3.new(0, math.sin(steep), -math.cos(steep))
		return CFrame.lookAlong(at - ahead * 18, ahead) * CFrame.Angles(math.rad(-6), 0, 0), 74, at
	end

	s:Camera(CFrame.lookAt(Vector3.new(14, 9, 24), Vector3.new(2, 4, 0)), 70)
	s:Step(0.2)
	s:Shot("home")

	-- The jump: low on the grass; a step back with every landing.
	local jump = Stage.Camera:Play({
		name = "Jump",
		priority = 10,
		blend = 0.4,
		hold = true,
		{ time = 0, position = Vector3.new(6, 2.2, 17), target = Vector3.new(0, 5, 0), fov = 62 },
		{ time = 0.9, position = Vector3.new(5, 2, 20), target = Vector3.new(-1, 7, 0), fov = 66 },
		{ time = 1.8, position = Vector3.new(4, 1.8, 24), target = Vector3.new(1, 9, 0), fov = 70 },
	})
	Stage.Band:Hush({ roll = 0.4 })
	local pet = part("Pet", Vector3.new(5, 5, 5), CFrame.new(-26, 14, 0), Color3.fromRGB(255, 122, 172))
	pet.Shape = Enum.PartType.Ball
	for frame = 1, 108 do
		local u = math.clamp((frame - 60) / 42, 0, 1)
		pet.Position = Vector3.new(
			-26 + 19 * u,
			14 + math.sin(u * math.pi * 0.62) * 13 - 10.7 * u - 11 * u ^ 4 + 3.4 * u ^ 5,
			0
		)
		s:Step(1 / 60)
		if frame == 8 or frame == 24 or frame == 60 or frame == 84 then
			s:Shot(string.format("jump %.2f s", frame / 60))
		end
	end
	plank.CFrame = CFrame.new(0, 1.7, 0) * CFrame.Angles(0, 0, math.rad(9))
	place(CFrame.new(8, 5.4, 0))
	Stage.Moment("land.giant", Vector3.new(-7, 0.2, 0))
	s:Step(0.1)
	s:Shot("landing")
	s:Step(0.25)

	-- The bang: this moment is the first beat of a bar and second 0 of the way.
	flying = true
	local chase = Stage.Camera:Take({ name = "Climb", priority = 20, blend = 0.5, step = climbing })
	jump:Release()
	trail = Stage.Fx:Trail(body, { width = 1.6, life = 0.7 })
	Stage.Moment("bang", flyer.Position)
	plank.CFrame = CFrame.new(0, 1.7, 0) * CFrame.Angles(0, 0, math.rad(-12))
	local told = 0
	local function fly(times: { number })
		for _, at in times do
			s:Step(at - told, 1 / 60)
			told = at
			s:Shot(string.format("flight %.2f s", at))
		end
	end
	fly({ 0.05, 0.12, 0.25, 0.45, 0.8, 1.2, 1.7, 2.3, 2.9 })
	Stage.World("moon", 0.4)

	-- The top: a prepared shot around the flyer, who is asked for his place in every frame.
	local function past(offset: Vector3): () -> Vector3
		return function()
			return flyer.Position + offset
		end
	end
	Stage.Camera:Play({
		name = "Top",
		priority = 30,
		blend = 0.7,
		{ time = 0, position = past(Vector3.new(-8, -4, 15)), target = past(Vector3.zero), fov = 64 },
		{ time = 0.9, position = past(Vector3.new(9, 3, 13)), target = past(Vector3.new(0, 1, 0)), fov = 52 },
	})
	fly({ 3.2, 3.5, 3.8 })
	chase:Release()
	local dive = Stage.Camera:Take({ name = "Dive", priority = 20, blend = 0.7, step = diving })
	fly({ 4.1, 4.5, 5, 5.6, 6.2, 6.6 })
	Stage.World("toon", 0.4)
	trail:Stop()
	Stage.Moment("bullseye", flyer.Position)
	dive:Release(0.8)
	for _, label in { "home again 0.1 s", "home again 0.4 s", "home again 1.0 s" } do
		s:Step(if label == "home again 0.1 s" then 0.1 elseif label == "home again 0.4 s" then 0.3 else 0.6)
		s:Shot(label)
	end
end
