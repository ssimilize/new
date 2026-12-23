--[[
	Dressed: a client in which one floor of the sky wears this dream, whatever day it is and whether it is ready or not.

		local dressed = require("./Dressed")(t)
		local c, Stack, Sky = dressed(place)
		dressed(place, { pets = { staticat = 60 } })     and this player owns pets of so many kilos
]]
return function(t)
	return function(place: number, more: { pets: { [string]: number }? }?)
		local pets = more and more.pets
		local h = t.TestKernel.new({ systems = if pets then { "pets" } else {} })
		local player = h:Join()
		local clients = { "world_kaiju" }
		local c = t.ClientHarness.new(h, player, { clients = clients })
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(3)
		if pets then
			local Laws = t.Content("Laws")
			for line, kg in pets do
				h:System("Pets"):Welcome(player, line)
				h:Section(player, "Pets").pets[line].eaten = Laws.eatenFor(kg, 0)
			end
			h.kernel.State:Dirty(player, { "profile", "Pets", "pets" })
			h.kernel.State:FlushAll()
		end
		local Content = c.world.game:GetService("ReplicatedStorage").Content
		local Dreams = c:require(Content.Dreams)
		for _, row in Dreams.All do
			if row.id == "kaiju" then
				Dreams.List, Dreams.On, Dreams.FLOORS = { row }, true, { place }
			end
		end
		local Stack = c.kernel.Core.World.Stack
		Stack:Wear(0, 9)
		assert(Stack:Look(place).id == "kaiju", "the floor does not wear the dream")
		return c, Stack, c:require(Content.Sky)
	end
end
