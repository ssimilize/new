-- Big rings. An air pump. She jumps on the handle; with every stroke the hoops (and she) get fatter. A baby lets the air out.
return {
	seconds = 1.55,
	show = function(s)
		local stroke = math.abs(math.sin(math.clamp(s.t, 0, 1.0) * math.pi * 3))
		local full = s:Ramp(0, 1)
		s.lift = 0.12 + 0.22 * stroke
		s.grow = 0.78 + 0.22 * full
		local pump = s:Her(-0.05, -0.75 - s.lift + 0.1, 0.2)
		s:Toy("pump", "pump", pump, 0.62)
		s:Toy("handle", "pumphandle", pump * CFrame.new(0, (0.2 + 0.24 * stroke) * s.tall, 0), 0.62)
		for index = 0, 2 do
			if s:Past(index / 3 + 0.31) then
				s:Squash(0.28)
				s:Sound("jump", 0.8 + index * 0.2, 0.7)
				s:Burst("ring", s:Her(0, -0.3, 0), s.tall / 7)
				s:Kick(3)
			end
		end
		for index = 1, s:By(1, 1, 2, 3) do
			s:Hoop(
				"ring" .. index,
				s:Her(0, 0, -0.1) * CFrame.Angles(0.15, 0, 0),
				s.tall * (0.35 + 0.2 * index + 0.22 * full),
				s.tall * 0.026,
				if index == 2 then s.light else s.glow,
				14
			)
		end
		if s:Past(1.02) then
			if s.k == 1 then
				s:Do("roll")
				s:Burst("smoke", s:Her(0, 0.2, 0.2), 0.8, s.light)
			else
				s:Do("cheer")
				s:Sky()
			end
		end
	end,
	gift = function(s, t)
		s:Hoop("air", CFrame.new(s:Child()) * s.eye.Rotation, 3 + 0.4 * math.sin(t * 12), 0.16, s.light, 12)
	end,
}
