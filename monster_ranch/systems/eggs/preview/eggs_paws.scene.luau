-- The nest with its band: empty, five prints, all eight, and the nine prints close.  python tools/shot.py eggs_paws --strip 2 --size 1136x640
return function(s)
	local c = s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } })
	local Kit = s.Core.World.Kit
	local shared = game:GetService("ReplicatedStorage")
	local Ranch = require(shared.Content.Ranch)
	local Worlds = require(shared.Content.Worlds)
	local Paws = require(shared.Systems.Eggs.Paws)
	local plot = require(shared.Content.Sky).plot(1)
	local lookAt = c.globals.CFrame.lookAt
	c.kernel.Core.UI.Hud:Mode("off")
	local names = { "toon/cradle", "toon/cradle_bed", "toon/cradle_band", "toon/egg_paw_lit" }
	for _, world in Worlds.List do
		table.insert(names, world.id .. "/egg_paw")
	end
	Kit:Ready(names, 60)
	local cradle = plot * CFrame.new(Ranch.CRADLE)
	local function look(from: Vector3, to: Vector3, fov: number)
		s:Camera(cradle * lookAt(from, to), fov)
	end
	local put = {}
	local function prints(world: string, count: number)
		for _, thing in put do
			Kit:Drop(thing)
		end
		table.clear(put)
		for index = 1, count do
			put[index] = Kit:Put(world .. "/egg_paw", cradle * Paws.slot(index), { scale = Paws.SCALE })
		end
	end
	look(Vector3.new(6.6, 4.1, -10.6) * 0.8, Vector3.new(0, 0.8, 0), 46)
	s:Step(0.6)
	s:Shot("empty")
	prints("toon", 5)
	s:Step(0.1)
	s:Shot("five")
	look(Ranch.PAD - Ranch.CRADLE + Vector3.new(6, 6, -8), Vector3.new(0, 1, 0), 60)
	s:Step(0.1)
	s:Shot("from the pad")
	-- From far away, as one comes home: five prints, and a full nest that glows.
	local far = plot * lookAt(Ranch.CRADLE + Vector3.new(30, 16, -50), Ranch.CRADLE)
	s:Camera(far, 40)
	s:Step(0.1)
	s:Shot("60 studs away, five")
	for index = 1, 8 do
		if put[index] then
			Kit:Drop(put[index])
		end
		put[index] = Kit:Put("toon/egg_paw_lit", cradle * Paws.slot(index), {
			scale = Paws.SCALE,
			colour = Paws.colour("toon"):Lerp(Color3.fromRGB(255, 232, 140), 0.3),
		})
	end
	s:Step(0.1)
	s:Shot("60 studs away, full")
	-- Each world has its own.
	for index, world in Worlds.List do
		local x, y = ((index - 1) % 5 - 2) * 1.25, 14 - ((index - 1) // 5) * 1.35
		Kit:Put(
			world.id .. "/egg_paw",
			cradle * CFrame.new(x, y, 0) * CFrame.Angles(0, math.pi, 0),
			{ scale = 1 }
		)
	end
	local wall = c.Instance.new("Part")
	wall.Anchored = true
	wall.Size = Vector3.new(9, 5, 0.2)
	wall.Color = Color3.fromRGB(255, 244, 220)
	wall.CFrame = cradle * CFrame.new(0, 13.3, 0.25)
	wall.Parent = s.workspace
	look(Vector3.new(0, 13.6, -7), Vector3.new(0, 13.3, 0), 40)
	s:Step(0.3)
	s:Shot("nine worlds")
end
