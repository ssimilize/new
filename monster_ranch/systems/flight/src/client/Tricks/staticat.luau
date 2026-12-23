-- Bolt. She rubs a balloon until every hair stands up. A baby gets one spark and a puff; a mega plugs in the sky.
return {
	seconds = 1.35,
	show = function(s)
		local rub = s:Ramp(0, 0.1) - s:Ramp(0.6, 0.66)
		if s:Past(0) then
			s:Do("shake", { seconds = 0.7 })
		end
		s.roll = math.sin(s.t * 34) * 7 * rub
		if s.t < 0.66 then
			local balloon = s:Her(0.42 + 0.14 * math.sin(s.t * 34), 0.3, 0.42)
			s:Toy("balloon", "balloon", balloon * CFrame.Angles(0, 0, math.sin(s.t * 34) * 0.4), 0.5)
			s:Bolt(
				"spark",
				balloon.Position,
				s:Her(0, 0.25, 0.3).Position,
				s.tall * 0.12,
				s.tall * 0.02,
				s.light,
				4
			)
			return
		end
		if s:Past(0.66) then
			s:Drop("balloon")
			s:Drop("spark")
			s:Burst("shatter", s:Her(0.42, 0.3, 0.4), s.tall / 8, Color3.fromRGB(255, 107, 142))
			s:Squash(if s.k == 1 then -0.55 else -0.3)
			s:Burst("sparks", s:Her(0.3, 0.3, 0.3), s.tall / 11, nil)
			s:Do(if s.k == 1 then "shiver" else "cheer")
			s:Kick(6)
			s:Sky()
			if s.k == 1 then
				s:Burst("smoke", s:Her(0, 0.5, 0.2), 0.7)
			end
		end
		if s.t < 1.15 then
			for index = 1, s:By(1, 3, 5, 7) do
				local a = index * 2.4 + math.floor(s.t * 12) * 0.7
				local far = s:By(0.5, 0.75, 0.95, 1.25)
				local tip = s:Her(math.cos(a) * far, math.sin(a) * far, 0)
				s:Bolt(
					"ray" .. index,
					s:Her(math.cos(a) * 0.4, math.sin(a) * 0.4, 0).Position,
					tip.Position,
					s.tall * 0.12,
					s.tall * 0.018,
					if index % 2 == 0 then s.glow else s.light,
					4
				)
			end
		end
	end,
	-- A crackling rail along the hoops: the child hangs on it.
	gift = function(s)
		local from = s:Child()
		for index = 1, 4 do
			local to = s:Line(index * 0.17)
			s:Bolt(
				"rail" .. index,
				from,
				to,
				1.3,
				s:By(0.26, 0.34, 0.42, 0.52),
				if index % 2 == 0 then s.light else s.glow,
				3
			)
			from = to
		end
		s:Loop("sparks", "sparks", 0.8)
	end,
}
