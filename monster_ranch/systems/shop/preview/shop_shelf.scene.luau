-- The shelf: trying on, another box, who gets it, a present that waits.
-- python tools/shot.py shop/shop_shelf --strip 2 --size 568x320
return function(s)
	local c, server, p
	c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "toys", "shop" },
		clients = { "pets", "worlds", "world_toon", "ranch", "decor", "toys", "shop" },
	}, function(client, h, player)
		server, p = h, player
		for _, line in { "staticat", "budling", "cindlet" } do
			h:System("Pets"):Welcome(player, line)
		end
		local replicated = client.world.game:GetService("ReplicatedStorage")
		for index, row in client:require(replicated.Content.Shop).List do
			row.product = 1000 + index
		end
		for index, name in { "Mika", "Noor", "Tomasz" } do
			local there = client.Instance.new("Player")
			there.Name, there.DisplayName, there.UserId = name, name, 700 + index
			there.Parent = client.world.game:GetService("Players")
		end
	end)
	s:Avatar(s.Content.Sky.plot(1) * CFrame.new(30, 3, 0))
	c:Advance(3, 1 / 20)
	c.kernel.Core.World.Kit:Ready(
		{ "toon/hat_party", "toon/hat_crown", "jelly/hat_duck", "jelly/hat_shark" },
		20
	)
	c:Advance(9, 1 / 20)
	local shop = c.kernel:Get("Shop")
	shop:Open()
	c:Advance(3, 1 / 20)
	s:Shot("the shelf")
	c:Click(c.playerGui:FindFirstChild("Box_box_jelly", true))
	c:Advance(2.6, 1 / 20)
	s:Shot("another box")
	c:Click(c.playerGui:FindFirstChild("ForAFriend", true))
	c:Advance(1.5, 1 / 20)
	s:Shot("who gets it")
	table.insert(
		server:Section(p, "Shop").waiting,
		{ receipt = "r1", id = "box_plush", to = 701, name = "Mika" }
	)
	server.kernel.State:Dirty(p, { "profile", "Shop", "waiting" })
	c:Click(c.playerGui:FindFirstChild("GiftBack", true))
	c:Advance(1.5, 1 / 20)
	s:Shot("a present waits")
end
