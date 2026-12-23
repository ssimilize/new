-- The drawings of the streaming cat set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, C = require(HeroFx.Preview), require(HeroFx.Build.Chat)
	P.board(s, "streamcat", function(kit)
		local list = {}
		for i, mood in { "hi", "cross", "love", "sleep", "wow", "shy" } do
			table.insert(
				list,
				{ C.bubble(kit, (i - 1) % 4 + 1, mood, i % 2 == 0), -10.6 + (i - 1) * 2.1, 4.6, 0.85 }
			)
		end
		for i = 1, 3 do
			table.insert(list, { C.heart(kit, i), 2.2 + i * 1.7, 4.7, 0.75 })
		end
		table.insert(list, { C.arrow(kit), 9, 5.4, 1.1 })
		for i = 1, 6 do
			table.insert(list, {
				C.cat(kit, i, ({ "open", "joy", "sleep", "wow", "open", "joy" })[i]),
				-10.6 + (i - 1) * 2.3,
				2.3,
				0.8,
			})
		end
		table.insert(list, { C.hang(kit, 1), 3.4, 3.3, 0.8 })
		table.insert(list, { C.window(kit, 2, "open"), 6, 2.1, 1 })
		table.insert(list, { C.window(kit, 5, "sleep"), 9.2, 2.1, 1 })
		for i, text in { "3", "640", "1 000 000", "z z z" } do
			table.insert(list, { C.counter(kit, text), -10 + i * 0.9 + (i - 1) * 2.1, 0.7, 0.75 })
		end
		table.insert(list, { C.bar(kit), 5.8, 0.4, 0.8 })
		table.insert(list, { C.fill(kit), 5.8 - 2, 0.4, 0.8, CFrame.new(0, 0, -0.1) })
		for i = 1, 3 do
			table.insert(list, { C.sprite(kit, i), -12.4 + i * 2.2, -4.6, 0.8 })
		end
		table.insert(list, { C.corner(kit), -5.2, -4.4, 0.8 })
		table.insert(list, { C.pile(kit, 2, false), -1.4, -4.6, 3.4 })
		table.insert(list, { C.pile(kit, 1, true), 4.6, -4.6, 3.2 })
		table.insert(list, { C.flood(kit), 9.6, -3.2, 0.9 })
		return list
	end, 11)
end
