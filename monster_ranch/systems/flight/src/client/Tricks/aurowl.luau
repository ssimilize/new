-- Copycat. The wise owl has read about copying: she sits on the machine. A baby gets a paper jam.
return {
	seconds = 1.6,
	show = function(s)
		s.y = 0.06
		local machine = s:Her(0, -0.6, 0.25)
		local shake = if s.k == 1 then math.sin(s.t * 60) * 0.06 * s:Ramp(0.4, 0.6) else 0
		s:Toy("machine", "copier", machine * CFrame.Angles(0.12, 0.3 * s.side, shake), 0.72)
		if s:Past(0) then
			s:Do("sit")
		end
		-- The bar of light, twice from side to side.
		if s.t < 1.1 then
			local x = math.sin(s.t * 9) * 0.34
			s:Rope(
				"bar",
				{ s:Her(x, -0.42, 0.55).Position, s:Her(x, 0.5, 0.3).Position },
				s.tall * 0.02,
				s.light
			)
			s.pitch = 6 * math.sin(s.t * 9)
		end
		if s.t > 0.4 then
			local count = if s.k == 1 then 1 else s:By(1, 3, 5, 8)
			for index = 1, count do
				local u = s.t - 0.4 - (index - 1) * 0.55 / count
				if u > 0 and s:Past(0.4 + (index - 1) * 0.55 / count) then
					s:Sound("page", 1 + index * 0.06, 0.5)
				end
				if u > 0 then
					local at
					if s.k == 1 then
						at = s:Her(-0.05, -0.55 - 0.1 * s:Ramp(0.4, 0.8), 0.75)
							* CFrame.Angles(0.5, 0, 0.3 + shake * 3)
					else
						local a = index * 2.1
						at = s:Her(
							-0.45 - u * 0.7 + math.cos(a) * u * 0.5,
							-0.5 + u * (1 + index % 3 * 0.3),
							0.5 + 0.2 * math.sin(a)
						) * CFrame.Angles(math.sin(u * 7 + a) * 0.5, u * 3, a * 0.3)
					end
					s:Toy("sheet" .. index, "copy", at, 0.28)
				end
			end
		end
		if s:Past(0.95) then
			if s.k == 1 then
				s:Burst("smoke", machine, 0.9)
				s:Do("shy")
			else
				s:Do("cheer")
				s:Sky()
			end
			s:Kick(4)
		end
	end,
	twin = Color3.fromRGB(182, 149, 255),
	gift = function(s, t)
		if s.use.id == "echo" and t < 0.5 then
			s:Put(
				"sheet",
				"flight/copy",
				CFrame.new(s:Twin()) * s.eye.Rotation * CFrame.Angles(0, t * 12, 0),
				1.6 * (1 - t)
			)
		end
	end,
}
