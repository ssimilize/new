-- Comet. Dragons learn to breathe fire with chilli. One bite, red ears, steam... FIRE.
return {
	seconds = 1.6,
	show = function(s)
		local eaten = s:Ramp(0.05, 0.32)
		if eaten < 1 then
			local from = s:Her(-0.7, 0.75, 0.6)
			local at = from.Position:Lerp(s:Mouth(), eaten)
				+ s.eye.UpVector * math.sin(eaten * math.pi) * s.tall * 0.25
			s:Toy("chilli", "chilli", CFrame.new(at) * s.eye.Rotation * CFrame.Angles(0, 0, s.t * 14), 0.42)
		elseif s:Past(0.32) then
			s:Drop("chilli")
			s.critter:Gulp(1.4)
			s:Sound("gulp")
			s:Do("shake", { seconds = 0.5 })
		end
		local red = s:Ramp(0.4, 0.75) * (1 - s:Ramp(1.2, 1.5))
		s.rim.FillColor = Color3.fromRGB(255, 60, 30)
		s.rim.FillTransparency = 1 - 0.55 * red
		if s.t > 0.4 and s.t < 0.8 then
			s.roll = math.sin(s.t * 70) * 5 * red
			if s:Every(0.12) then
				s:Burst("smoke", s:Her(0.25, 0.5, 0), s.tall / 16, Color3.new(1, 1, 1))
				s:Burst("smoke", s:Her(-0.25, 0.5, 0), s.tall / 16, Color3.new(1, 1, 1))
			end
		end
		if s:Past(0.8) then
			s:Do("yawn", { seconds = 0.8 })
			s:Squash(-0.3)
			s:Kick(9)
			s:Shake(0.3)
			s:Sky()
		end
		if s.t > 0.8 and s.t < 1.35 then
			if s:Every(0.1) then
				s:Burst("comet", s:Mouth(), if s.k == 1 then 0.35 else s.tall / 10)
			end
			if s.k > 1 then
				local points = {}
				for index = 0, 4 do
					points[index + 1] = s:Mouth()
						+ s.eye:VectorToWorldSpace(
								Vector3.new(
									-s.side * index * 0.2,
									0.02 * index + 0.05 * math.sin(s.t * 40 + index * 2),
									0.12 * index
								)
							)
							* s.tall
				end
				s:Rope("flame", points, s.tall * 0.09, s.glow)
			end
		end
	end,
	-- Paper lanterns rise around the child, one for each half second of fire.
	gift = function(s, t)
		local child = s:Child()
		for index = 1, s:By(2, 3, 4, 5) do
			local a = t * 2.2 + index * 2 * math.pi / s:By(2, 3, 4, 5)
			local at = child
				+ s.eye:VectorToWorldSpace(
					Vector3.new(math.cos(a) * 4.4, math.sin(a * 2) * 0.8 + 1, math.sin(a) * 2)
				)
			s:Put("lantern" .. index, "flight/skylantern", CFrame.new(at) * s.eye.Rotation, 0.42)
		end
	end,
}
