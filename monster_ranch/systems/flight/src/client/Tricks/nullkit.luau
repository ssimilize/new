-- Black hole. A cardboard box. If it fits, she sits. It has no bottom. She does not mind.
return {
	seconds = 1.55,
	show = function(s)
		local sink = s:Ramp(0.3, 0.75) - s:Ramp(1.05, 1.25)
		s.y = 0.08
		s.lift = -0.62 * sink
		if s:Past(0) then
			s:Do("hop")
		elseif s:Past(0.28) then
			s:Do("sit")
			s:Sound("trick.blackhole", 0.8)
		elseif s:Past(1.05) then
			s:Do("hop")
			s:Sound("jump")
			s:Kick(6)
			s:Sky()
		end
		-- She is smaller while she is in it, so the box can hide her.
		s.grow = 1 - 0.25 * sink
		local box = s:On(s.home, s.y - 0.5 * s.share) * CFrame.Angles(0.35, 0.3 * s.side, 0)
		local shake = math.sin(s.t * 46) * 0.05 * sink
		s:Toy("box", "box", box * CFrame.Angles(0, 0, shake), 0.95)
		if sink > 0.9 and s:Every(0.14) then
			s:Burst("sparkle", box, s.tall / 9)
		end
		if s.k > 1 and s.t > 0.3 and s.t < 1.2 then
			for index = 1, s:By(1, 2, 3, 4) do
				local u = (s.t * 1.7 + index / s:By(1, 2, 3, 4)) % 1
				s:Hoop(
					"swirl" .. index,
					box * CFrame.new(0, s.tall * (0.15 + 0.7 * (1 - u)), 0) * CFrame.Angles(math.pi / 2, 0, 0),
					s.tall * (0.15 + 0.6 * (1 - u)),
					s.tall * 0.025,
					if index % 2 == 0 then s.light else s.glow,
					10
				)
			end
		end
		if s:Past(1.3) and s.k == 1 then -- the box comes along
			s:Mood("scared")
		end
	end,
	gift = function(s, t)
		local at = s:Way(25, 0, 5)
		s:Put("hole", "flight/hole", at * CFrame.Angles(0, 0, -t * 5), s:By(0.8, 1, 1.25, 1.55))
	end,
	drain = function(s)
		return s:Way(25, 0, 5)
	end,
}
