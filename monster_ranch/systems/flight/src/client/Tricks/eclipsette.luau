-- Bolt. She pushes the moon in front of the sun, puts her sunglasses on, and lets the last ray out. Too cool to look.
return {
	seconds = 1.5,
	show = function(s)
		local over = s:Ramp(0.05, 0.55)
		local back = s:Her(0, 0.42, -0.7)
		if s.t < 1.3 then
			s:Toy("sun", "sunball", back * CFrame.Angles(0, 0, s.t), 1.1)
			s:Toy(
				"moon",
				"eclipse",
				back * CFrame.new((1 - over) * s.tall * 1.3 * s.side, 0, s.tall * 0.5),
				1.02
			)
		end
		if s:Past(0) then
			s:Do("proud")
		end
		if s.t > 0.5 then
			local drop = s:Ramp(0.5, 0.72)
			s:Toy("shades", "shades", s:Eyes(0.1, (1 - drop) * 0.7), s:By(0.62, 0.5, 0.44, 0.4))
		end
		if s:Past(0.72) then
			s:Do("wave")
			s:Squash(0.12)
			s:Sound("clink")
			s:Burst("stars", back, s.tall / 6, s.light)
			s:Sky(1, s.glow)
		end
		if s.t > 0.72 and s.t < 1.3 then
			for index = 1, s:By(2, 4, 6, 9) do
				local a = index / s:By(2, 4, 6, 9) * 2 * math.pi + s.t * 0.8
				local far = (0.75 + 0.6 * s:Ramp(0.72, 1)) * s:By(0.8, 0.9, 1, 1.2)
				local from = back * Vector3.new(math.cos(a), math.sin(a), 0) * 1
				local axis = back:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a), 0)) * s.tall
				s:Rope(
					"ray" .. index,
					{ from + axis * 0.55, back.Position + axis * far },
					s.tall * 0.035,
					s.glow
				)
			end
		end
	end,
	-- One straight ray of gold, and black suns along it.
	gift = function(s, t)
		local points = { s:Child() }
		for index = 1, 5 do
			points[index + 1] = s:Line(index * 0.14)
		end
		s:Rope("ray", points, s:By(0.34, 0.44, 0.56, 0.7) * (1 + 0.2 * math.sin(t * 30)), s.glow)
		s:Put("lead", "flight/eclipse", CFrame.new(points[6]) * s.eye.Rotation, 1.1)
	end,
}
