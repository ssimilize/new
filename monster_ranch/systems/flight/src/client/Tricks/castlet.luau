-- Bubble. A bucket of sand, turned over, a pat on the bottom: a castle. A baby's falls apart. Knights are on their way.
return {
	seconds = 1.55,
	show = function(s)
		local turn = s:Ramp(0.1, 0.4)
		s.y = 0.1
		local spot = s:Her(-0.15, -0.5, 0.45)
		if s:Past(0) then
			s:Do("hop")
		elseif s:Past(0.42) then
			s:Do("bump")
			s:Sound("bump")
			s:Squash(0.25)
			s:Kick(4)
			s:Burst("dust", spot, s.tall / 9, Color3.fromRGB(240, 208, 142))
		end
		if s.t < 0.75 then
			local lift = s:Ramp(0.55, 0.75)
			s:Toy(
				"bucket",
				"bucket",
				spot
					* CFrame.new(0, (0.55 * (1 - turn) + 0.7 * lift) * s.tall, 0)
					* CFrame.Angles(0, 0, math.pi * turn),
				0.5
			)
		end
		if s:Past(0.75) then
			s:Drop("bucket")
			s:Do("proud")
			s:Sound("chain")
			s:Sky()
		end
		if s.t > 0.55 then
			local fall = if s.k == 1 then s:Ramp(1.02, 1.25) else 0
			for index = 1, s:By(1, 1, 3, 5) do
				local place = index - (s:By(1, 1, 3, 5) + 1) / 2
				local at = spot
					* CFrame.new(
						place * s.tall * 0.34,
						-math.abs(place) * s.tall * 0.05,
						math.abs(place) * s.tall * 0.12
					)
				s:Toy(
					"tower" .. index,
					"sandtower",
					at * CFrame.new(0, -fall * s.tall * 0.4, 0) * CFrame.Angles(0, 0, fall * 1.3),
					(if place == 0 then 0.52 else 0.44) * (1 - 0.7 * fall)
				)
			end
			if s.k == 1 and s:Past(1.05) then
				s:Burst("dust", spot, 1, Color3.fromRGB(240, 208, 142))
				s:Do("shy")
				s:Mood("sad")
			end
		end
	end,
	-- Towers stand guard around the child: one for each knock.
	gift = function(s, t, left)
		local count = math.min(4, math.ceil(left))
		local child = CFrame.new(s:Child()) * s.eye.Rotation
		for index = 1, 4 do
			if index <= count then
				local a = t * 2.4 + index / count * 2 * math.pi
				s:Put(
					"guard" .. index,
					"flight/sandtower",
					child * CFrame.new(math.cos(a) * 3.8, math.sin(a) * 0.9 - 0.4, math.sin(a) * 2.6),
					0.55
				)
			else
				s:Drop("guard" .. index)
			end
		end
		s:Hoop("wall", child * CFrame.Angles(1.25, 0, 0), 3.8, 0.16, s.light, 12)
	end,
	shield = function(s, where)
		s:Burst("dust", where, 1.6, Color3.fromRGB(240, 208, 142))
		s:Sound("bump")
	end,
}
