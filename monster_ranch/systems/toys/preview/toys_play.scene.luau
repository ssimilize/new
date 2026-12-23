-- One thumb plays: the ball in the hand, a throw, a food for a pet, hats, the basket.
-- python tools/shot.py toys/toys_play --strip 3 --size 568x320
return function(s)
	local Laws, Sky = s.Content.Laws, s.Content.Sky
	local plot = Sky.plot(1)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "toys" },
		clients = { "pets", "worlds", "world_toon", "ranch", "decor", "toys" },
	}, function(c, h, player)
		local Pets = h:System("Pets")
		for _, line in { "staticat", "cindlet", "budling", "bubblin", "mudpuff" } do
			Pets:Welcome(player, line)
		end
		h:System("Pets"):AddHearts(player, "staticat", 40)
		local save = h:Section(player, "Pets").pets
		save.bubblin.eaten = Laws.eatenFor(60000, 0)
		save.budling.eaten = Laws.eatenFor(900, 0)
		h:System("Worlds"):Reach(player, 500)
		for _, id in { "toon_crown", "toon_party", "toon_mushroom", "toon_chef" } do
			h:System("Toys"):Give(player, id, "gift")
		end
		h:Advance(2)
		for line, hat in
			{
				staticat = "toon_party",
				cindlet = "toon_chef",
				budling = "toon_crown",
				bubblin = "toon_mushroom",
			}
		do
			c:Request("Toys.Wear", { line = line, hat = hat })
		end
	end)
	s:Avatar(plot * CFrame.new(30, 3, 0))
	c:Advance(3, 1 / 20)
	-- The meadow and everything one can hold are made, and the words about the presents are gone, before the first picture.
	local Kit = c.kernel.Core.World.Kit
	Kit:Ready(Kit:Names("toon"), 90)
	c:Advance(16, 1 / 10)
	local toys = c.kernel:Get("Toys")
	local hand = toys:_parts().hand
	local V = Vector3.new
	local function at(spot)
		local p = workspace.CurrentCamera:WorldToScreenPoint(plot * spot)
		return Vector2.new(p.X, p.Y)
	end
	toys:Play("toy", "toon_ball")
	c:Advance(5, 1 / 20)
	s:Shot("in the hand")
	local finger = c:Finger(at(hand.look + V(6, 0, 9)))
	c:Advance(0.3, 1 / 30)
	s:Shot("aiming")
	finger:Up()
	c:Advance(0.75, 1 / 30)
	s:Shot("in the air")
	c:Advance(2.6, 1 / 30)
	s:Shot("fetched")
	toys:Play("food", "carrot")
	c:Advance(3, 1 / 20)
	local member
	for _, one in hand.crew.all do
		if not one.giant and (not member or one.line < member.line) then
			member = one
		end
	end
	finger = c:Finger(at(hand.look + V(-1, 1, -3)))
	finger:Move(at(member:At() + V(0, member.body.height / 2, 0)))
	c:Advance(0.3, 1 / 30)
	s:Shot("a carrot for her")
	finger:Up()
	c:Advance(0.9, 1 / 30)
	s:Shot("she eats")
	c:Advance(1.6, 1 / 30)
	s:Shot("after it")
	c:Advance(2, 1 / 20)
	hand:Close()
	toys:Open("food")
	c:Advance(1.2, 1 / 20)
	s:Shot("basket")
	c.kernel.Router:Close("Toys.Basket")
	c:Advance(0.6, 1 / 20)
	toys:Open("hat")
	c:Advance(1.5, 1 / 20)
	s:Shot("hats")
end
