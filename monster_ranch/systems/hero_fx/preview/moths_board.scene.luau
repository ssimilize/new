-- The drawings of the lantern moth set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, T = require(HeroFx.Preview), require(HeroFx.Build.Moths)
	P.board(s, "lanternmoth", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.4)
		for i = 1, 3 do
			table.insert(list, { T.wings(kit, i), -8.6 + (i - 1) * 2.4, 5, 1 })
			table.insert(list, { T.body(kit), -8.6 + (i - 1) * 2.4, 5, 1, near })
		end
		for i, mood in { "sleep", "wake", "wink", "shade" } do
			table.insert(list, { T.lantern(kit, mood), -1.6 + (i - 1) * 2.5, 6.6, 1 })
		end
		table.insert(list, { T.petal(kit), 8.2, 4.2, 1 })
		table.insert(list, { T.sword(kit), 9.4, 1.2, 1 })
		for _, left in { false, true } do
			local way = if left then -1 else 1
			table.insert(list, { T.great(kit, true, left), -5, 0.4, 0.42 })
			table.insert(list, { T.great(kit, false, left), -5, 0.6, 0.42, CFrame.new(0, 0, -0.2) })
			table.insert(list, {
				T.eye(kit, "open"),
				-5 + way * T.EYE[1] * 0.42,
				0.6 + T.EYE[2] * 0.42,
				T.EYE[3] * 0.42,
				near,
			})
			table.insert(list, {
				T.eye(kit, if left then "half" else "shut"),
				-5 + way * T.LOW[1] * 0.42,
				0.4 + T.LOW[2] * 0.42,
				T.LOW[3] * 0.42,
				near,
			})
		end
		table.insert(list, { T.grass(kit, "night"), 3.6, 1.4, 0.7 })
		table.insert(list, { T.grass(kit, "gold"), 3.6, -0.6, 0.7 })
		table.insert(list, { T.cloud(kit), 7.8, -1.6, 0.6 })
		table.insert(list, { T.half(kit, true), -5, -3.6, 0.16 })
		table.insert(list, { T.half(kit), -5, -4.6, 0.16 })
		table.insert(list, { T.lid(kit), 3.5, -4.6, 0.8 })
		return list
	end, 11)
end
