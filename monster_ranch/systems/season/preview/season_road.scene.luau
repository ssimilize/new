-- The road without and with the second side, a thing for the ranch, two seasons.
-- python tools/shot.py season/season_road --strip 2 --size 568x320
return function(s)
	local server, p
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "toys", "season" },
		clients = { "pets", "worlds", "world_toon", "ranch", "decor", "toys", "season" },
	}, function(_, h, player)
		server, p = h, player
		for _, line in { "staticat", "budling", "cindlet" } do
			h:System("Pets"):Welcome(player, line)
		end
		h:System("Season"):Step(player, 16)
		h:Section(player, "Season").walks.lantern.took.free1 = true
	end)
	local Kit = c.kernel.Core.World.Kit
	s:Avatar(s.Content.Sky.plot(1) * CFrame.new(30, 3, 0))
	c:Advance(3, 1 / 20)
	Kit:Ready(Kit:Names("lantern"), 90)
	c:Advance(3, 1 / 20)
	local function tap(name: string)
		c:Click(c.playerGui:FindFirstChild(name, true))
		c:Advance(1.6, 1 / 20)
	end
	c.kernel:Get("Season"):Open()
	c:Advance(3, 1 / 20)
	s:Shot("something waits")
	tap("Stop_free4")
	s:Shot("not yet")
	server:System("Season"):Unlock(p, "lantern", "shop")
	c:Advance(3.5, 1 / 20)
	tap("Stop_more1")
	s:Shot("both sides")
	tap("Stop_free3")
	s:Shot("for the ranch")
end
