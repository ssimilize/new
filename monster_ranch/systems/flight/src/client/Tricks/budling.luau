-- Updraft. She wants to blow a dandelion. Ah... ah... TSCHI. The seeds take everybody along.
return {
	seconds = 1.5,
	gust = "flight/halo",
	show = function(s)
		if s:Past(0) then
			s:Do("sneeze", { quiet = true, seconds = 1.15 })
		end
		local gone = s:Ramp(0.62, 0.68)
		s.pitch = -14 * s:Hump(0, 0.66) + 16 * s:Hump(0.62, 0.95)
		local flower = s:Her(-0.45, -0.12, 0.4)
		s:Toy("flower", "dandelion", flower * CFrame.Angles(0, 0, 0.2 + 0.6 * gone), 0.62 * (1 - 0.6 * gone))
		if s:Past(0.64) then
			s:Burst("feathers", flower, s.tall / 6, s.light)
			s:Burst("petals", s:Mouth(), s.tall / 7)
			s:Kick(7)
			s:Sky()
			if s.k == 1 then -- it is a big sneeze for a small rabbit
				s.kicked = true
			end
		end
		if s.kicked then
			local u = s:Ramp(0.64, 1.1)
			s.x = s.home + 0.2 * u
			s.roll = -360 * u
		end
		if s.t > 0.64 then
			local count = s:By(3, 5, 7, 10)
			local u = s.t - 0.64
			for index = 1, count do
				local a = index * 2.4
				local far = u * (0.8 + index % 3 * 0.25)
				local at = flower
					* CFrame.new(
						math.cos(a) * far * s.tall,
						(0.35 + math.sin(a) * 0.4 + u * 0.5) * s.tall * u,
						0
					)
				s:Toy(
					"seed" .. index,
					"seed",
					at * CFrame.Angles(0, u * 4 + a, math.sin(u * 6 + a) * 0.4),
					0.42
				)
			end
		end
	end,
	gift = function(s)
		s:Loop("petals", "petals", 1.6)
	end,
}
