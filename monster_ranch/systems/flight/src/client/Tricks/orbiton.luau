-- Lasso. Saturn has a ring; she has a hula hoop. Hips, hips, hips, and off it flies.
return {
	seconds = 1.5,
	show = function(s)
		if s:Past(0) then
			s:Do("dance")
			s:Mood("happy")
		end
		local hoops = s:By(1, 1, 2, 4)
		local throw = s:Ramp(0.9, 1.25)
		local a = s.t * 15
		s.x = s.home + 0.018 * math.cos(a)
		s.roll = 7 * math.sin(a)
		for index = 1, hoops do
			local fall = if s.k == 1 then s:Ramp(0.75, 1) else 0
			local waist = s:Her(
				0.06 * math.cos(a + index),
				0.12 * (index - 1) - 0.24 - 0.35 * fall,
				0.06 * math.sin(a)
			) * CFrame.Angles(
				math.pi / 2 - 0.2 + 0.16 * math.sin(a + index),
				0.16 * math.cos(a + index),
				a
			)
			if s.k > 1 and throw > 0 then
				waist = waist:Lerp(CFrame.new(s:Line(0.3)) * s.eye.Rotation, throw)
			end
			s:Toy(
				"hoop" .. index,
				"hula",
				waist,
				(1 + 0.12 * index) * (1 - 0.6 * (if s.k > 1 then throw else 0)),
				if index % 2 == 0 then Color3.fromRGB(255, 216, 74) else nil
			)
		end
		if s:Past(0.9) then
			if s.k == 1 then
				s:Sound("clink")
				s:Do("shy")
			else
				s:Do("hop")
				s:Sound("whoosh")
				s:Kick(6)
				s:Sky()
			end
		end
	end,
	-- Hoops of her own circle the hoops ahead and bring them in.
	gift = function(s, t, left)
		for index = 1, 3 do
			if index <= left then
				s:Hoop(
					"orbit" .. index,
					CFrame.new(s:Line(0.22 * index))
						* s.eye.Rotation
						* CFrame.Angles(1.1 * math.sin(t * 5 + index), t * 4, 0),
					4.4,
					0.2,
					if index % 2 == 0 then s.light else s.glow,
					12
				)
			else
				s:Drop("orbit" .. index)
			end
		end
		s:Rope("rope", { s:Child(), s:Line(0.22) }, 0.16, s.light)
	end,
}
