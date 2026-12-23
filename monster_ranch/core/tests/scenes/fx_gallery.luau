-- The gallery: every big moment and every effect with a name, one picture each, at the moment it is fullest.
--   python tools/shot.py fx_gallery --strip 8 --size 568x320
-- The flight's half: flight/flight_shows_* (36 trick shows), flight_duets1..4 (finales), flight_trails, flight_fevers,
-- flight_smash (six ways through a floor). Coats: fx_coats. The ranch hops: fx_snowglobe.
return function(s)
	local Stage, Worlds, Critters = s.Core.Stage, s.Content.Worlds, s.Core.Critters
	local ground = s.workspace.Ground
	ground.Material = Enum.Material.SmoothPlastic
	local look = CFrame.new()
	local filming = Stage.Camera:Take({
		name = "scene",
		blend = 0,
		step = function()
			return look, 55
		end,
	})
	local function from(far: number, high: number)
		look = CFrame.lookAt(Vector3.new(far * 0.12, high + far * 0.16, far), Vector3.new(0, high, 0))
	end
	local function world(id: string)
		Stage.World(id, 0)
		ground.Color = Worlds.ById[id].colours.base
	end
	local function film(title: string, name: string, where: Vector3, at: number, options: any?)
		Stage.Moment(name, where, options)
		s:Step(at, 1 / 60)
		s:Shot(title)
		s:Step(2.4, 1 / 20)
	end
	local pet = Critters.New({ line = "pengling", form = 1, size = 4, still = true, own = true })
	pet:Place(CFrame.Angles(0, math.pi + 0.3, 0))
	local middle, feet = Vector3.new(0, 2.4, 0), Vector3.new(0, 0.1, 0)
	s:Step(1.5)

	from(30, 5)
	for _, row in Worlds.List do
		world(row.id)
		s:Step(0.4)
		film("floor " .. row.id, "floor", Vector3.new(0, 6, 0), 0.2, { craft = row.id })
	end
	from(17, 3)
	for _, row in Worlds.List do
		world(row.id)
		s:Step(0.4)
		film("evolve " .. row.id, "evolve", middle, 0.82, { craft = row.id, size = 1, colour = pet.row.glow })
	end
	world("toon")
	s:Step(0.4)
	from(34, 6)
	for _, kg in { 20, 400, 4000, 20000, 100000 } do
		film("bang " .. kg .. " kg", "bang", feet, 0.16, { kg = kg, ground = 0 })
	end
	from(17, 3)
	for _, rarity in { "common", "uncommon", "rare", "legendary" } do
		film("hatch " .. rarity, "hatch", middle, 0.35, { rarity = rarity, ground = 0 })
	end
	film("full beat", "fullbeat", middle, 0.4)
	film("record", "record", feet, 0.6)
	film("bullseye", "bullseye", feet, 0.4)
	film("first pet", "first", middle, 0.7, { craft = "plush" })
	film("page full", "page", Vector3.new(0, 5, 0), 0.4)
	film("land, light", "land.light", feet, 0.15)
	film("land, heavy", "land.heavy", feet, 0.2)
	film("fever", "fever", middle, 0.3)
	film("hazard", "hazard", middle, 0.12)
	pet:Destroy()
	from(95, 26)
	film("24 at once", "together", Vector3.new(0, 1, 0), 0.8, { ground = 0 })
	-- A giant goes to the stars.
	local giant = Critters.New({ line = "yetikit", form = 3, size = 24, still = true, own = true })
	giant:Place(CFrame.Angles(0, math.pi + 0.25, 0))
	from(62, 16)
	s:Step(1)
	Stage.Moment("birth", Vector3.new(0, 12, 0), { size = 6, colour = giant.row.glow })
	local before = 0
	for _, at in { 0.35, 0.8, 1.05, 1.6, 2.4 } do
		s:Step(at - before, 1 / 60)
		before = at
		s:Shot(string.format("birth %.2f s", at))
	end
	filming:Release(0)
end
