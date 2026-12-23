-- Bubble. Chewing gum. It grows, it grows, it is larger than she is... and closes around you. A baby has it on her face.
return {
	seconds = 1.45,
	show = function(s)
		local big = s:Ramp(0.05, 0.85)
		if s:Past(0) then
			s:Mood("excited")
			s:Do("proud", { seconds = 1 })
		end
		s.pitch = -10 * big
		local bang = if s.k == 1 then 0.75 else 0.95
		if s.t < bang then
			local wobble = 1 + 0.06 * math.sin(s.t * 40) * big
			local at = CFrame.new(s:Mouth()) * s.eye.Rotation * CFrame.new(0, 0, s.tall * 0.42 * big)
			s:Toy(
				"gum",
				"bubble",
				at,
				(0.1 + s:By(0.7, 0.85, 1, 1.15) * big) * wobble,
				Color3.fromRGB(255, 170, 214)
			)
			if s:Every(0.2) then
				s:Sound("tap", 0.8 + big * 0.9, 0.4)
			end
		elseif s:Past(bang) then
			s:Drop("gum")
			s:Kick(5)
			s:Squash(0.3)
			s:Burst("bubbles", s:Her(0, 0.2, 0.5), s.tall / 8)
			if s.k == 1 then
				s:Sound("splat")
				s:Burst("splat", s:Mouth(), s.tall / 8, Color3.fromRGB(255, 170, 214))
				s:Do("shake")
			else
				s:Do("cheer")
				s:Sky()
			end
		end
		if s.t > bang and s.t < bang + 0.3 then -- it flies over to the child
			local u = s:Ramp(bang, bang + 0.3)
			local at = s:Mouth():Lerp(s:Child(), u)
			s:Put(
				"fly",
				"flight/bubble",
				CFrame.new(at) * s.eye.Rotation,
				s.tall / 4 * (1 - u) + 1.4 * u,
				s.light
			)
		end
	end,
	-- One skin, and a small bubble beside it for every knock it still takes.
	gift = function(s, t, left)
		local at = CFrame.new(s:Child()) * s.eye.Rotation
		local wobble = 0.04 * math.sin(t * 9)
		s:Put("skin", "flight/bubble", at, 1.75 + wobble, s.light)
		for index = 1, 4 do
			if index <= math.ceil(left) then
				local a = t * 1.8 + index * math.pi / 2
				s:Put(
					"spare" .. index,
					"flight/bubble",
					at * CFrame.new(math.cos(a) * 4.2, math.sin(a) * 3.6, 0),
					0.42,
					Color3.fromRGB(255, 170, 214)
				)
			else
				s:Drop("spare" .. index)
			end
		end
	end,
	shield = function(s, where)
		s:Burst("bubbles", where, 1.4)
		s:Sound("tap", 1.5)
	end,
}
