-- Comet. She nearly has it... nearly... her own tail. Round and round until the air burns. Then the world goes round.
return {
	seconds = 1.55,
	show = function(s)
		local u = math.clamp(s.t / 1.05, 0, 1)
		s.yaw = -24 - 360 * s:By(2, 3, 4, 4) * u * u
		s.pitch = 8
		if s:Past(0) then
			s:Do("curl")
			s:Mood("excited")
			s:Loop("fire", "comet", s.tall / 9, nil, "her")
		end
		if s.t < 1.05 then
			for wheel = 1, s:By(1, 1, 2, 3) do
				local a = s.t * (9 + 22 * u) + wheel
				local points = {}
				for index = 0, 6 do
					local b = a - index * 0.3
					local r = 0.62 + 0.14 * wheel
					points[index + 1] = s:Her(
						math.cos(b) * r,
						-0.28 + 0.12 * wheel + math.sin(b) * r * 0.32,
						math.sin(b) * r * 0.6
					).Position
				end
				s:Rope("tail" .. wheel, points, s.tall * 0.05, if wheel == 2 then s.light else s.glow)
			end
		elseif s:Past(1.05) then
			for wheel = 1, 3 do
				s:Drop("tail" .. wheel)
			end
			s:Do("bump")
			s:Burst("comet", s:Her(0, 0, 0.2), s.tall / 8)
			s:Burst("stars", s:Her(0, 0.55, 0.2), s.tall / 9, s.light)
			s:Kick(8)
			s:Sky()
		end
		if s.t > 1.05 then
			s.roll = 12 * math.sin(s.t * 16)
		end
	end,
	gift = function(s, t)
		local points = {}
		local child = s:Child()
		for index = 0, 5 do
			local a = t * 9 - index * 0.35
			points[index + 1] = child
				+ s.eye:VectorToWorldSpace(Vector3.new(math.cos(a) * 3.4, math.sin(a) * 3.4, 0))
		end
		s:Rope("wheel", points, s:By(0.18, 0.24, 0.3, 0.36), s.glow)
	end,
}
