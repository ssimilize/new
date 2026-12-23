-- The drawings of the angel set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, U = require(HeroFx.Preview), require(HeroFx.Build.Choir)
	P.board(s, "sixwings", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.9)
		for i, mood in { "shut", "sing", "left", "right", "shame", "wrong", "puff", "joy" } do
			table.insert(list, { U.bird(kit, (i - 1) % 3 + 1, mood), -9.6 + i * 1.95, 4.6, 0.8 })
		end
		table.insert(list, { U.wing(kit, 1), 7.4, 4.4, 0.8 })
		table.insert(list, { U.wing(kit, 2, true), 9.0, 4.4, 0.8 })
		table.insert(list, { U.halo(kit), 7.4, 2.4, 0.9 })
		for i = 1, 3 do
			table.insert(list, { U.cloud(kit, i), -8.8 + i * 2.6 - 1, 2.6, 1.15 })
			table.insert(list, { U.note(kit, i), 0.0 + i * 1.3, 2.4, 0.8 })
		end
		table.insert(list, { U.feather(kit), 6.0, 3.0, 1.2 })
		for i, mood in { "sleep", "peek", "smile" } do
			table.insert(list, { U.rays(kit), -10.6 + i * 2.9, -0.3, 0.85, CFrame.new(0, 0, 0.2) })
			table.insert(list, { U.sun(kit, mood), -10.6 + i * 2.9, -0.3, 0.85 })
		end
		table.insert(list, { U.lift(kit), 2.0, -4.6, 0.8 })
		table.insert(list, { U.panel(kit), 4.6, -4.6, 0.8 })
		table.insert(list, { U.hand(kit), 2.0, -0.85, 0.8, near })
		for i = 1, 3 do
			table.insert(list, { U.wings(kit, i), 8.0, -1.8, 0.42, CFrame.new(0, 0, 0.6 * (i - 2)) })
		end
		table.insert(list, { U.bank(kit), -6.2, -3.6, 0.8 })
		table.insert(list, { U.bank(kit, true), -6.8, -3.6, 0.8 })
		return list
	end, 11)
end
