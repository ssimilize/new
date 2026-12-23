-- Echo. A present for you. What is in it? You! (A baby is in it herself.)
return {
	seconds = 1.55,
	show = function(s)
		local open = s:Ramp(0.6, 0.72)
		local shake = math.sin(s.t * 60) * s:Hump(0.15, 0.62)
		s.y = 0.1
		if s:Past(0) then
			s:Do(if s.k == 1 then "curl" else "wave", { seconds = 0.6 })
		end
		local box = if s.k == 1 then s:Her(0, -0.35 - s.lift, 0.35) else s:Her(-0.5, -0.42, 0.3)
		local size = if s.k == 1 then 0.7 else 0.42
		if s.k == 1 then
			s.lift = -0.2 + 0.4 * s:Hump(0.6, 1.1)
		end
		s:Toy("box", "giftbox", box * CFrame.Angles(0.15, 0.35, 0.1 * shake), size)
		s:Toy(
			"lid",
			"giftlid",
			box
				* CFrame.new(
					open * s.tall * 0.4 * s.side,
					(0.42 * size + 0.75 * open - 0.5 * s:Ramp(0.8, 1.3)) * s.tall,
					0
				)
				* CFrame.Angles(0.15, 0.35, 0.1 * shake - open * 2.4),
			size
		)
		if s:Past(0.6) then
			s:Do(if s.k == 1 then "hop" else "cheer")
			s:Sound("trick.echo", 1.1)
			s:Burst("confetti", box * CFrame.new(0, s.tall * 0.3, 0), s.tall / 6)
			s:Kick(7)
			s:Sky()
		end
		if open > 0 and s.k > 1 then
			for index = 1, s:By(0, 1, 2, 4) do -- children on springs
				local up = open * (0.55 + 0.08 * math.sin(s.t * 18 + index))
				local place = (index - (s:By(0, 1, 2, 4) + 1) / 2) * 0.3
				local at = box * CFrame.new(place * s.tall, up * s.tall, 0)
				s:Toy(
					"child" .. index,
					"paperchild",
					at * CFrame.Angles(0, 0, 0.2 * math.sin(s.t * 14 + index)),
					0.34,
					if index % 2 == 0 then s.light else s.glow
				)
				s:Rope("spring" .. index, { box.Position, at.Position }, s.tall * 0.02, s.light)
			end
		end
	end,
	gift = function(s, t)
		if t < 0.45 then
			local at = CFrame.new(s:Twin()) * s.eye.Rotation
			s:Put("box", "flight/giftbox", at * CFrame.new(0, -1.6 - t * 4, 0), 0.7 * (1 - t))
			if t < 0.05 then
				s:Burst("confetti", at, 0.7)
			end
		else
			s:Drop("box")
		end
	end,
}
