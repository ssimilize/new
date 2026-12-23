-- Slam. Snowball! She rolls it, it grows, she cannot let go, and it is a belly flop. The mega brings the avalanche.
return {
	seconds = 1.5,
	show = function(s)
		local grow = s:Ramp(0, 0.7)
		local flop = s:Ramp(0.7, 0.9)
		if s:Past(0) then
			s:Do("bump")
			s:Mood("excited")
		end
		s.roll = 330 * grow * (if s.k == 1 then 1 else 0.2) * (1 - flop)
		s.lift = 0.3 * s:Hump(0.5, 0.92)
		s.pitch = 50 * s:Hump(0.6, 1.2)
		if s.t < 0.88 then
			s:Toy(
				"ball",
				"snowball",
				s:Her(-0.25, -0.35 - s.lift + 0.05 * grow, 0.3) * CFrame.Angles(0, 0, s.t * 9 * s.side),
				0.22 + 0.42 * grow
			)
		elseif s:Past(0.88) then
			s:Drop("ball")
			s:Squash(0.55)
			s:Sound("splat", 0.8)
			s:Burst("snow", s:Her(0, -0.3, 0.3), s.tall / 5, Color3.new(1, 1, 1))
			s:Burst("smack", s:Her(0, -0.3, 0.3), s.tall / 8, s.light)
			s:Kick(9)
			s:Shake(0.5)
			s:Sky()
		elseif s:Past(1.05) then
			s:Do("shake")
			s:Burst("snow", s:Her(0, 0.3, 0.3), s.tall / 7, Color3.new(1, 1, 1))
		end
		if s.t > 0.88 then
			for index = 1, s:By(1, 3, 6, 10) do
				local a = index * 2.4
				local u = s.t - 0.88
				local at = s:Her(
					math.cos(a) * u * 1.6,
					-0.3 + (1.5 * math.abs(math.sin(a)) + 0.4 - 2.8 * u) * u,
					0.4
				)
				s:Toy(
					"flake" .. index,
					"snowball",
					at * CFrame.Angles(u * 5, u * 7, 0),
					if s.k == 1 then 0.3 else 0.16 + 0.05 * (index % 3)
				)
			end
		end
	end,
	gift = function(s, t)
		s:Put(
			"ball",
			"flight/snowball",
			s:Way(9.5, 0, -2.6) * CFrame.Angles(-t * 11, 0, 0),
			s:By(0.4, 0.48, 0.56, 0.66) * (1 + 0.05 * math.sin(t * 20))
		)
		s:Loop("snow", "snow", 1.2, Color3.new(1, 1, 1))
	end,
	shield = function(s, where)
		s:Burst("snow", where, 0.7, Color3.new(1, 1, 1))
		s:Sound("splat", 1.2, 0.8)
	end,
}
