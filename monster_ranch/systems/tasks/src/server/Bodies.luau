--[[
	Bodies: who and what stands around a place, for whatever does not mind who helps.

		Bodies.at(shelf, place, reach, players?) -> { { key, x, z, size, wild? } }, { player }
		    what the players ride, the friends they have set down, things somebody has made another size, wild ones; x z from the place;
		    players = how far away they still count, else Config.PAYS
]]
local Config = require(game:GetService("ReplicatedStorage").Systems.Tasks.Config)

local Bodies = {}

function Bodies.at(shelf: any, place: any, reach: number, players: number?): ({ any }, { any })
	local Big, Mount, Friends = shelf.Big, shelf.Mount, shelf.Friends
	local bodies, here = {}, Mount:Within(place.x, place.z, players or Config.PAYS)
	local function add(key: string, x: number, z: number, wild: boolean?)
		table.insert(
			bodies,
			{ key = key, x = x - place.x, z = z - place.z, size = Big:Size(key), wild = wild }
		)
	end
	for _, player in here do
		local at, key = Mount:Where(player), Mount:Lead(player)
		if at and key then
			add(key, at.x, at.z)
		end
		for _, row in if Friends.Out then Friends:Out(player) else {} do
			add(row.key, row.x, row.z)
		end
	end
	-- A thing of the land counts as soon as somebody has made it another size: what always stood there has not helped.
	for _, thing in shelf.Land:Things(place.x, place.z, reach) do
		if Big:Size(thing.key) ~= thing.natural then
			add(thing.key, thing.x, thing.z)
		end
	end
	for _, row in if shelf.Wild then shelf.Wild:Near(place.x, place.z, reach) else {} do
		add(row.key, row.x, row.z, true)
	end
	return bodies, here
end

return Bodies
