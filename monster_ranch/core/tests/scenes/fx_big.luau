-- The other big moments: hatch by rarity, full beat, record, bullseye, 24 at once, first pet of a world, page full.
--   python tools/shot.py fx_big --strip 6 --size 640x360
return function(s)
	local Stage, Worlds, Critters = s.Core.Stage, s.Content.Worlds, s.Core.Critters
	s:Avatar(CFrame.new(-5, 0, 2) * CFrame.Angles(0, math.rad(150), 0))
	s.workspace.Ground.Color = Worlds.ById.toon.colours.base
	s.workspace.Ground.Material = Enum.Material.SmoothPlastic
	local look = CFrame.lookAt(Vector3.new(2, 5, 21), Vector3.new(0, 4, 0))
	local filming = Stage.Camera:Take({
		name = "scene",
		blend = 0,
		step = function()
			return look, 60
		end,
	})
	s:Step(1.5)
	local pet = Critters.New({ line = "pengling", form = 1, size = 4, still = true, own = true })
	pet:Place(CFrame.Angles(0, math.pi + 0.3, 0))
	s:Step(1)
	local function film(title: string, name: string, where: any, times: { number }, options: any)
		Stage.Moment(name, where, options)
		local before = 0
		for _, at in times do
			s:Step(at - before, 1 / 60)
			before = at
			s:Shot(string.format("%s %.2f s", title, at))
		end
		s:Step(3)
	end
	local middle, feet = Vector3.new(0, 2.4, 0), Vector3.new(0, 0.1, 0)
	for rarity, hex in { common = 0x9BE15D, uncommon = 0x4DA3FF, rare = 0xB55CFF, legendary = 0xFFB52E } do
		local colour = Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
		film(
			"hatch " .. rarity,
			"hatch",
			middle,
			{ 0.12, 0.45 },
			{ rarity = rarity, colour = colour, ground = 0 }
		)
	end
	film("full beat", "fullbeat", middle, { 0.2, 0.55 })
	film("record", "record", feet, { 0.25, 0.7 })
	film("bullseye", "bullseye", feet, { 0.2, 0.6 })
	film("first pet", "first", middle, { 0.3, 0.9 }, { craft = "plush" })
	film("page full", "page", Vector3.new(0, 7, 0), { 0.14, 0.6 })
	look = CFrame.lookAt(Vector3.new(6, 24, 95), Vector3.new(0, 26, 0))
	film("24 at once", "together", Vector3.new(0, 1, 0), { 0.12, 0.35, 0.8, 1.4 }, { ground = 0 })
	filming:Release(0)
end
