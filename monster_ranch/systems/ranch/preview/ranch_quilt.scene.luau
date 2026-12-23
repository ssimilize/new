-- Big Mama asleep under her quilt, from all sides. python tools/shot.py ranch/ranch_quilt --strip 3
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local _, _, _, Ranch =
		home({ pets = { { "staticat", 60 } }, jump = { "staticat" }, open = 1, hours = 0, mama = false })
	local mama = Ranch:_parts().mama
	local bed = mama.bed
	for _, row in
		{
			{ "front", Vector3.new(0, 14, -52) },
			{ "side", Vector3.new(52, 14, -8) },
			{ "back", Vector3.new(-14, 20, 54) },
			{ "half", Vector3.new(34, 24, -38) },
			{ "birds", Vector3.new(24, 24, 20) },
			{ "lawn", Vector3.new(26, 2, -44) },
		}
	do
		s:Camera(bed * CFrame.lookAt(row[2], Vector3.new(0, 12, 0)), 50)
		s:Step(0.3)
		s:Shot(row[1])
	end
end
