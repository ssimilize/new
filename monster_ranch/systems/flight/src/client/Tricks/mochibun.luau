-- Cloud. Pillow, blanket, good night. She snores so softly that time does not dare to go on.
return {
	seconds = 1.6,
	show = function(s)
		s.y = 0.05 + 0.012 * math.sin(s.t * 5)
		if s:Past(0) then
			s:Do("yawn", { seconds = 0.5 })
			s:Sound("yawn", 1.2)
		elseif s:Past(0.5) then
			s:Do("sleep")
			s:Mood("sleepy")
			s:Sky(0.7)
		elseif s:Past(1.4) then
			s:Do("hop")
			s:Mood("happy")
		end
		local down = s:Ramp(0.35, 0.6) - s:Ramp(1.38, 1.5)
		s.lift = -0.1 * down
		for index = 1, s:By(1, 1, 3, 5) do
			local place = index - (s:By(1, 1, 3, 5) + 1) / 2
			s:Toy(
				"pillow" .. index,
				"pillow",
				s:Her(place * 0.5, -0.55 - s.lift - math.abs(place) * 0.07, 0.05 - math.abs(place) * 0.1)
					* CFrame.Angles(0.15, 0, place * 0.12),
				0.95
			)
		end
		if s.t > 0.55 and s.t < 1.4 then
			local breath = math.sin((s.t - 0.55) * 9)
			s:Toy(
				"snot",
				"bubble",
				CFrame.new(s:Mouth()) * s.eye.Rotation * CFrame.new(-s.side * s.tall * 0.1, 0, s.tall * 0.12),
				0.2 + 0.1 * breath
			)
			if s:Every(0.22) then
				s:Burst("zzz", s:Her(-0.25, 0.4, 0.3), s.tall / 8)
			end
		end
		if s.k == 1 and s:Past(1.38) then -- she falls out of bed
			s:Sound("bump", 1.4)
			s:Do("tumble")
		end
	end,
	gift = function(s, t)
		s:Put(
			"pillow",
			"flight/pillow",
			CFrame.new(s:Child()) * s.eye.Rotation * CFrame.new(0, -1.5 + 0.12 * math.sin(t * 3), -0.6),
			1.1
		)
		s:Loop("sleep", "zzz", 0.9, s.light)
	end,
}
