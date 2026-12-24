--[[
	Dressed: a client in which one floor of the sky wears this dream, whatever day it is and whether it is ready or not.

		local dressed = require("./Dressed")(t)
		local c, Stack, Sky = dressed(place)
]]
return function(t)
	return function(place: number, more: { string }?)
		local h = t.TestKernel.new({ systems = {} })
		local clients = { "world_academy" }
		for _, name in more or {} do
			table.insert(clients, name)
		end
		local c = t.ClientHarness.new(h, h:Join(), { clients = clients })
		c.kernel.Prefs.Auto(false)
		c.kernel.Prefs.Quality(3)
		local Content = c.world.game:GetService("ReplicatedStorage").Content
		local Dreams = c:require(Content.Dreams)
		for _, row in Dreams.All do
			if row.id == "academy" then
				Dreams.List, Dreams.On, Dreams.FLOORS = { row }, true, { place }
			end
		end
		local Stack = c.kernel.Core.World.Stack
		Stack:Wear(0, 9)
		assert(Stack:Look(place).id == "academy", "the floor does not wear the dream")
		return c, Stack, c:require(Content.Sky)
	end
end
