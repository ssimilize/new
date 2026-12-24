-- The nine baths, each in the light of its land, and then things of the meadow made of the other eight stuffs.
--		python tools/line.py stuff + shot stuffs_things --strip 4 --size 568x320 --scale 1 --out build/shots/things
return function(s)
	local Kit = s.Core.World.Kit
	local Sizes = require(game:GetService("ReplicatedStorage").Systems.Land.Sizes) :: any
	local WORLDS = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
	local OTHERS = { "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }
	local THINGS = { "cottage", "decor_snail", "decor_fountain", "decor_swing", "decor_piano" }
	local folder

	local function clean()
		if folder then
			for _, thing in folder:GetChildren() do
				Kit:Drop(thing)
			end
			folder:Destroy()
		end
		folder = Instance.new("Folder")
		folder.Parent = workspace
	end
	local function ready(names)
		if not Kit:Ready(names, 60) then
			print("not everything came:", table.concat(names, ", "))
		end
		s:Step(0.3)
	end

	for _, world in WORLDS do
		clean()
		s.Core.Stage.World(world, 0)
		local name = world .. "/bath"
		Kit:Put(name, CFrame.new(), { parent = folder })
		s:Camera(CFrame.lookAt(Vector3.new(14, 24, 44), Vector3.new(0, 2, 0)), 46)
		ready({ name })
		s:Shot("bath " .. world)
	end

	s.Core.Stage.World("toon", 0)
	for _, stuff in OTHERS do
		clean()
		local names, x = {}, 0
		for _, thing in THINGS do -- side by side, however wide each of them is
			local name, size = "toon/" .. thing .. "@" .. stuff, Sizes["toon/" .. thing]
			local scale = 11 / math.max(size[1], size[2])
			local wide = size[1] * scale
			Kit:Put(
				name,
				CFrame.new(x + wide / 2 - 25, -size[4] * scale, 0) * CFrame.Angles(0, -0.4, 0),
				{ parent = folder, scale = scale }
			)
			table.insert(names, name)
			x += wide + 1.5
		end
		ready(names)
		s:Camera(CFrame.lookAt(Vector3.new(0, 11, 46), Vector3.new(-2, 4.5, 0)), 40)
		s:Step(0.4)
		s:Shot("things " .. stuff)
	end
end
