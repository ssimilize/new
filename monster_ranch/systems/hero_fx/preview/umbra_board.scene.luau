-- The drawings of the king of shadows beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, U = require(HeroFx.Preview), require(HeroFx.Build.Umbra)
	P.board(s, "shadowking", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.4)
		for i, mood in { "nap", "proud", "want", "gulp", "yawn" } do
			local x = -7 + i * 2.1
			table.insert(list, { U.small(kit, (i - 1) % 3 + 1), x, 3.4, 0.9 })
			table.insert(list, { U.face(kit, mood), x, 3.4, 0.9, near })
		end
		table.insert(list, { U.king(kit), -3.4, -1.2, 1.9 })
		table.insert(list, { U.face(kit, "peek"), -3.4, -1.2, 1.9, CFrame.new(0, 0, -0.7) })
		table.insert(
			list,
			{ U.crown(kit), -4.4, 0.3, 1.5, CFrame.new(0, 0, -0.9) * CFrame.Angles(0, 0, 0.25) }
		)
		table.insert(list, { U.bubble(kit), -3.1, -1.7, 1.3, CFrame.new(0, 0, -1) })
		table.insert(list, { U.tail(kit), 6.0, 0.8, 0.55 })
		table.insert(list, { U.floor(kit), 2.6, -1, 1.5, CFrame.Angles(-math.pi / 2, 0, 0) })
		table.insert(list, {
			U.floorEyes(kit, "wide"),
			2.6,
			-1,
			1.5,
			CFrame.new(0, 0, -0.4) * CFrame.Angles(-math.pi / 2, 0, 0),
		})
		table.insert(list, { U.arm(kit), 7.4, -2.5, 0.42 })
		return list
	end, 10)
end
