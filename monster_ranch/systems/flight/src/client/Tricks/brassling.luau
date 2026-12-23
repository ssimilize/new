-- Cloud. She hangs on the hand of a giant clock with all her weight. It works. Tick...... tock.
return {
	seconds = 1.55,
	show = function(s)
		local hang = s:Ramp(0.15, 0.4)
		if s:Past(0) then
			s:Do("stretch")
		elseif s:Past(0.4) then
			s:Do("shiver", { seconds = 0.7 })
			s:Sound("trick.cloud", 0.7)
			s:Sky(0.8, s.light)
		elseif s:Past(1.15) then
			s:Do(if s.k == 1 then "tumble" else "cheer")
		end
		local turn = -2.6 * s:Ramp(0, 0.35) - 0.5 * s:Ramp(0.35, 1.5) + 0.05 * math.sin(s.t * 50) * hang
		if s.k == 1 then -- too light: the hand takes her along
			s.roll = 360 * s:Ramp(0.5, 1.15)
			turn -= 6 * s:Ramp(0.5, 1.15)
		else
			s.roll = 9 * math.sin(s.t * 7) * hang
		end
		local watch = s:Her(0, 0.12, -0.55)
		s:Toy("watch", "watch", watch, s:By(1.2, 1.4, 1.55, 1.7))
		s:Toy(
			"hand",
			"hand",
			watch * CFrame.new(0, 0, 0.22 * s.tall) * CFrame.Angles(0, 0, turn * s.side),
			s:By(1.2, 1.4, 1.55, 1.7)
		)
		for index = 0, 3 do
			if s:Past(0.1 + index * (0.18 + index * 0.06)) then
				s:Sound("tick", 1.4 - index * 0.25, 0.9)
			end
		end
	end,
	gift = function(s, t)
		local at = CFrame.new(s:Child()) * s.eye.Rotation * CFrame.new(0, 0, -3)
		s:Hoop("dial", at, 4.6, 0.18, s.light, 16)
		s:Rope(
			"hand",
			{ at.Position, at * Vector3.new(math.sin(t * 1.4) * 4.2, math.cos(t * 1.4) * 4.2, 0) },
			0.26,
			s.glow
		)
	end,
}
