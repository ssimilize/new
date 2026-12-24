-- What the nine crafts look like on their own families: the yardstick for every stuff.
return function(s)
	local C = s.Core.Critters
	local list = {
		"staticat",
		"bubblin",
		"orbiton",
		"mochibun",
		"lodebug",
		"mossbun",
		"wyrmlet",
		"cindlet",
		"gravitoad",
	}
	for i, line in list do
		local pet = C.New({ line = line, form = 3, size = 5, still = true, detail = "full" })
		local c, r = (i - 1) % 5, (i - 1) // 5
		pet:Place(
			CFrame.new(c * 7.5, 0, -r * 0) * CFrame.new(0, r * 8, -r * 4) * CFrame.Angles(0, math.pi + 0.4, 0)
		)
	end
	s:Camera(CFrame.lookAt(Vector3.new(15, 9, 44), Vector3.new(15, 6, 0)), 30)
	s:Step(4)
	s:Shot("native")
	local Players = game:GetService("Players")
	local Critters = Players.LocalPlayer.PlayerScripts.Core.Critters
	local Unpack, Shapes = require(Critters.Unpack), require(Critters.Shapes)
	for _, line in list do
		local store = game:GetService("ReplicatedStorage").Content.pets[line]
		local rig = Shapes.rig(line, "3")
		local found = {}
		for _, p in store:GetChildren() do
			if string.match(p.Name, "^3%-") then
				table.insert(found, p)
			end
		end
		if #found > 0 then
			local out = {}
			for _, one in Unpack.parts(Unpack.open(found)) do
				table.insert(
					out,
					string.format(
						"%s%s c%d t%d w%d",
						one.name,
						one.rigid and "*" or "",
						#one.places,
						one.triangles,
						one.width
					)
				)
			end
			print(line, table.concat(out, " | "))
		else
			print(line, "none")
		end
	end
end
