-- Comet. Other beetles roll dung. She rolls the sun, does a handstand on it, and kicks it to you.
return {
	seconds = 1.55,
	show = function(s)
		local big = 0.42 + 0.34 * s:Ramp(0, 0.8)
		local kick = s:Ramp(0.9, 1.15)
		local under = s:Her(0, -0.62 - s.lift, 0.05)
		s.y = 0.12
		s.lift = 0.05 * math.abs(math.sin(s.t * 13)) * (1 - kick)
		if s:Past(0) then
			s:Do("dance")
		end
		if s.k == 1 and s.t > 0.55 and s.t < 0.95 then -- it rolls over her instead
			under = s:Her(0.7 - s:Ramp(0.55, 0.95) * 1.4, -0.2, 0.5)
			if s:Past(0.72) then
				s:Squash(0.7)
				s:Sound("bump")
			end
		end
		if s:Past(0.9) then
			s:Do("hop")
			s:Squash(-0.25)
			s:Sound("jump")
		end
		if kick < 1 then
			local at = under:Lerp(CFrame.new(s:Child()) * under.Rotation, kick)
				* CFrame.new(0, math.sin(kick * math.pi) * s.tall * 0.4, 0)
			s:Toy("sun", "sunball", at * CFrame.Angles(0, 0, -s.t * 9 * s.side), big * (1 - 0.55 * kick))
		elseif s:Past(1.15) then
			s:Drop("sun")
			s:Burst("comet", s:Child(), 0.8)
			s:Sky()
			s:Kick(8)
		end
	end,
	-- A small sun rolls around the child and lights everything.
	gift = function(s, t)
		local at = s:Child()
			+ s.eye:VectorToWorldSpace(Vector3.new(math.cos(t * 6) * 3.6, math.sin(t * 6) * 2.6, 0))
		s:Put(
			"sun",
			"flight/halo",
			CFrame.new(at) * s.eye.Rotation * CFrame.Angles(0, 0, -t * 8),
			s:By(0.4, 0.5, 0.6, 0.75),
			Color3.fromRGB(255, 200, 70)
		)
	end,
}
