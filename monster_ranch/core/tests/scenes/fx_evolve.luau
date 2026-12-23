-- The evolution finale in nine crafts and three sizes: a baby of 3 studs, a grown one of 8, a giant of 22.
--   python tools/shot.py fx_evolve --strip 6 --size 640x360
return function(s)
	local Stage, Worlds, Critters = s.Core.Stage, s.Content.Worlds, s.Core.Critters
	local LINES =
		{ "budling", "jellow", "pebblet", "mochibun", "nullkit", "mossbun", "wyrmlet", "yetikit", "twinklet" }
	s:Avatar(CFrame.new(-7, 0, 2) * CFrame.Angles(0, math.rad(150), 0))
	local look = CFrame.new()
	local filming = Stage.Camera:Take({
		name = "scene",
		blend = 0,
		step = function()
			return look, 55
		end,
	})
	s:Step(1)
	for i, world in Worlds.List do
		local size = ({ 3, 8, 22 })[(i - 1) % 3 + 1]
		s.workspace.Ground.Color = world.colours.base
		s.workspace.Ground.Material = Enum.Material.SmoothPlastic
		Stage.World(world.id, 0)
		look = CFrame.lookAt(
			Vector3.new(size * 0.4, size * 0.9 + 3, size * 2.1 + 12),
			Vector3.new(0, size * 0.62, 0)
		)
		local pet = Critters.New({ line = LINES[i], form = 1, size = size, still = true, own = true })
		pet:Place(CFrame.Angles(0, math.pi + 0.3, 0))
		s:Step(1)
		local colour = pet.row.glow
		Stage.Moment(
			"evolve",
			Vector3.new(0, size / 2, 0),
			{ size = size / 4.4, colour = colour, craft = world.id }
		)
		s:Step(0.5, 1 / 60)
		s:Shot(world.id .. " 0.5 s")
		s:Step(0.32, 1 / 60)
		s:Shot(world.id .. " 0.8 s")
		s:Step(0.35, 1 / 60)
		s:Shot(world.id .. " 1.2 s")
		s:Step(2.6)
		pet:Destroy()
	end
	filming:Release(0)
end
