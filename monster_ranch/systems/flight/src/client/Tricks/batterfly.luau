-- Echo. "HELLO?" ... "Hello!" "...hello". The megaphone is larger than she is, and the answer is you.
return {
	seconds = 1.55,
	show = function(s)
		local shouts = 3
		if s:Past(0) then
			s:Do("yawn", { seconds = 0.9 })
			s:Mood("excited")
		end
		local out = 0
		for index = 0, shouts - 1 do
			local at = 0.18 + index * 0.27
			out += s:Hump(at, at + 0.2)
			if s:Past(at) then
				s:Sound("trick.echo", 1.3 - index * 0.15, 1 - index * 0.25)
				s:Squash(-0.25 + index * 0.06)
				s:Kick(5 - index)
				if index == 0 then
					s:Sky()
				end
			end
		end
		local horn = s:Her(-0.62, 0.02, 0.36) * CFrame.Angles(0, -0.9 * s.side, 0)
		s:Toy("horn", "megaphone", horn, s:By(0.7, 0.55, 0.5, 0.5) * (1 + 0.15 * out))
		for index = 1, s:By(2, 3, 4, 6) do
			local u = s.t * 1.5 - index * 0.16
			if u > 0 and u < 1 then
				local ring = horn * CFrame.new(0, 0, s.tall * (0.25 + u * s:By(0.4, 0.6, 0.8, 1.1)))
				s:Hoop(
					"call" .. index,
					ring,
					s.tall * (0.12 + 0.24 * u),
					s.tall * 0.02 * (1 - u) + 0.03,
					if index % 2 == 0 then s.light else s.glow,
					12
				)
			else
				s:Drop("call" .. index)
			end
		end
		if s:Past(1.1) then
			if s.k == 1 then -- her own echo knocks her over
				s:Do("tumble")
				s:Mood("scared")
				s:Sound("trick.echo", 0.6)
			else
				s:Do("wave")
			end
		end
	end,
	gift = function(s, t)
		local a, b = s:Child(), s:Twin()
		for index = 1, 3 do
			local u = (t * 0.9 + index / 3) % 1
			s:Hoop(
				"call" .. index,
				CFrame.new(a:Lerp(b, u)) * s.eye.Rotation * CFrame.Angles(0, 1.2, 0),
				1 + 0.9 * math.sin(u * math.pi),
				0.13,
				s.glow,
				9
			)
		end
	end,
}
