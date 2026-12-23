-- The drawings of the dragon set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, U = require(HeroFx.Preview), require(HeroFx.Build.Socks)
	P.board(s, "dragonlord", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.9)
		for i = 1, 5 do
			local x = -9.6 + i * 1.75
			table.insert(list, { U.wing(kit, i), x - 0.2, 4.4, 0.75, CFrame.new(0, 0, 0.2) })
			table.insert(list, { U.puppet(kit, i, i % 2 == 0), x, 4.4, 0.75 })
		end
		for i = 0, 6 do
			table.insert(list, { U.sock(kit, i), -9.6 + i * 0.95, 3.2, 1.0 })
		end
		for i, mood in { "cross", "wide", "wet", "cry", "joy", "wink", "roar" } do
			local x, y = 1.2 + (i - 1) % 4 * 2.5, if i > 4 then 0.4 else 3.6
			table.insert(list, { U.head(kit), x, y, 0.72 })
			table.insert(list, { U.face(kit, mood), x, y, 0.72, near })
			if mood == "cry" then
				table.insert(list, { U.tears(kit, 1), x, y, 0.72, CFrame.new(0, 0, -0.6) })
			end
		end
		table.insert(list, { U.gleam(kit), 8.7, 0.6, 0.72 })
		table.insert(list, { U.machine(kit, false), -8.0, -1.9, 0.72 })
		table.insert(list, { U.load(kit), -8.0, -0.64, 0.6, near })
		table.insert(list, { U.machine(kit, true), -4.9, -1.9, 0.72 })
		table.insert(list, { U.foam(kit, 1), -2.0, 0.4, 0.9 })
		table.insert(list, { U.foam(kit, 2), -2.0, -0.8, 0.9 })
		table.insert(list, { U.claw(kit, false), 0.4, -2.0, 0.6 })
		table.insert(list, { U.claw(kit, true), 2.4, -2.0, 0.6 })
		table.insert(list, { U.sock(kit, 0), 2.4, -1.7, 0.9, near })
		table.insert(list, { U.wings(kit), 6.8, -3.6, 0.6, CFrame.new(0, 0, 0.3) })
		table.insert(list, { U.chest(kit), 6.8, -4.6, 0.6 })
		table.insert(list, { U.heap(kit, 2), -8.0, -4.9, 1.6 })
		table.insert(list, { U.heap(kit, 1), -4.6, -4.9, 1.6 })
		table.insert(list, { U.heap(kit, 3), -1.4, -4.9, 1.4 })
		table.insert(list, { U.flood(kit), 1.8, -4.2, 0.55 })
		return list
	end, 11)
end
