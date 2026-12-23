-- The drawings of the robot set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, U = require(HeroFx.Preview), require(HeroFx.Build.Unit)
	P.board(s, "cometunit", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.9)
		for i, mood in { "calm", "look", "joy", "oh", "off" } do
			table.insert(list, { U.jet(kit, i % 2 + 1), -10.6 + i * 2.1, 3.7, 0.7, CFrame.new(0, 0, 0.2) })
			table.insert(list, { U.bot(kit, (i - 1) % 3 + 1, mood), -10.6 + i * 2.1, 4.4, 0.8 })
		end
		for i, name in { "cloth", "torch", "spanner" } do
			table.insert(list, { U.tool(kit, name), 0.6 + i * 1.4, 5.0, 1.0 })
		end
		table.insert(list, { U.screw(kit), 6.6, 4.5, 1.3 })
		table.insert(list, { U.comet(kit), 9.6, 2.6, 0.5 })
		table.insert(list, { U.box(kit, false), -8.8, -0.6, 0.8 })
		table.insert(list, { U.box(kit, true), -5.2, -0.6, 0.8 })
		table.insert(list, { U.plan(kit), -2.2, 0.8, 0.8 })
		for _, name in { "wing", "arm", "boot", "chest", "helmet" } do
			local at = U.PLACES[name]
			table.insert(list, { U.part(kit, name), 1.6 + at[1], -0.9 + at[2], 1, CFrame.new(0, 0, -at[3]) })
			if name ~= "chest" and name ~= "helmet" then
				table.insert(
					list,
					{ U.part(kit, name, true), 1.6 - at[1], -0.9 + at[2], 1, CFrame.new(0, 0, -at[3]) }
				)
			end
		end
		table.insert(list, { U.board(kit), 7.2, 0.4, 0.6 })
		for i, mood in { "green", "green", "green", "off", "red" } do
			table.insert(list, { U.lamp(kit, mood), 7.2 + U.LAMPS[i] * 0.6, 0.6, 0.3, near })
		end
		table.insert(list, { U.cat(kit, true), -6.2, -3.4, 2.3 })
		table.insert(list, { U.eyes(kit, "open"), -6.2, -3.4, 2.3, near })
		table.insert(list, { U.cat(kit, false), 0.4, -3.4, 2.3 })
		table.insert(list, { U.eyes(kit, "slit"), 0.4, -3.4, 2.3, near })
		table.insert(list, { U.paw(kit), 4.0, -4.6, 0.7 })
		table.insert(list, { U.gate(kit), 8.2, -3.4, 0.75 })
		table.insert(list, { U.gate(kit, true), 8.1, -3.4, 0.75 })
		return list
	end, 11)
end
