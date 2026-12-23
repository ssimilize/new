--[[
	The same still life in the nine crafts of the worlds, made by the recipes of core/tests/fixtures/fixture_kit.
	  python tools/shot.py world_crafts --strip 4
	Shots of every world: <world>_front (100 studs away), _near (15 studs), _close (the house fills the screen: here the
	surface of the craft is judged), _below (as in the climb), and
	<world>_plain (what is seen when nothing can be baked).
]]
return function(s)
	local Packages = game:GetService("ReplicatedStorage").Packages
	local ORDER = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
	local THINGS = {
		{ "island", CFrame.new(0, 0, 0) },
		{ "tree", CFrame.new(-7.5, 1, -1) },
		{ "house", CFrame.new(4, 1, -4) },
		{ "lamp", CFrame.new(-0.6, 1, 4.5) },
		{ "rock", CFrame.new(10, 0.7, 3) },
		{ "cloud", CFrame.new(-17, 14, -7) },
		{ "gate", CFrame.new(20, 11, -4) * CFrame.Angles(0, -0.35, 0) },
	}
	local UP = CFrame.new(0, 400, 0) -- over the ground of the test world
	local Kit, Life = s.Core.World.Kit, s.Core.World.Life

	local Bake, Recipes = require(Packages.Craft.Bake), require(Packages.Craft.Recipes)
	local entries = {}
	for _, entry in Recipes.collect(game:GetService("ReplicatedStorage").Systems) do
		entries[entry.name] = entry
	end
	local function plain(world: string)
		local folder = Instance.new("Folder")
		for _, thing in THINGS do
			for _, part in Bake.plain(Recipes.compute(entries[world .. "/fx_" .. thing[1]]).plain) do
				part.CFrame = UP * thing[2] * part.CFrame
				part.Parent = folder
			end
		end
		folder.Parent = workspace
		return folder
	end
	local FRONT = UP * CFrame.lookAt(Vector3.new(0, 26, 92), Vector3.new(1, 2, 0))
	for _, world in ORDER do
		s.Core.Stage.World(world, 0)
		local folder = Instance.new("Folder")
		folder.Parent = workspace
		local names = {}
		for i, thing in THINGS do
			names[i] = world .. "/fx_" .. thing[1]
			local made = Kit:Put(names[i], UP * thing[2], { parent = folder })
			if thing[1] == "tree" then
				Life:Add(made, { sway = 2 })
			end
		end
		Kit:Ready(names, 30)
		s:Camera(FRONT, 30)
		s:Step(0.3)
		s:Shot(world .. "_front")
		s:Camera(UP * CFrame.lookAt(Vector3.new(-1, 7.5, 21), Vector3.new(1, 5.5, 0)), 55)
		s:Step(0.1)
		s:Shot(world .. "_near")
		s:Camera(UP * CFrame.lookAt(Vector3.new(4.5, 5.5, 9), Vector3.new(4, 4.2, -4)), 42)
		s:Step(0.1)
		s:Shot(world .. "_close")
		s:Camera(UP * CFrame.lookAt(Vector3.new(14, -34, 34), Vector3.new(0, -4, 0)), 60)
		s:Step(0.1)
		s:Shot(world .. "_below")
		folder:Destroy()
		folder = plain(world)
		s:Camera(FRONT, 30)
		s:Step(0.1)
		s:Shot(world .. "_plain")
		folder:Destroy()
	end
end
