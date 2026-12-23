-- Lasso. A magnet pulls everything. EVERYTHING. (Klonk.) Now she wears a pan.
return {
	seconds = 1.5,
	show = function(s)
		if s:Past(0) then
			s:Do("proud", { seconds = 0.6 })
		end
		local shake = math.sin(s.t * 50) * 0.05
		s:Toy(
			"magnet",
			"magnet",
			s:Her(-0.5, 0.05, 0.45) * CFrame.Angles(0, 0, math.pi / 2 * s.side + shake),
			0.6
		)
		for index = 1, s:By(1, 2, 3, 4) do
			local u = (s.t * 2.2 + index / 4) % 1
			s:Hoop(
				"pull" .. index,
				s:Her(-0.75 - 0.5 * (1 - u), 0.05, 0.45) * CFrame.Angles(0, 1.1, 0),
				s.tall * (0.12 + 0.2 * (1 - u)),
				s.tall * 0.022,
				if index % 2 == 0 then s.light else s.glow,
				8
			)
		end
		local hit = 0.6
		local fly = math.clamp(s.t / hit, 0, 1) ^ 2
		if s.t < hit then
			s:Toy(
				"pan",
				"pan",
				s:Her(-1.4 + 1.4 * fly, 0.75 - 0.2 * fly, 0.3) * CFrame.Angles(0, 0, s.t * 16),
				0.6
			)
		else
			s:Toy(
				"pan",
				"pan",
				s:Head(0.04)
					* CFrame.Angles(
						0.2,
						0,
						math.pi + 0.15 + 0.1 * math.sin(s.t * 40) * (1 - s:Ramp(hit, hit + 0.4))
					),
				0.6
			)
		end
		if s:Past(hit) then
			s:Sound("clink", 0.7, 1)
			s:Squash(0.4)
			s:Mood("scared")
			s:Burst("dizzy", s:Head(0.15), s.tall / 9)
			s:Kick(7)
			s:Sky()
		elseif s:Past(hit + 0.35) then
			s:Do("wave")
		end
		if s.k >= 3 and s.t > 0.2 then
			local more = { "fork", "can", "watch", "bucket", "boot" }
			for index = 1, s:By(0, 0, 2, 4) do
				local u = math.clamp((s.t - 0.2 - index * 0.12) / 0.5, 0, 1) ^ 2
				local a = index * 1.5 + 0.6
				local at = s:Her(
					(1 - u) * -1.5 - 0.5 + math.cos(a) * 0.22,
					0.05 + math.sin(a) * (0.25 + 0.8 * (1 - u)),
					0.5
				)
				s:Toy("junk" .. index, more[index], at * CFrame.Angles(0, 0, a + (1 - u) * 9), 0.3)
			end
		end
	end,
	gift = function(s, _, left)
		local child = s:Child()
		s:Put(
			"magnet",
			"flight/magnet",
			CFrame.new(child) * s.eye.Rotation * CFrame.new(0, 2.7, -1) * CFrame.Angles(-0.9, 0, 0),
			0.5
		)
		for index = 1, 3 do
			if index <= left then
				s:Bolt(
					"pull" .. index,
					child,
					s:Line(0.22 * index),
					0.8,
					0.2,
					if index % 2 == 0 then s.light else s.glow,
					3
				)
			else
				s:Drop("pull" .. index)
			end
		end
	end,
}
