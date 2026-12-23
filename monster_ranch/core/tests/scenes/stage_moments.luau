-- The big moments as the player gets them: sound apart, everything is in it (held picture, lens, light, effects).
return function(s)
	local Stage, Worlds = s.Core.Stage, s.Content.Worlds
	s:Avatar(CFrame.new(-6, 0, 2) * CFrame.Angles(0, math.rad(150), 0))
	s.workspace.Ground.Material = Enum.Material.SmoothPlastic

	-- Something as heavy as the picture says: a ball of eleven studs that falls. Later a pet of five studs.
	local giant = Instance.new("Part")
	giant.Shape, giant.Size = Enum.PartType.Ball, Vector3.new(11, 11, 11)
	giant.Material, giant.Anchored = Enum.Material.SmoothPlastic, true
	giant.Parent = s.workspace

	local filming = Stage.Camera:Take({
		name = "scene",
		blend = 0,
		step = function()
			return CFrame.lookAt(Vector3.new(4, 7, 27), Vector3.new(0, 5.5, 0)), 60
		end,
	})
	s:Step(3)

	local function film(world: string, name: string, times: { number }, options: any)
		s.workspace.Ground.Color = Worlds.ById[world].colours.base
		giant.Color = Worlds.ById[world].colours.third
		Stage.World(world, 0)
		s:Step(0.3)
		local lands = name == "land.giant"
		local pet = name ~= "bang" and name ~= "fever"
		giant.Transparency = if pet then 0 else 1
		giant.Size = Vector3.one * if lands then 11 else 5
		giant.Position = Vector3.new(0, giant.Size.Y / 2, 0)
		local where = if name == "fever"
			then Vector3.new(0, 6, 0)
			elseif lands or not pet then Vector3.zero
			else giant.Position
		if lands then
			for frame = 1, 10 do
				giant.Position = Vector3.new(0, 5.5 + 26 * (1 - (frame / 10) ^ 1.4), 0)
				s:Step(1 / 60)
				if frame == 7 then
					s:Shot(name .. " falls")
				end
			end
		end
		Stage.Moment(name, where, options)
		local before = 0
		for _, at in times do
			s:Step(at - before, 1 / 60)
			before = at
			s:Shot(string.format("%s %.2f s", name, at))
		end
		s:Step(3)
	end
	local gold = { colour = Color3.fromRGB(255, 181, 46) }
	film("toon", "land.giant", { 1 / 60, 0.1, 0.16, 0.3, 0.8 }, nil)
	film("clay", "bang", { 1 / 60, 0.1, 0.2, 0.4, 0.8, 1.4 }, nil)
	film("moon", "fever", { 1 / 60, 0.1, 0.25, 0.5, 0.8, 1.2 }, nil)
	film("jelly", "rare", { 0.2, 0.45, 0.56, 0.75, 1.2, 2 }, { colour = Color3.fromRGB(77, 163, 255) })
	film("toon", "legendary", { 0.4, 0.9, 1.05, 1.3, 1.9, 2.8 }, gold)
	film("plush", "evolve", { 0.4, 0.8, 1.05, 1.3, 1.8, 2.6 }, gold)
	filming:Release(0)
end
