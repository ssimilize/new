-- Echo. White light goes in, a rainbow comes out. You go in, and two of you come out. That is physics.
return {
	seconds = 1.5,
	show = function(s)
		if s:Past(0) then
			s:Do("proud")
		end
		local at = s:Her(-0.72, 0.14, 0.4)
		s:Toy("prism", "prism", at * CFrame.Angles(0, 0.3 * math.sin(s.t * 4), 0), 0.46)
		local beam = s:Ramp(0.2, 0.42)
		local from = s:Her(-0.66, 0.95, 0.3).Position
		if beam > 0 then
			s:Rope("white", { from, from:Lerp(at.Position, beam) }, s.tall * 0.03, Color3.new(1, 1, 1))
		end
		local fan = s:Ramp(0.42, 0.62)
		if s:Past(0.42) then
			s:Sound("clink", 1.3)
			s:Burst("sparkle", at, s.tall / 7)
			s:Kick(6)
			s:Sky()
			s:Do(if s.k == 1 then "shake" else "cheer")
		end
		if fan > 0 then
			local rays = s:By(3, 5, 6, 7)
			for index = 1, rays do
				local a = (index / (rays + 1) - 0.5) * s:By(0.7, 1, 1.3, 1.9)
				local goal = if s.k == 1
					then s:Her(-0.05, 0.05 + a * 0.4, 0.45) -- right into her own face
					else at * CFrame.new(
						-s.side * math.cos(a) * s.tall * s:By(0.4, 0.5, 0.6, 0.8),
						-math.sin(a) * s.tall * 1.1,
						0
					)
				s:Rope(
					"ray" .. index,
					{ at.Position, at.Position:Lerp(goal.Position, fan) },
					s.tall * 0.03,
					Color3.fromHSV((index - 1) / rays * 0.85, 0.65, 1)
				)
			end
		end
	end,
	twin = Color3.fromRGB(255, 160, 236),
	gift = function(s, t)
		local a, b = s:Child(), s:Twin()
		local up = s.eye.UpVector
		for index = 1, 3 do
			local lift = up * (0.5 * (index - 2) + 1.2 * math.sin(math.pi / 2))
			s:Rope(
				"band" .. index,
				{ a, (a + b) / 2 + lift + up * 0.3 * math.sin(t * 8 + index), b },
				0.17,
				Color3.fromHSV(((index - 1) / 3 + t * 0.3) % 1, 0.55, 1)
			)
		end
	end,
}
