-- Slam. Bowling. She is the ball. STRIKE. A baby takes the gutter.
return {
	seconds = 1.5,
	show = function(s)
		local wind = s:Ramp(0, 0.3)
		local roll = s:Ramp(0.35, 0.72)
		local pins = s:By(1, 3, 6, 10)
		if s:Past(0) then
			s:Do("curl")
		elseif s:Past(0.35) then
			s:Sound("wobble")
		end
		s.x = s.home + 0.12 * wind - 0.22 * roll + 0.1 * s:Ramp(1, 1.3)
		s.roll = 760 * roll
		s.y = if s.k == 1 then 0.04 - 0.12 * s:Hump(0.4, 1.1) else 0.04
		local hit = 0.62
		for index = 1, pins do
			local row = math.floor((math.sqrt(8 * index - 7) - 1) / 2)
			local place = index - row * (row + 1) / 2 - 1 - row / 2
			local base = s:On(s.home - s.share * 0.42, 0.02)
				* CFrame.new(place * s.tall * 0.17, (row * 0.17 - 0.2) * s.tall, -row * s.tall * 0.1)
			local late = math.max(0, s.t - hit)
			if s.k == 1 then
				late = 0
			end
			local away = Vector3.new(
				(place + 0.3 * math.sin(index * 5)) * 2.4 - 0.4,
				1.4 + 0.5 * math.sin(index * 3) - late * 2.6,
				0.6
			) * late * s.tall
			s:Toy(
				"pin" .. index,
				"pin",
				base
					* CFrame.new(away)
					* CFrame.Angles(late * 7 * math.sin(index), 0, late * 9 * math.cos(index * 2)),
				0.34
			)
		end
		if s:Past(hit) and s.k > 1 then
			s:Sound("wood")
			s:Sound("bump", 1.3)
			s:Burst("smack", s:Her(-0.5, 0, 0.1), s.tall / 10)
			s:Kick(8)
			s:Shake(0.5)
			s:Sky()
		elseif s:Past(1) then
			s:Do(if s.k == 1 then "shy" else "cheer")
			if s.k == 1 then -- the pin falls by itself, out of pity
				s:Drop("pin1")
				s:Sound("tap", 0.7)
			end
		end
	end,
	-- A boulder rolls ahead and clears the way.
	gift = function(s, t)
		s:Put(
			"ball",
			"flight/boulder",
			s:Way(9 + 1.2 * math.sin(t * 8), 0, -2.6) * CFrame.Angles(-t * 13, 0, 0),
			s:By(0.4, 0.48, 0.56, 0.66)
		)
	end,
	shield = function(s, where)
		s:Burst("smack", where, 1.2)
		s:Put("pin", "flight/pin", CFrame.new(where) * CFrame.Angles(1, 0, 2), 0.8)
		s:Drop("pin")
		s:Sound("wood", 1.2, 0.8)
	end,
}
