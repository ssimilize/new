-- The drawings of the moon witch set beside each other.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, T = require(HeroFx.Preview), require(HeroFx.Build.Witch)
	P.board(s, "moonwitch", function(kit)
		local list = {}
		local near = CFrame.new(0, 0, -0.9)
		for i = 0, 3 do
			table.insert(list, { T.book(kit, i), -8.6 + i * 2.7, 3.6, 0.95 })
		end
		table.insert(list, { T.page(kit), 1.4, 3.6, 0.95 })
		for i = 1, 4 do
			table.insert(list, { T.scribble(kit, i), 2.6 + i * 1.1, 4.4, 0.9 })
		end
		for i, kind in { "ship", "whale", "mushroom", "comet" } do
			table.insert(list, { T.actor(kit, kind), -8.6 + (i - 1) * 2.4, 2.1, 0.9 })
		end
		for i, mood in { "calm", "croak", "blink", "side" } do
			table.insert(list, { T.frog(kit, mood), 1.4 + (i - 1) * 2.4, 0.7, 0.8 })
		end
		for i, mood in { "sleep", "oh", "sulk", "look", "happy", "bliss" } do
			local x = -9 + (i - 1) * 2.1
			table.insert(list, { T.moon(kit), x, -0.7, 1 })
			table.insert(list, { T.face(kit, mood), x - 0.655, -0.7, 1, near })
		end
		for i = 1, 3 do
			table.insert(list, { T.star(kit, i), 3.4 + (i - 1) * 1.6, -0.8, 0.6 })
		end
		table.insert(list, { T.gap(kit), 8.6, -0.8, 0.9 })
		for i = 1, 5 do
			table.insert(list, { T.sign(kit, i), -9 + (i - 1) * 2.3, -3.4, 1 })
		end
		table.insert(list, { T.roof(kit), 6, -2.6, 0.42 })
		table.insert(list, { T.rod(kit), 2.2, -4.8, 0.6 })
		return list
	end, 11)
end
