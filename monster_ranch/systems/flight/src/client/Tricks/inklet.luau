-- Copycat. Eight arms, one brush: she paints you, holds the picture up, and puts a moustache on. Nobody will notice.
return {
	seconds = 1.6,
	show = function(s)
		if s:Past(0) then
			s:Do("shake", { seconds = 0.8 })
			s:Burst("paint", s:Her(-0.2, 0.1, 0.3), s.tall / 9)
		end
		local drawn = s:Ramp(0, 0.6)
		local away = s:Ramp(0.85, 1.05)
		local frame = s:Her(-0.2 - 0.2 * away, 0.02 + 0.1 * away, 0.55)
		s:Toy(
			"frame",
			"frame",
			frame * CFrame.Angles(0, 0, 0.1 * math.sin(s.t * 30) * (1 - drawn) + 0.25 * away),
			0.68
		)
		if s.t < 0.6 then
			if s:Every(0.11) then
				local a = s.life * 23
				s:Burst(
					"paint",
					frame * CFrame.new(math.cos(a) * s.tall * 0.25, math.sin(a) * s.tall * 0.25, s.tall * 0.1),
					s.tall / 22,
					if math.sin(a) > 0 then s.glow else s.main
				)
			end
			local brush = frame
				* Vector3.new(
					math.cos(s.t * 26) * s.tall * 0.24,
					math.sin(s.t * 19) * s.tall * 0.24,
					s.tall * 0.1
				)
			s:Rope(
				"brush",
				{ brush, brush + s.eye.RightVector * s.tall * 0.2 * s.side + s.eye.UpVector * s.tall * 0.2 },
				s.tall * 0.035,
				s.glow
			)
		elseif s:Past(0.6) then
			s:Drop("brush")
			s:Do("proud")
			s:Sound("chain")
			s:Burst("chain", frame, s.tall / 9)
			s:Sky()
		end
		if s.t > 0.95 then
			s.yaw = -24 + 20 * s:Ramp(0.95, 1.1)
			s:Toy(
				"disguise",
				"disguise",
				s:Eyes(0.12, 0.5 * (1 - s:Ramp(0.95, 1.12))),
				s:By(0.62, 0.52, 0.46, 0.42)
			)
			if s:Past(1.1) then
				s:Squash(0.12)
			end
		end
	end,
	twin = Color3.fromRGB(63, 224, 197),
	gift = function(s, t)
		if s.use.id == "echo" and t < 0.4 and s:Every(0.1) then
			s:Burst("paint", s:Twin(), 0.7)
		end
	end,
}
