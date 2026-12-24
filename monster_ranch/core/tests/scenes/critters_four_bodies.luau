-- Four bodies of a family in one picture, as high as they are in the open world: kitten 2, horse 8, house 26, hill 96 studs.
-- The small ones stand near the camera, so that every face can be seen; the hero gives the measure beside the horse.
local FAMILIES = { "pebblet", "mudpuff", "castlet", "scarabit", "floelet" }
local PLACES = { { 2, -4.6, -8, 24 }, { 8, -5.4, -26, 14 }, { 26, 8, -74, -8 }, { 96, 122, -250, -22 } } -- studs high, x, z, turn

return function(s)
	local C = s.Core.Critters
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.CFrame = true, Vector3.new(1400, 1, 1400), CFrame.new(0, -0.5, -400)
	ground.Parent = s.workspace
	local eye = Vector3.new(0, 4.2, 2)
	for _, id in FAMILIES do
		local line = s.Content.Lines.ById[id]
		s.Core.Stage.World(line.world, 0)
		ground.Color = if line.world == "clay"
			then Color3.fromRGB(214, 142, 92)
			else Color3.fromRGB(226, 238, 250)
		s:Avatar(CFrame.new(-0.6, 0, -22) * CFrame.Angles(0, math.pi, 0))
		s:Camera(CFrame.lookAt(eye, Vector3.new(0, 14.5, -60)), 50)
		local pets = {}
		for form, p in PLACES do
			local pet =
				C.New({ line = id, form = form, size = p[1], own = true, still = true, detail = "full" })
			pet:Place(CFrame.new(p[2], 0, p[3]) * CFrame.Angles(0, math.pi + math.rad(p[4]), 0))
			pet:LookAt(eye)
			table.insert(pets, pet)
		end
		s:Step(2.5)
		s:Shot(id)
		for _, pet in pets do
			pet:Destroy()
		end
		s:Step(0.3)
	end
end
