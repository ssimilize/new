--[[
	DreamCrowd: Crowd for a dream world. A dream stands on whatever floor wears it today, so the floor is dressed first, ready or not.

		return require("../../worlds/tests/DreamCrowd")("sugar", "WorldSugar", { ... })      what else Crowd takes: one, most, things
]]
local Crowd = require("./Crowd")

local PLACE = 3

return function(id: string, folder: string, options: any?)
	return function(t: any)
		local Dressed = {
			new = function(h: any, player: any, how: any)
				local c = t.ClientHarness.new(h, player, how)
				local Dreams = c:require(c.world.game:GetService("ReplicatedStorage").Content.Dreams)
				for _, row in Dreams.All do
					if row.id == id then
						Dreams.List, Dreams.On, Dreams.FLOORS = { row }, true, { PLACE }
					end
				end
				local Stack = c.kernel.Core.World.Stack
				Stack:Wear(0, 9)
				assert(Stack:Look(PLACE).id == id, "the floor does not wear the dream")
				return c
			end,
		}
		local world: any = table.clone(options or {})
		world.pack, world.place, world.folder = "world_" .. id, PLACE, folder
		world.plays = 1 -- a dream has one story
		return Crowd(world)(setmetatable({ ClientHarness = Dressed }, { __index = t }) :: any)
	end
end
