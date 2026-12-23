-- The drawings of the fox set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, U = require(HeroFx.Preview), require(HeroFx.Build.Fox)
	P.board(s, "foxlantern", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.4)
		for i = 1, 5 do
			table.insert(list, { U.mask(kit, i), -8.2 + i * 1.7, 4.0, 1.35 })
		end
		table.insert(list, { U.back(kit), 2.0, 4.0, 1.35 })
		table.insert(list, { U.leaf(kit), 3.9, 4.2, 1.2 })
		for i, mood in { "calm", "caught", "blush" } do
			local x = -8.6 + i * 2.5
			table.insert(list, { U.pot(kit), x, 0.6, 0.95 })
			table.insert(list, { U.potFace(kit, mood), x, 0.6, 0.95, near })
		end
		for i = 1, 3 do
			table.insert(list, { U.puff(kit, i), 0.2 + i * 2.1 - 1, 1.6, 0.85 })
		end
		table.insert(list, { U.head(kit), 7.2, 3.6, 0.95 })
		table.insert(list, { U.face(kit, "open"), 7.2, 3.6, 0.95, near })
		table.insert(list, { U.head(kit), 7.4, 0.6, 0.95 })
		table.insert(list, { U.face(kit, "wink"), 7.4, 0.6, 0.95, near })
		table.insert(list, { U.body(kit), 4.2, -3.4, 0.7 })
		table.insert(list, { U.tail(kit), 8.4, -3.6, 0.8 })
		table.insert(list, { U.gate(kit, true), -6.2, -3.6, 0.3 })
		table.insert(list, { U.lamps(kit, true), -6.2, -3.6, 0.3, CFrame.new(0, 0, 0.3) })
		table.insert(list, { U.gate(kit, false), -2.0, -3.6, 0.28 })
		table.insert(list, { U.lamps(kit, false), -2.0, -3.6, 0.28, CFrame.new(0, 0, 0.3) })
		for i = 1, 3 do
			table.insert(list, { U.flower(kit, i, i == 3), 1.5 + i * 1.5, -0.6, 0.7 })
		end
		return list
	end, 10)
end
