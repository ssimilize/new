--[[
	Dyed, server (rules: shared/Dyed): under the small weather of this sunrise its law holds (Land:Over). Who wins there under it is no
	business of this file: caps looks at Land:WeatherAt when Tasks.Done comes, and writes the ribbon.

		Dyed.Init(ctx, shelf, places)          Dyed.list() -> { { id, land, x, z, coat } }
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rules = require(ReplicatedStorage.Systems.Tasks.Dyed)

local Dyed = {}

local EVERY = 1 -- seconds
local list: { any } = {}

function Dyed.list(): { any }
	return list
end

function Dyed.Init(ctx: any, shelf: any, places: { [string]: any })
	list = {}
	if not shelf.Land.Over then
		return
	end
	local function reckon()
		local day = Rules.sun(ctx:Exact())
		table.clear(list)
		for _, land in Lands.List do
			local today = Lands.open(land.id) and Rules.at(land.id, day)
			local place = today and places[today.id]
			if place then
				table.insert(
					list,
					{ id = place.id, land = land.id, x = place.x, z = place.z, coat = today.coat }
				)
			end
		end
	end
	shelf.Land:Over("Tasks", function(x: number, z: number): string?
		return Rules.over(list, x, z)
	end)
	reckon()
	ctx:Every(EVERY, reckon)
end

return Dyed
