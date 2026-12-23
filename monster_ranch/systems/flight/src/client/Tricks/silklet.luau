-- Big rings. She knits. Round and round she goes with her thread, and every hoop gets one more row. The mega knits a sweater for the sky.
return {
	seconds = 1.5,
	show = function(s)
		local count = s:By(2, 3, 4, 6)
		if s:Past(0) then
			s:Do("proud")
			s:Mood("happy")
		end
		local u = s:Ramp(0, 0.9)
		s.yaw = -24 + 360 * (1 - (1 - u) ^ 2) * s:By(1, 1, 2, 2)
		for index = 1, count do
			local part = math.clamp(u * count - index + 1, 0, 1)
			if part > 0 then
				local points = {}
				local radius = (0.38 + 0.13 * index) * s.tall
				for step = 0, 10 do
					local a = step / 10 * 2 * math.pi * part + index * 0.7 + s.t
					points[step + 1] = s:Her(0, 0.02 * index, 0)
						* Vector3.new(
							math.cos(a) * radius,
							math.sin(a) * radius * 0.9,
							math.sin(a * 2) * s.tall * 0.05
						)
				end
				s:Rope("thread" .. index, points, s.tall * 0.02, if index % 2 == 0 then s.light else s.glow)
			end
		end
		if s:Past(1.05) then
			if s.k == 1 then -- all in knots
				s:Do("tumble")
				s:Mood("scared")
			else
				s:Do("proud")
				s:Burst("sparkle", s:Her(0, 0, 0.3), s.tall / 7)
				s:Sky()
			end
			s:Sound("chain")
		end
	end,
	-- A thread runs from the child to the hoops ahead.
	gift = function(s, t)
		local points = { s:Child() }
		for index = 1, 4 do
			points[index + 1] = s:Line(index * 0.18) + s.eye.UpVector * (0.7 * math.sin(t * 8 + index * 2))
		end
		s:Rope("thread", points, 0.2, s.glow)
	end,
}
