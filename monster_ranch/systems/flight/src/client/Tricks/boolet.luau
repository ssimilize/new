-- Bubble. Boo! She turns to the mirror side, sees her own sheet, and is the only one who is scared.
return {
	seconds = 1.5,
	show = function(s)
		local boo = s:Ramp(0.35, 0.5)
		if s:Past(0) then
			s:Do("peek")
		elseif s:Past(0.35) then
			s:Do("hop")
			s:Sound("trick.bubble", 0.7)
			s:Kick(6)
			s:Sky()
		elseif s:Past(0.85) then
			s:Do("shiver")
			s:Mood("scared")
		end
		s.grow = 0.85 + 0.15 * boo
		local scared = s:Ramp(0.85, 0.95)
		s.x = s.home + 0.05 * scared
		s.roll = math.sin(s.t * 60) * 3 * scared
		local count = s:By(1, 2, 4, 6)
		for index = 1, count do
			local a = index / count * 2 * math.pi + 0.8
			local out = boo * (if count == 1 then 0.55 else 0.8)
			local at = s:Her(-math.cos(a) * out, 0.1 + math.sin(a) * out * 0.75, 0.3 + 0.2 * math.sin(a))
			local sway = CFrame.Angles(0, 0, 0.2 * math.sin(s.t * 7 + index))
			s:Toy(
				"ghost" .. index,
				"sheet",
				at * sway,
				(0.3 + 0.2 * boo) * (if count == 1 then 1.2 else 0.85)
			)
		end
	end,
	-- The sheet is over the child: whatever comes flies straight through.
	gift = function(s, t, left)
		local at = CFrame.new(s:Child()) * s.eye.Rotation
		for index = 1, 4 do
			if index <= math.ceil(left) then
				local a = t * 1.7 + index * 1.57
				local place = if index == 1
					then CFrame.new(0, 0.3, 0)
					else CFrame.new(math.cos(a) * 3.6, math.sin(a) * 1.6, math.sin(a) * 2)
				s:Put(
					"sheet" .. index,
					"flight/sheet",
					at * place * CFrame.Angles(0, math.pi, 0.12 * math.sin(t * 5)),
					if index == 1 then 1.55 else 0.55
				)
			else
				s:Drop("sheet" .. index)
			end
		end
	end,
	shield = function(s, where)
		s:Burst("poof", where, 1.3)
		s:Sound("trick.bubble", 1.5, 0.6)
	end,
}
