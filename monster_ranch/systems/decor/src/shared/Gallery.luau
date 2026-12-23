-- The galleries of preview/decor_<world>: every piece of a world on grass, three to a picture, a player beside them.
local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Rig = require(script.Parent.Rig)

return function(s: any, world: string, only: string?)
	local Kit = s.Core.World.Kit
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(400, 2, 400), Vector3.new(0, 299, 0)
	ground.Color, ground.Material = Color3.fromHex("8EDB6A"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	s.Core.Stage.World("toon", 0)
	local rows = {}
	for _, row in Decor.List do
		if row.world == world and (not only or string.find(only, row.id, 1, true)) then
			table.insert(rows, row)
		end
	end
	for first = 1, #rows, 3 do
		local made, names, label = {}, {}, {}
		local width, tall = 0, 9
		for i = first, math.min(first + 2, #rows) do
			width += rows[i].size * 2 + 1
			for _, part in rows[i].parts do
				tall = math.max(tall, (part[3] or 0) + 4)
			end
			tall = math.max(tall, rows[i].tall or 0)
		end
		local x = -width / 2
		for i = first, math.min(first + 2, #rows) do
			local row = rows[i]
			x += row.size + 0.5
			local things, list = Rig.Put(
				Kit,
				row.id,
				CFrame.new(-x, 300, 0) * CFrame.Angles(0, math.rad(180 - x * 1.2 + 24), 0)
			)
			x += row.size + 0.5
			for _, thing in things do
				table.insert(made, thing)
			end
			table.move(list, 1, #list, #names + 1, names)
			table.insert(label, row.name)
		end
		local avatar = s:Avatar(CFrame.new(width / 2 + 1, 303, -4) * CFrame.Angles(0, math.rad(-20), 0))
		Kit:Ready(names, 60)
		local far = math.max(26, width * 0.92)
		s:Camera(
			CFrame.lookAt(Vector3.new(0, 300 + far * 0.3, -far), Vector3.new(0, 300 + far * 0.16, 0)),
			35
		)
		s:Step(0.2)
		s:Shot(table.concat(label, ", "))
		avatar:Destroy()
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
end
