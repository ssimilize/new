-- The drawings of the fans and their hall beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, U = require(HeroFx.Preview), require(HeroFx.Build.Fans)
	P.board(s, "encore", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.4)
		local moods = { "cheer", "star", "cry", "faint" }
		for i = 1, 4 do
			local x = -7.4 + i * 2.1
			table.insert(list, { U.body(kit, i), x, 2.6, 1.6 })
			table.insert(list, { U.face(kit, moods[i]), x, 2.6, 1.6, near })
			if i < 4 then
				table.insert(list, {
					U.stick(kit, i),
					x + 0.75,
					3.3,
					1.2,
					CFrame.new(0, 0, -0.5) * CFrame.Angles(0, 0, -0.3),
				})
			end
		end
		table.insert(list, { U.balloon(kit), 2.6, 2.6, 1.2 })
		local up = CFrame.Angles(-math.pi / 2, 0, 0)
		table.insert(list, { U.disc(kit, 1), 5.0, 3.4, 1.2, up })
		table.insert(list, { U.disc(kit, 2), 7.7, 3.4, 1.2, up })
		table.insert(list, { U.tower(kit), -6.4, -3.2, 0.52 })
		for _, row in U.CONES do
			table.insert(
				list,
				{ U.cone(kit), -6.4 + row[1] * 0.52, -3.2 + row[2] * 0.52, row[3] * 0.52, near }
			)
		end
		table.insert(list, { U.crowd(kit, 1), 1.4, -0.4, 0.55 })
		table.insert(list, { U.crowd(kit, 2), 1.4, -3.2, 0.55 })
		table.insert(list, { U.lid(kit, 1), 7.3, 0.6, 1.1, up })
		table.insert(list, { U.lid(kit, -1), 7.2, 0.6, 1.1, up })
		table.insert(list, { U.pool(kit), 7.3, -2.3, 1, up })
		table.insert(list, { U.beam(kit, 1), 7.3, 1, 3.3, CFrame.new(0, 0, -0.8) })
		return list
	end, 10)
end
