--[[
	Dress: every kind of play is written with the things of Toon Meadows; in another land the same things are made of what that land is made
	of. A snail in Plush Hills is sewn, in Jelly Lagoon one sees through it.

		Dress.of(shelf, land) -> shelf      the same one, only its Kit gives the things of this land
		Dress.name(kit, land, name) -> the recipe that is put up for "toon/..." there: one of the land's own, else name@stuff
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)

local Dress = {}

local shelves: { [string]: any } = {}

function Dress.name(kit: any, land: string, name: string): string
	local plain = string.match(name, "^toon/(.+)$")
	if land == "toon" or not plain then
		return name
	end
	local own = land .. "/" .. plain
	return if string.match(plain, "^task_") and kit:Has(own)
		then own
		else name .. "@" .. Lands.ById[land].stuff
end

function Dress.of(shelf: any, land: string): any
	if land == "toon" then
		return shelf
	elseif not shelves[land] then
		local kit = shelf.Kit
		shelves[land] = setmetatable({
			Kit = {
				Put = function(_, name, ...)
					return kit:Put(Dress.name(kit, land, name), ...)
				end,
				Drop = function(_, thing)
					kit:Drop(thing)
				end,
				Has = function(_, name)
					return kit:Has(Dress.name(kit, land, name))
				end,
				Expect = function(_, names, ...)
					local list = {}
					for n, name in if type(names) == "table" then names else { names } do
						list[n] = Dress.name(kit, land, name)
					end
					return kit:Expect(list, ...)
				end,
			},
		}, { __index = shelf })
	end
	return shelves[land]
end

return Dress
