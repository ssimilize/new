-- Bloom. A watering can for stars. Water them and they flower. A baby waters herself.
return {
	seconds = 1.55,
	show = function(s)
		if s:Past(0) then
			s:Do("wave", { seconds = 0.8 })
			s:Mood("happy")
		end
		local pour = s:Ramp(0.15, 0.4)
		local can = if s.k == 1 then s:Her(0.1, 0.78, 0.25) else s:Her(-0.42, 0.62, 0.3)
		local tilt = 0.85 * pour + 0.08 * math.sin(s.t * 14)
		s:Toy("can", "can", can * CFrame.Angles(0, if s.side > 0 then math.pi else 0, -tilt), 0.42)
		local spout = can * CFrame.new(-s.side * s.tall * 0.3, -s.tall * 0.12, 0)
		if s.t > 0.35 and s.t < 1.2 then
			for index = 1, s:By(2, 3, 5, 7) do
				local u = (s.t * 3 + index / s:By(2, 3, 5, 7)) % 1
				local from = spout * CFrame.new((index % 3 - 1) * s.tall * 0.07, -u * s.tall * 0.7, 0)
				s:Rope(
					"rain" .. index,
					{ from.Position, from * Vector3.new(0, -s.tall * 0.1, 0) },
					s.tall * 0.022,
					s.glow
				)
			end
			if s:Every(0.15) then
				s:Burst("splash", spout * CFrame.new(0, -s.tall * 0.7, 0), s.tall / 12)
			end
		end
		if s:Past(0.55) then
			if s.k == 1 then
				s:Do("shake")
				s:Mood("sad")
			else
				s:Sound("chain")
				s:Kick(5)
				s:Sky()
			end
		end
		if s.t > 0.5 then
			for index = 1, s:By(1, 2, 3, 5) do
				local open = s:Ramp(0.5 + index * 0.07, 0.8 + index * 0.07)
				local at = if s.k == 1
					then s:Her(0, 0.62, 0.15)
					else spout * CFrame.new(
						s.side * (index - 1.2) * s.tall * 0.24,
						-s.tall * (0.72 + 0.1 * (index % 2)),
						index % 2 * 0.1 * s.tall
					)
				s:Toy("flower" .. index, "flower", at * CFrame.Angles(0, 0, s.t + index), 0.04 + 0.2 * open)
			end
			if s:Past(1.1) then
				s:Do("cheer")
				s:Mood("happy")
			end
		end
	end,
	haloColour = Color3.fromRGB(157, 210, 255),
	gift = function(s)
		s:Loop("drops", "bubbles", 0.8)
	end,
}
