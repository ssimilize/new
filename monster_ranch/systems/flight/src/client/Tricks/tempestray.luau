-- Bolt. Thunder has a cord like a bedroom lamp. She pulls it. A baby gets the rain.
return {
	seconds = 1.45,
	show = function(s)
		s.y = -0.03
		local pull = s:Ramp(0.3, 0.45) - s:Ramp(0.5, 0.62)
		s.lift = -0.16 * pull
		s.pitch = 10 * pull
		local cloud = s:Her(0, 0.72 - s.lift + 0.02 * math.sin(s.t * 9), -0.1)
		s:Toy(
			"cloud",
			"thundercloud",
			cloud * CFrame.Angles(0, 0, 0.12 * math.sin(s.t * 50) * s:Hump(0.45, 0.9)),
			0.62
		)
		s:Toy("cord", "cord", s:Her(0.3, 0.42 - s.lift - 0.2 * pull, 0.25), 0.36)
		if s:Past(0) then
			s:Do("stretch")
		elseif s:Past(0.5) then
			s:Sound("tap")
			if s.k == 1 then
				s:Do("shiver")
				s:Mood("sad")
			else
				s:Do("proud")
				s:Sound("thunder", 1, 0.8)
				s:Kick(8)
				s:Sky()
			end
		end
		if s.t > 0.5 and s.t < 1.3 then
			if s.k == 1 then
				if s:Every(0.12) then
					s:Burst("splash", s:Her(0, 0.35, 0.3), 0.5, Color3.fromRGB(111, 183, 255))
				end
			else
				for index = 1, s:By(1, 2, 4, 6) do
					local x = (index - (s.k + 1) / 2) * 0.3
					local from = cloud * Vector3.new(x * s.tall * 0.6, -s.tall * 0.18, 0)
					s:Bolt(
						"bolt" .. index,
						from,
						s:Her(x * 2, -0.75, 0).Position,
						s.tall * 0.14,
						s.tall * 0.03,
						if index % 2 == 0 then s.light else s.glow,
						6
					)
				end
			end
		end
	end,
	-- Lightning from above strikes one thing on the way after the other.
	gift = function(s, t)
		for index = 1, 3 do
			local ahead = 0.62 - (t * 1.6 + index / 3) % 1 * 0.55
			local at = s:Line(ahead)
			s:Bolt(
				"strike" .. index,
				at + s.eye.UpVector * 16,
				at,
				2.4,
				s:By(0.3, 0.4, 0.5, 0.62),
				if index == 2 then s.light else s.glow,
				5
			)
		end
		s:Bolt("tow", s:Child(), s:Line(0.3), 0.8, 0.3, s.light, 4)
	end,
}
