-- Lasso. She goes fishing. The first thing on the hook is always the boot. For a baby it stays the boot.
return {
	seconds = 1.6,
	show = function(s)
		if s:Past(0) then
			s:Do("stretch", { seconds = 0.8 })
		end
		local cast = s:Ramp(0, 0.25)
		local pull = s:Ramp(0.4, 0.62)
		local tip = s:Her(-0.8, 0.26 + 0.1 * pull, 0.45)
		s:Toy(
			"rod",
			"rod",
			s:Her(-0.55, 0 + 0.08 * pull, 0.42)
				* CFrame.Angles(0, if s.side > 0 then math.pi else 0, 0.25 - 0.5 * pull + 0.6 * (1 - cast)),
			0.5
		)
		local hook = s:Her(-0.8, -0.65 + 0.6 * pull, 0.45)
		s:Rope("cord", { tip.Position, hook.Position }, s.tall * 0.014, Color3.new(1, 1, 1))
		if s.t > 0.35 and (s.t < 0.95 or s.k == 1) then
			s:Toy(
				"boot",
				"boot",
				hook * CFrame.new(0, -s.tall * 0.12, 0) * CFrame.Angles(0, 0, 0.4 * math.sin(s.t * 9)),
				0.36
			)
		end
		if s:Past(0.62) then
			s:Sound("splat", 1.3, 0.6)
			s:Burst("splat", hook, s.tall / 16, Color3.fromRGB(150, 110, 70))
			s:Mood("sad")
		elseif s:Past(0.95) then
			if s.k == 1 then
				s:Do("proud") -- it is a very good boot
				s:Mood("happy")
			else
				s:Drop("boot")
				s:Do("cheer")
				s:Mood("excited")
				s:Sound("chain")
				s:Kick(6)
				s:Sky()
			end
		end
		if s.t > 0.95 and s.k > 1 then
			for index = 1, s:By(1, 2, 3, 5) do
				local at = s:Her(-0.8 + 0.08 * math.sin(s.t * 8 + index), 0.1 - index * 0.17, 0.45)
				s:Hoop(
					"ring" .. index,
					at * CFrame.Angles(0, 0.6, 0),
					s.tall * 0.12,
					s.tall * 0.03,
					Color3.fromRGB(255, 216, 74),
					8
				)
			end
		end
	end,
	-- A line with a float to each of the next hoops, as many as are left.
	gift = function(s, t, left)
		local child = s:Child()
		for index = 1, math.min(3, left) do
			local goal = s:Line(0.22 * index)
			local mid = (child + goal) / 2 - s.eye.UpVector * (1.6 * math.abs(math.sin(t * 4 + index)))
			s:Rope(
				"line" .. index,
				{ child, mid, goal },
				0.16,
				if index == 1 then Color3.new(1, 1, 1) else s.glow
			)
		end
		for index = left + 1, 3 do
			s:Drop("line" .. index)
		end
	end,
}
