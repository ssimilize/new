return function(s)
	local Kit = s.Core.World.Kit
	local x = 0
	for _, name in
		{
			"star",
			"cottage",
			"flowers",
			"sunflower",
			"grove",
			"puffy",
			"cloud",
			"downs_far",
			"lolly",
			"ring",
			"field",
			"mill",
			"bale",
			"stalk",
			"leaf",
			"sheep",
			"duck",
			"snail",
			"carpet_daisy",
			"plaza",
			"molehill",
		}
	do
		local thing = Kit:Put("toon/" .. name, CFrame.new(x, 0, 0), {})
		Kit:Ready({ "toon/" .. name }, 10)
		local size = if thing:IsA("Model") then thing:GetExtentsSize() else thing.Size
		print(
			name,
			thing.ClassName,
			math.floor(size.X * 10) / 10,
			math.floor(size.Y * 10) / 10,
			math.floor(size.Z * 10) / 10
		)
		thing:PivotTo(CFrame.new(x + size.X / 2, 0, 0))
		x += math.min(size.X, 60) + 2
	end
	s:Camera(CFrame.lookAt(Vector3.new(x / 2, 30, x * 0.5), Vector3.new(x / 2, 5, 0)), 70)
	s:Step(0.3)
	s:Shot("things")
end
