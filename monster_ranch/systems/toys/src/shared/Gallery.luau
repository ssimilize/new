-- The pictures of preview/: recipes in a row on the ranch's lawn, big in the picture. Gallery(s, "toon", "food_apple,food_honey", heads)
-- heads: every hat sits on a plain head of the size it is made for.
return function(s: any, world: string, only: string, heads: boolean?)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toon", 0)
	Kit:Ready({ "toon/lawn", "toon/fence" }, 60)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(600, 2, 600), Vector3.new(0, 298.95, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	Kit:Put("toon/lawn", CFrame.new(0, 299.86, 0))
	for i = -2, 2 do
		Kit:Put("toon/fence", CFrame.new(i * 20, 300, 17) * CFrame.Angles(0, math.pi, 0))
	end
	local names = {}
	for _, name in string.split(only, ",") do
		table.insert(names, world .. "/" .. name)
	end
	Kit:Ready(names, 60)
	local step = if heads then 1.7 else 3
	local x = (#names - 1) / 2 * step
	for index, name in names do
		local at = CFrame.new(x, 300, 0)
			* CFrame.Angles(0, math.rad(180 + (if index % 2 == 1 then 14 else -14)), 0)
		if heads then
			local head = Instance.new("Part")
			head.Shape = Enum.PartType.Ball
			head.Anchored, head.Size, head.CFrame = true, Vector3.one, at * CFrame.new(0, 0.5, 0)
			head.Color, head.Material = Color3.fromHex("E8C9A0"), Enum.Material.SmoothPlastic
			head.Parent = workspace
			at *= CFrame.new(0, 0.96, 0)
		end
		Kit:Put(name, at)
		x -= step
	end
	s:Step(0.3)
	local wide = #names * step
	local high = if heads then 0.95 else 1
	s:Camera(
		CFrame.lookAt(
			Vector3.new(0, 300 + high + wide * 0.22, -wide * 1.02 - 1),
			Vector3.new(0, 300 + high, 0)
		),
		40
	)
	s:Step(0.1)
	s:Shot(only)
end
