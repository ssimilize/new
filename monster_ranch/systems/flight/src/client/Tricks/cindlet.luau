-- Updraft. She huffs and puffs a hot-air balloon full. A baby lets go too early, and off it goes.
return {
	seconds = 1.6,
	show = function(s)
		local puffs = 0
		for index = 0, 2 do
			local at = 0.05 + index * 0.27
			puffs += s:Ramp(at, at + 0.16) / 3
			if s:Past(at) then
				s:Squash(-0.22)
				s:Burst("embers", s:Mouth(), s.tall / 9)
				s:Sound("trick.updraft", 1.1 + index * 0.15, 0.4)
			end
		end
		s.pitch = 12
		if s:Past(0) then
			s:Do("proud", { seconds = 1 })
		end
		local loose = if s.k == 1 then math.max(0, s.t - 0.85) else 0
		local up = if s.k == 1 then 0 else s:Ramp(0.85, 1.4)
		s.lift = up * 0.35
		s.y = 0.04 - 0.1 * s:Ramp(0, 0.3)
		local top = s:Her(0, 0.85 - s.lift * 0, -0.1)
		if loose > 0 then
			top = s:Her(0.4 * math.sin(loose * 17), 0.7 + loose * 0.4 * math.cos(loose * 13), 0.2)
				* CFrame.Angles(0, 0, loose * 22)
		end
		s:Toy(
			"balloon",
			"airballoon",
			top * CFrame.Angles(0, 0, 0.08 * math.sin(s.t * 6)),
			(0.12 + 0.95 * puffs) * (1 - math.min(0.8, loose * 1.4))
		)
		if s:Past(0.85) then
			s:Burst("comet", s:Her(0, 0.35, 0), s.tall / 10)
			s:Kick(6)
			s:Do(if s.k == 1 then "shy" else "cheer")
			s:Sky()
		end
		if loose > 0 and s:Every(0.07) then
			s:Burst("dust", top, 0.5, s.light)
		end
	end,
	gift = function(s)
		s:Loop("heat", "embers", 1.8)
	end,
}
