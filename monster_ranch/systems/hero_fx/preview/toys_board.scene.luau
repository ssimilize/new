-- The drawings of the small monster and its town set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, T = require(HeroFx.Preview), require(HeroFx.Build.Toys)
	P.board(s, "tinyterror", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.9)
		for i, mood in { "calm", "oh", "run1", "run2" } do
			table.insert(list, { T.house(kit, i, mood), -8.6 + (i - 1) * 1.5, 4.3, 1 })
		end
		table.insert(list, { T.car(kit, 1), -1.6, 4.4, 0.9 })
		table.insert(list, { T.copter(kit, 1), 0.8, 5.0, 0.9 })
		table.insert(list, { T.tank(kit), 3.4, 4.3, 0.9 })
		table.insert(list, { T.dart(kit), 5.2, 5.6, 0.9 })
		table.insert(list, { T.bear(kit, "wow"), 6.6, 3.7, 0.7 })
		table.insert(list, { T.bear(kit, "joy"), 8.5, 3.7, 0.7 })
		for i, mood in { "night", "card", "lit", "card" } do
			table.insert(list, { T.tower(kit, i, mood), -8.6 + (i - 1) * 1.7, 0.2, 0.4 })
		end
		table.insert(list, { T.back(kit, 2), -1.8, 0.2, 0.4 })
		table.insert(list, { T.slipper(kit), 1.6, 0.6, 0.8 })
		table.insert(list, { T.shadow(kit, 1), 5, 0.3, 0.8 })
		table.insert(list, { T.shadow(kit, 2), 7.8, 0.3, 0.8 })
		for i, mood in { "roar", "joy", "plush", "peek" } do
			local x = -7.6 + (i - 1) * 4
			table.insert(list, { T.arm(kit), x + 0.95, -2.3, 1, CFrame.new(0, 0, -0.4) })
			table.insert(list, { T.arm(kit, true), x - 0.95, -2.3, 1, CFrame.new(0, 0, -0.4) })
			table.insert(list, { T.monster(kit), x, -1.6, 1 })
			table.insert(list, { T.face(kit, mood), x, -1.6, 1, near })
		end
		table.insert(list, { T.door(kit), 8.6, -5, 0.42 })
		return list
	end, 11)
end
