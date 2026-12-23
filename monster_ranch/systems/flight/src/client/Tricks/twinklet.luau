-- Bloom. A pinch of star dust from the shaker. Some of it goes up her nose.
return {
	seconds = 1.5,
	show = function(s)
		local shake = math.abs(math.sin(s.t * 13))
		if s:Past(0) then
			s:Do("hop")
			s:Mood("happy")
		end
		if s.t < 0.95 then
			s:Toy(
				"shaker",
				"shaker",
				s:Her(-0.62, 0.42 + 0.14 * shake, 0.3) * CFrame.Angles(0, 0, math.pi - 0.45 * s.side),
				0.5
			)
			if s:Every(0.12) then
				s:Burst("sparkle", s:Her(-0.6, 0.05, 0.2), s.tall / 14)
				s:Sound("tick", 1.6, 0.5)
			end
		end
		s.pitch = -12 * s:Hump(0.55, 0.98) + 16 * s:Hump(0.95, 1.2)
		if s:Past(0.6) then
			s:Do("sneeze", { seconds = 0.7 })
		elseif s:Past(0.95) then
			s:Drop("shaker")
			s:Burst("stars", s:Mouth(), s.tall / 6)
			s:Burst("sparkle", s:Her(-0.6, 0, 0.2), s.tall / 9)
			s:Kick(8)
			s:Sky()
			s.blown = if s.k == 1 then 1 else 0.25
		end
		if s.blown then
			s.x = s.home + 0.14 * s.blown * s:Ramp(0.95, 1.15)
			s.roll = -200 * s.blown * s:Ramp(0.95, 1.4)
		end
		if s.t > 0.95 then
			for index = 1, s:By(2, 4, 7, 11) do
				local a = index * 2.4
				local u = s:Ramp(0.95, 1.35)
				local at =
					s:Her(-0.25 + math.cos(a) * u * (0.6 + index * 0.05), 0.1 + math.sin(a) * u * 0.75, 0.3)
				s:Put("star" .. index, "flight/star", at * CFrame.Angles(0, s.t * 6 + a, 0), s.tall * 0.05)
			end
		end
	end,
	haloColour = Color3.fromRGB(255, 240, 160),
	gift = function(s)
		s:Loop("dust", "sparkle", 1.4)
	end,
}
