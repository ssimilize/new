-- Big rings. She looks through a lens of ice: what is behind it gets bigger. Her eye, for a start. HELLO.
return {
	seconds = 1.5,
	show = function(s)
		if s:Past(0) then
			s:Do("peek")
			s:Mood("excited")
		end
		local near = s:Ramp(0.15, 0.6) - s:Ramp(1.15, 1.4)
		s.grow = 1 + 0.12 * near
		s.yaw = 26 - 14 * near
		local side = if s.k == 1 then -1 else 1 -- a baby holds it the wrong way round
		local at = s:Eyes(0.3 + 0.1 * near, 0.02)
		s:Toy(
			"lens",
			"lens",
			at * CFrame.new(0, -0.1 * s.tall, 0) * CFrame.Angles(0, 0, 0.15 * math.sin(s.t * 6)),
			0.55 + 0.15 * near
		)
		if near > 0.2 then
			local eye = at * CFrame.new(0, 0.03 * s.tall, s.tall * 0.04)
			local wide = (if side == 1 then 0.4 else 0.12) * near
			local blink = if s.t > 0.8 and s.t < 0.9 then 0.15 else 1
			s:Toy(
				"eye",
				"eye",
				eye * CFrame.Angles(0, 0.3 * math.sin(s.t * 9), 0),
				wide * (0.6 + 0.4 * blink)
			)
		end
		if s:Past(0.6) then
			s:Sound("trick.float", 0.8)
			s:Burst("sparkle", at, s.tall / 8)
			s:Kick(-6)
			s:Sky()
		elseif s:Past(1.2) then
			s:Do(if s.k == 1 then "shy" else "cheer")
		end
	end,
	-- A lens floats before the child, over the way.
	gift = function(s, t)
		local child = s:Child()
		s:Hoop(
			"lens",
			CFrame.new(s:Line(0.28)) * s.eye.Rotation,
			4.2 + 0.3 * math.sin(t * 5),
			0.24,
			s.light,
			14
		)
		if s:Every(0.4) then
			s:Burst("snow", child, 0.6)
		end
	end,
}
