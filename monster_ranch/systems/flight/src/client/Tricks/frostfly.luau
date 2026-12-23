-- Cloud. Freeze! Everybody stands still. She too. Only her eyes still move, left, right.
return {
	seconds = 1.55,
	show = function(s)
		local ice = s:Ramp(0.35, 0.45)
		if s:Past(0) then
			s:Do("cheer", { seconds = 0.35 })
		elseif s:Past(0.35) then
			s.critter:Stop()
			s:Mood("scared")
			s:Sound("shatter", 1.4)
			s:Burst("snow", s:Her(0, 0, 0.3), s.tall / 6)
			s:Burst("sparkle", s:Her(0, 0, 0.3), s.tall / 7, s.light)
			s:Kick(-5)
			s:Sky(1, s.light)
		elseif s:Past(1.3) then
			s:Drop("cube")
			s:Burst("shatter", s:Her(0, 0, 0.3), s.tall / 6, Color3.fromRGB(191, 234, 255))
			s:Sound("clink", 1.2)
			s:Do("shiver")
			s:Mood("happy")
		end
		if s.t > 0.35 and s.t < 1.3 then
			local crack = if s.t > 1.1 then math.sin(s.t * 80) * 0.04 else 0
			s:Toy(
				"cube",
				"icecube",
				s:Her(0, 0, 0) * CFrame.Angles(0, 0.25 * s.side, crack),
				1.12 * ice + 0.05
			)
			s.yaw = -10
			s:Look(s:Her(if s.t % 0.5 < 0.25 then -3 else 3, 0, 3).Position)
		else
			s:Look(nil)
		end
		for index = 1, s:By(1, 3, 6, 10) do
			local a = index * 2.4 + 0.5
			local far = (0.75 + 0.06 * index) * s:Ramp(0.35, 0.6)
			s:Toy(
				"flake" .. index,
				"flake",
				s:Her(math.cos(a) * far, math.sin(a) * far * 0.85, -0.2) * CFrame.Angles(0, 0, s.t * 0.5 + a),
				0.24
			)
		end
	end,
	gift = function(s, t)
		for index = 1, 4 do
			local a = t * 0.8 + index * math.pi / 2
			s:Put(
				"flake" .. index,
				"flight/flake",
				CFrame.new(s:Child())
					* s.eye.Rotation
					* CFrame.new(math.cos(a) * 4, math.sin(a) * 3.2, -1)
					* CFrame.Angles(0, 0, -a),
				0.4
			)
		end
		s:Loop("snow", "snow", 1)
	end,
}
