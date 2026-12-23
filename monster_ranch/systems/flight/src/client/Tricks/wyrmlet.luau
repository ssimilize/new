-- Slam. An anvil. Everybody knows how that goes. She looks at you, she looks up, and...
return {
	seconds = 1.6,
	show = function(s)
		if s:Past(0) then
			s:Do("proud", { seconds = 0.5 })
			s:Sound("fall", 1, 0.6)
		elseif s:Past(0.35) then
			s:Do("peek")
			s:Mood("scared")
		end
		local flat = s:Ramp(0.62, 0.66) * (1 - s:Ramp(1.15, 1.4))
		s.lift = -0.2 * flat
		local count = s:By(1, 1, 2, 4)
		for index = 1, count do
			local late = (index - 1) * 0.09
			local own = math.clamp((s.t - 0.15 - late) / 0.47, 0, 1) ^ 2
			local x = if index == 1
				then 0
				else (if index % 2 == 0 then -0.55 else 0.55) * math.ceil((index - 1) / 2)
			local rest = 0.5 - 0.35 * flat + (if s.t > 1.15 then 0.5 * s:Ramp(1.15, 1.4) else 0)
			s:Toy(
				"anvil" .. index,
				"anvil",
				s:Her(x, 1.7 - (1.7 - rest) * own - s.lift, 0.15) * CFrame.Angles(0, 0.4, 0.05 * index),
				if index == 1 then 0.62 else 0.42
			)
		end
		if s:Past(0.62) then
			s:Sound("bump", 0.6, 1)
			s:Squash(0.75)
			s:Burst("smack", s:Her(0, 0.25, 0.1), s.tall / 10)
			s:Kick(9)
			s:Shake(0.6)
			s:Sky()
		elseif s:Past(0.75) then
			s:Do("lie")
			s:Mood("scared")
			s:Burst("dizzy", s:Her(0, 0.5, 0.2), s.tall / 9)
		elseif s:Past(1.15) then
			s:Squash(-0.4)
			s:Do("hop")
			s:Sound("jump")
		end
	end,
	-- The anvil flies ahead. Nobody wants to be in its way.
	gift = function(s, t)
		s:Put(
			"anvil",
			"flight/anvil",
			s:Way(9.5, 0, -2.4 + 0.5 * math.sin(t * 11)) * CFrame.Angles(0, t * 5, 0.2),
			s:By(0.42, 0.5, 0.6, 0.72)
		)
		s:Loop("embers", "embers", 1)
	end,
	shield = function(s, where)
		s:Burst("smack", where, 1.4)
		s:Sound("clink", 0.6, 1)
	end,
}
