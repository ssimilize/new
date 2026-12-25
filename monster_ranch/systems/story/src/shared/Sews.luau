--[[
	Sews: has a tailor sewn something for her? One piece a day from all of them, one a week out of the suitcase of the shop (systems/hero_studio,
	NUMBERS.md 20 and 22); what she does not fetch waits. Nobody ever told her: whoever follows only the light would walk past three open doors.
	Only when she has twice what it costs, so that the light never talks her out of the next step of her home.

		Sews({ save = profile.HeroStudio, bag = { star, stuff }, now, at = { x, z } }) -> { { id, x, z, path, away } }, { [id] = true }
		      the nearest door of each kind, "coat" and "coat shop", as rows for Pull.new: x, z = where one asks, path = a piece she can
		      pay, away = in another land; and which of the two hands are empty: she has fetched it
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Wardrobe = require(ReplicatedStorage.Content.Wardrobe)
local Rows = require(ReplicatedStorage.Systems.HeroStudio.Rows) :: any
local Rules = require(ReplicatedStorage.Systems.HeroStudio.Rules) :: any
local Tailors = require(ReplicatedStorage.Systems.HeroStudio.Tailors) :: any

local TWICE = 2
local DOOR = Vector3.new(-2, 0, 5) -- hero_studio client/Shop

return function(has: any): ({ any }, { [string]: boolean })
	local save, bag = has.save, has.bag or {}
	local best, empty = {} :: { [string]: any }, {}
	if not save then
		return {}, empty
	end
	for land, row in Tailors.ById do
		local id = row.from or "tailor/" .. land
		local what = if row.from then "coat " .. row.from else "coat"
		local at = Lands.at(row.x, row.z)
		if Rules.hands(save, id, has.now) < 1 then
			empty[what] = true
		elseif Wardrobe.ById[id] and at and Lands.open(at) then
			local mine = if row.from
				then (bag.star or {}).all or 0
				else (bag.stuff or {})[Lands.ById[land].stuff] or 0
			local path, price = nil, math.huge
			for _, one in Rules.offer(save, id, Calendar.day(has.now)) do
				local n = Rows.ById[one].way.n
				if n and n < price and n * TWICE <= mine then
					path, price = one, n
				end
			end
			local door, turn = row.door or DOOR, math.rad(row.turn)
			local x = row.x + math.cos(turn) * door.X + math.sin(turn) * door.Z
			local z = row.z - math.sin(turn) * door.X + math.cos(turn) * door.Z
			local far = (x - has.at.x) ^ 2 + (z - has.at.z) ^ 2
			if path and (not best[what] or far < best[what].far) then
				best[what] = {
					id = what,
					x = x,
					z = z,
					path = path,
					far = far,
					away = if at ~= Lands.at(has.at.x, has.at.z) then true else nil,
				}
			end
		end
	end
	local list = {}
	for _, what in { "coat", "coat shop" } do
		if best[what] then
			table.insert(list, best[what])
		end
	end
	return list, empty
end
