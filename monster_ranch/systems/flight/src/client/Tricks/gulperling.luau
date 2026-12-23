-- Black hole. Dinner. The stars come as spaghetti, and she has excellent table manners until the burp.
return {
	seconds = 1.6,
	show = function(s)
		if s:Past(0) then
			s:Do("yawn", { seconds = 1.15 })
			s:Mood("excited")
		end
		s:Toy(
			"fork",
			"fork",
			s:Her(-0.55, -0.1 + 0.04 * math.sin(s.t * 20), 0.5) * CFrame.Angles(0, 0, -0.3),
			0.5
		)
		if s.t < 1.05 then
			for index = 1, s:By(1, 2, 3, 5) do
				local points = {}
				local a = index * 1.3 + 2.4
				for step = 0, 5 do
					local far = step / 5
					local wave = math.sin(s.t * 22 - step * 1.6 + index) * 0.1 * far
					points[step + 1] = s:Mouth()
						+ s.eye:VectorToWorldSpace(
								Vector3.new(
									-s.side * far * (0.7 + 0.1 * index),
									(math.sin(a) * 0.6 + wave) * far + wave,
									0.15
								)
							)
							* s.tall
							* (1 - 0.35 * s:Ramp(0.6, 1.05))
				end
				s:Rope("noodle" .. index, points, s.tall * 0.022, if index % 2 == 0 then s.light else s.glow)
				if index == 1 and s:Every(0.16) then
					s:Burst("sparkle", points[6], s.tall / 16, Color3.fromRGB(255, 216, 74))
				end
			end
			if s:Every(0.18) then
				s:Sound("gulp", 1.3, 0.4)
				s:Squash(0.1)
			end
		elseif s:Past(1.05) then
			s:Do("bump")
			s:Sound("burp", if s.k == 1 then 1.6 else 0.8)
			s:Burst("poof", s:Mouth(), s.tall / 11)
			s:Burst("bubbles", s:Mouth(), s.tall / 9)
			s:Shake(0.4)
			s:Kick(6)
			s:Sky()
		end
	end,
	gift = function(s, t)
		local at = s:Way(24, 0, 5.5)
		local bite = 1 + 0.16 * math.abs(math.sin(t * 10))
		s:Put("maw", "flight/maw", at * CFrame.Angles(0, 0, t * 2), s:By(0.9, 1.1, 1.3, 1.6) * bite)
	end,
	drain = function(s)
		return s:Way(24, 0, 5.5)
	end,
}
