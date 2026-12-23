-- Copycat. One snip, one breath, and a chain of paper children dances over the morning sky.
return {
	seconds = 1.55,
	show = function(s)
		if s:Past(0) then
			s:Do("wave", { seconds = 0.7 })
		elseif s:Past(0.75) then
			s:Do("dance")
			s:Sky()
		end
		local count = s:By(2, 3, 5, 7)
		local open = s:Ramp(0.1, 0.75)
		if s.k == 1 and s.t > 1 then -- it tore
			count = 0
		end
		for index = 1, count do
			local place = index - (count + 1) / 2
			-- Folded they lie on each other; open they stand in a bow over her.
			local wide = 0.62 * open
			local fold = (1 - open) * 1.5 * (if index % 2 == 0 then 1 else -1)
			local hop = 0.05 * math.sin(s.t * 12 + index * 1.4) * open
			local at = s:Her(place * wide, 0.78 - 0.06 * place * place + hop, 0.1)
			local tint = Color3.fromHSV((index * 0.13 + s.t * 0.4) % 1, 0.45, 1)
			s:Toy(
				"child" .. index,
				"paperchild",
				at * CFrame.Angles(0, fold, -place * 0.1 * s.side),
				0.6,
				if s.k == 1 then nil else tint
			)
		end
		if s.k == 1 and s:Past(1) then
			s:Drop("child1")
			s:Drop("child2")
			s:Burst("confetti", s:Her(0, 0.7, 0), 0.6)
			s:Do("shy")
		end
	end,
	twin = Color3.fromRGB(255, 240, 168),
	gift = function(s, t, left)
		if s.use.id == "echo" and left > 0.2 then -- hand in hand
			local a, b = s:Child(), s:Twin()
			s:Rope(
				"hands",
				{ a, (a + b) / 2 - s.eye.UpVector * (0.6 + 0.4 * math.sin(t * 9)), b },
				0.2,
				s.glow
			)
		end
	end,
}
