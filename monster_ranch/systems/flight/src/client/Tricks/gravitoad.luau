-- Black hole. A toad catches flies. This one catches stars, one lick each, and gets rounder every time.
return {
	seconds = 1.55,
	show = function(s)
		if s:Past(0) then
			s:Do("sit")
			s:Mood("excited")
		end
		local licks = s:By(2, 3, 4, 5)
		local u = s.t / 1.1 * licks
		local lick = math.floor(u)
		local out = math.sin(math.clamp((u % 1) / 0.75, 0, 1) * math.pi)
		if s.t < 1.1 then
			local a = 2.2 + lick * 1.1
			local goal = s:Her(-0.75 - 0.1 * (lick % 2), 0.35 * math.sin(a), 0.4).Position
			local mouth = s:Mouth()
			local tip = mouth:Lerp(goal, out)
			s:Rope(
				"tongue",
				{ mouth, mouth:Lerp(tip, 0.5) - s.eye.UpVector * s.tall * 0.05 * out, tip },
				s.tall * 0.07,
				Color3.fromRGB(255, 111, 145)
			)
			s:Put(
				"fly",
				"flight/star",
				CFrame.new(if u % 1 < 0.37 then goal else tip) * s.eye.Rotation * CFrame.Angles(0, s.t * 6, 0),
				s.tall * 0.05
			)
			for index = 1, licks do
				if s:Past(index / licks * 1.1 - 0.06) then
					s:Sound("gulp", 1 + index * 0.1, 0.5)
					s:Squash(0.3)
				end
			end
			s.grow = 0.85 + 0.04 * lick
		elseif s:Past(1.1) then
			s:Drop("tongue")
			s:Drop("fly")
			s:Do(if s.k == 1 then "roll" else "proud")
			s:Kick(5)
			s:Burst("stars", s:Her(0, 0, 0.3), s.tall / 7)
			s:Sky()
		end
	end,
	-- The hole, and a long pink tongue that comes out of it.
	gift = function(s, t)
		local at = s:Way(25, 0, 5)
		s:Put("hole", "flight/hole", at * CFrame.Angles(0, 0, -t * 3), s:By(0.8, 1, 1.25, 1.55))
		local reach = math.max(0, math.sin(t * 9))
		local from = at.Position
		local goal = s:Way(14, 5 * math.sin(t * 3.1), 1 + 3 * math.cos(t * 2.3)).Position
		s:Rope("tongue", { from, from:Lerp(goal, reach) }, 0.5, Color3.fromRGB(255, 111, 145))
	end,
	drain = function(s)
		return s:Way(25, 0, 5)
	end,
}
