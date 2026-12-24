-- What the steps leave standing, and six pieces guests of the week bring, side by side on bare ground. python tools/shot.py home/gains --strip 2
return function(s)
	local Kit = s.Core.World.Kit
	local replicated = game:GetService("ReplicatedStorage")
	local Rig = require(replicated.Systems.Decor.Rig)
	local Decor = require(replicated.Content.Decor)
	local floor = Instance.new("Part")
	floor.Size, floor.Color, floor.Anchored = Vector3.new(400, 1, 400), Color3.fromRGB(110, 190, 90), true
	floor.CFrame, floor.Parent = CFrame.new(0, -0.5, 0), workspace
	local names = {}
	for _, id in { "bell", "bell_cup", "flag", "little", "gate", "box", "beacon", "hem" } do
		table.insert(names, "toon/home_" .. id)
	end
	local rows, stuffs = {}, { "jelly", "plush", "clay" }
	for _, row in Decor.List do
		if row.world == "toon" and row.hearts > 0 and #rows < 6 then
			table.insert(rows, row)
		end
	end
	for index, row in rows do
		for _, part in row.parts do
			table.insert(names, Rig.Recipe(row, part) .. "@" .. stuffs[(index - 1) % 3 + 1])
		end
	end
	Kit:Ready(names, 90)
	local function put(id, x, y, z)
		return Kit:Put("toon/home_" .. id, CFrame.new(x, y, z), {})
	end
	put("gate", 0, 0, 0)
	Kit:Put("toon/home_flag", CFrame.new(-10.5, 0, -1), { scale = 1.7 })
	put("bell", 5.4, 0, -5)
	put("bell_cup", 5.4, 6.1, -5)
	put("box", -5.4, 0, -5)
	put("little", 15, 0, 4)
	put("beacon", 11, 5, 0)
	put("hem", 0, 0, -41.6)
	for index, row in rows do
		local at = CFrame.new((index - 3.5) * 13, 0, 80)
		for _, part in row.parts do
			local rest = Rig.Rest(part)
			Kit:Put(
				Rig.Recipe(row, part) .. "@" .. stuffs[(index - 1) % 3 + 1],
				at * rest,
				{ scale = part[8] or 1 }
			)
		end
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 11, 34), Vector3.new(0, 7, 0)), 55)
	s:Step(1 / 60)
	s:Shot("gate")
	s:Camera(CFrame.lookAt(Vector3.new(0, 20, 122), Vector3.new(0, 3, 80)), 60)
	s:Step(1 / 60)
	s:Shot("pieces")
end
