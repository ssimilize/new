-- Bloom. She sits in a flowerpot and thinks very hard about spring. POP.
return {
	seconds = 1.5,
	show = function(s)
		s.y = 0.1
		local push = s:Hump(0.15, 0.66)
		if s:Past(0) then
			s:Do("curl", { seconds = 0.6 })
		end
		s:Toy(
			"pot",
			"pot",
			s:Her(0, -0.58 - s.lift, 0.12) * CFrame.Angles(0.2, 0, 0.06 * math.sin(s.t * 50) * push),
			0.85
		)
		local open = s:Ramp(0.6, 0.78)
		s.lift = -0.18 + 0.3 * open - 0.12 * s:Ramp(0.9, 1.1)
		s.roll = math.sin(s.t * 55) * 4 * push
		if s:Past(0.6) then
			s:Do("cheer")
			s:Mood("excited")
			s:Squash(-0.35)
			s:Sound("trick.bloom", 1.2)
			s:Burst("petals", s:Her(0, 0.2, 0.2), s.tall / 6)
			s:Kick(7)
			s:Sky()
		end
		if s.t > 0.6 then
			-- A flower opens behind her like a lion's mane; a baby has a small one on her head.
			if s.k == 1 then
				s:Toy(
					"flower",
					"flower",
					s:Her(0.05, 0.55, 0.1) * CFrame.Angles(0, 0, 0.3 * math.sin(s.t * 9)),
					0.4 * open
				)
			else
				s:Toy(
					"mane",
					"halo",
					s:Her(0, 0.1, -0.35) * CFrame.Angles(0, 0, s.t * 0.7),
					1.35 * open,
					Color3.fromRGB(240, 120, 170)
				)
				s:Toy(
					"mane2",
					"halo",
					s:Her(0, 0.1, -0.45) * CFrame.Angles(0, 0, -s.t * 0.7 + 0.5),
					1.75 * open,
					Color3.fromRGB(240, 196, 90)
				)
			end
			for index = 1, s:By(0, 2, 4, 7) do
				local a = index * 2.4 + 0.4
				s:Toy(
					"small" .. index,
					"flower",
					s:Her(math.cos(a) * (0.75 + index * 0.05), math.sin(a) * 0.7, 0.1)
						* CFrame.Angles(0, 0, a + s.t),
					0.2 * open
				)
			end
		end
	end,
	haloColour = Color3.fromRGB(255, 190, 214),
	gift = function(s, t)
		for index = 1, 3 do
			local a = t * 2 + index * 2.1
			s:Put(
				"flower" .. index,
				"flight/flower",
				CFrame.new(s:Child())
					* s.eye.Rotation
					* CFrame.new(math.cos(a) * 3.4, math.sin(a) * 2.6, 0)
					* CFrame.Angles(0, 0, a),
				0.32
			)
		end
	end,
}
