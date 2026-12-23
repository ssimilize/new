-- Updraft. Her wings are useless, so she brought a fan. It is a strong fan.
return {
	seconds = 1.6,
	show = function(s)
		local power = s:Ramp(0.1, 0.6)
		s.spin = (s.spin or 0) + s.dt * (4 + 46 * power)
		local fan = s:Her(-0.5 - (s.x - s.home) * 0, -0.1, 0.35)
		if s.t < 1.4 then
			local at = s:On(s.home - s:By(0.16, 0.2, 0.24, 0.3), s.y - 0.03)
				* CFrame.new(0, 0, s.tall * 0.4)
				* CFrame.Angles(0, s.side * 0.9, 0)
			s:Toy("fan", "fan", at, 0.62)
			s:Toy("blades", "blades", at * CFrame.Angles(0, 0, s.spin), 0.55)
			fan = at
		end
		if s:Past(0) then
			s:Do("wave", { seconds = 0.6 })
		elseif s:Past(0.55) then
			s:Do("fall")
			s:Mood("scared")
			s:Kick(6)
			s:Sky()
		end
		local blown = s:Ramp(0.55, 0.9) - s:Ramp(1.25, 1.5)
		s.x = s.home + s:By(0.42, 0.2, 0.12, 0.08) * blown
		s.roll = -(s:By(400, 60, 30, 16) * s:Ramp(0.55, 1.2)) * (if s.k == 1 then 1 else blown)
			+ 6 * blown * math.sin(s.t * 40)
		s.lift = 0.12 * blown
		if s.t > 0.3 and s.t < 1.3 and s:Every(0.13) then
			s:Burst("snow", fan * CFrame.new(0, 0, s.tall * 0.2), s.tall / 11)
		end
		if s.t > 0.4 and s.t < 1.3 then
			for index = 1, s:By(3, 4, 5, 7) do
				local u = (s.t * 2.6 + index * 0.37) % 1
				local y = (index / s:By(3, 4, 5, 7) - 0.5) * 0.7
				local a, b = s:Her(-0.4 + u * 1.3, y, 0.3), s:Her(-0.1 + u * 1.3, y + 0.04, 0.3)
				s:Rope("wind" .. index, { a.Position, b.Position }, s.tall * 0.02, s.light)
			end
		end
	end,
	gift = function(s)
		s:Loop("snow", "snow", 1.2)
	end,
}
