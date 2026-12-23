-- For those who wait: the garden with its wall, the fire with cushions, the tower of pets, the bubble.
return function(s)
	local QUARTER = 1798891200
	local c, h, players, parts = require(game:GetService("ReplicatedStorage").Systems.Together.Cast)(
		s,
		QUARTER - 420,
		{ clients = { "pets", "ranch", "worlds", "world_toon", "together" } }
	)
	local Spots = c:require(s.game:GetService("ReplicatedStorage").Systems.Together.Spots)
	local lookAt = c.globals.CFrame.lookAt
	local LINES = { "budling", "pebblet", "bubblin", "mochibun", "drizzlet", "inklet" }
	local KG = { 60, 900, 140, 5200, 300, 24 }
	local state = h.kernel.State
	local root = state:GlobalRoot("Together")
	root.wall = {}
	for index, row in { { "Mia", 214 }, { "Ben", 187 }, { "Zoe", 131 }, { "Leo", 96 }, { "Ana", 88 } } do
		root.wall[index] = { user = index, name = row[1], value = row[2] }
	end
	root.photo = { at = 1, riders = {} }
	for index, line in { "budling", "drizzlet", "mochibun", "pebblet", "inklet", "bubblin" } do
		root.photo.riders[index] =
			{ user = index, name = root.wall[(index - 1) % 5 + 1].name, line = line, kg = KG[index] * 20 }
	end
	state:DirtyGlobal({ "Together", "wall" })
	state:DirtyGlobal({ "Together", "photo" })
	for _, p in players do
		for place, line in LINES do
			h:System("Pets"):Welcome(p, line)
			h:Section(p, "Pets").pets[line].eaten = s.Content.Laws.eatenFor(KG[place])
		end
		state:Dirty(p, { "profile", "Pets", "pets" })
	end
	local function view(from, at, fov)
		s:Camera(lookAt(Spots.PLAZA * from, Spots.PLAZA * at), fov)
	end
	local figures = {}
	local function stand(index, at)
		if figures[index] then
			figures[index]:Destroy()
		end
		figures[index] = s:Avatar(at)
		return figures[index]
	end
	c.character:PivotTo(Spots.PLAZA * CFrame.new(-4, 3, 14))
	view(Vector3.new(0, 16, -14), Vector3.new(0, 3, 34), 70)
	s:Step(2)
	s:Shot("the garden")

	c.character:PivotTo(Spots.cushion(3, 7) * CFrame.new(0, 3, -3))
	s:Step(0.5)
	c.world:Run(function()
		parts.circle:Sit()
	end)
	stand(1, c.character.PrimaryPart.CFrame * CFrame.new(0, -3, 0))
	stand(2, Spots.cushion(5, 7) * CFrame.new(0, 0, 0))
	parts.circle.count = 1
	view(Vector3.new(-16, 10, 6), Vector3.new(-21, 2, 32), 62)
	s:Step(1.2)
	s:Shot("by the fire")
	view(Vector3.new(-23.5, 4.6, 36.5), Vector3.new(-20, 2.4, 27), 60)
	s:Step(0.4)
	s:Shot("the flame")
	view(Vector3.new(-14, 7, 17), Vector3.new(-25, 5.6, 40), 60)
	s:Step(0.3)
	s:Shot("the wall")
	c.world:Run(function()
		parts.circle:Stand()
	end)

	c.character:PivotTo(Spots.PLAZA * CFrame.new(Spots.TOWER + Vector3.new(2, 3, -11)))
	stand(1, Spots.PLAZA * CFrame.new(Spots.TOWER + Vector3.new(4, 0, -11)) * CFrame.Angles(0, math.pi, 0))
	for index, x in { 12, -30, 25, -10, 20 } do
		h:Call(players[(index - 1) % 4 + 2], "Together.Stack", { line = LINES[index], x = x })
		s:Step(1)
	end
	s:Camera(lookAt(Spots.PLAZA * Vector3.new(10, 14, 0), Spots.PLAZA * Vector3.new(15, 11, 31)), 62)
	s:Step(0.3)
	s:Shot("five pets")
	c.world:Run(function()
		parts.tower:Take()
	end)
	s:Step(1.4)
	s:Shot("mine hangs up there")
	c.world:Run(function()
		parts.tower:Drop()
	end)
	s:Step(0.9)
	s:Shot("she landed")
	h:Call(players[5], "Together.Stack", { line = "drizzlet", x = 100 })
	s:Step(1.9)
	s:Shot("oh no")
	s:Step(0.45)
	s:Shot("giggling")
	s:Step(3)

	c.character:PivotTo(Spots.PLAZA * CFrame.new(4, 3, 16))
	stand(1, Spots.PLAZA * CFrame.new(4, 0, 16) * CFrame.Angles(0, 0.4, 0))
	stand(2, Spots.PLAZA * CFrame.new(-6, 0, 22) * CFrame.Angles(0, 2.4, 0))
	stand(3, Spots.PLAZA * CFrame.new(10, 0, 28) * CFrame.Angles(0, -2, 0))
	getmetatable(parts.catch).Who = function(user)
		for index = 1, 3 do
			if players[index].UserId == user then
				return if index == 1
					then c.character.PrimaryPart
					else {
						Position = Spots.PLAZA
							* (if index == 2 then Vector3.new(-6, 3, 22) else Vector3.new(10, 3, 28)),
						Parent = true,
					}
			end
		end
		return nil
	end
	c.world:Run(function()
		parts.catch:Join(true)
	end)
	h:Call(players[2], "Together.Tag", { on = true })
	h:Call(players[3], "Together.Tag", { on = true })
	view(Vector3.new(14, 11, -4), Vector3.new(0, 4, 22), 62)
	s:Step(2.2)
	s:Shot("bubble tag")
	s:Step(41)
	s:Shot("it trembles")
	s:Step(7.6)
	s:Shot("pop")
end
