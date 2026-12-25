--!strict
--[[
	Dyed (design/wild/NUMBERS.md 22.44): every sunrise lays a small weather over one known place of each open land, until the next one. The
	same for everybody on every server, worked out from the time alone. Within R studs the law of that weather holds, and whoever wins there
	has a ribbon of it on her flag (caps writes it, client/Flags hangs it). It pays nothing.

		Dyed.sun(now) -> day               the how manieth sunrise is behind us
		Dyed.at(land, day) -> { id, coat } | nil      a place whose flags one sees; never the same one, nor the same weather, twice in a row
		Dyed.over(list, x, z) -> coat | nil           list = { { x, z, coat } }: the places as they lie today
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

local Dyed = { R = 45, RISES = 6 }

function Dyed.sun(now: number): number
	return math.floor(now / Lands.DAY - Dyed.RISES / 24)
end

local function known(land: string): { string }
	local list = {}
	for _, row in (Config.PLACES :: any)[land] or {} do
		local kind = (Config.KINDS :: any)[row.kind]
		if kind.well and not row.later and not kind.bodies then
			table.insert(list, row.id)
		end
	end
	return list
end

-- One after the other through a shuffled list, a new shuffle each round: everybody's turn comes, and none comes twice in a row.
local function turn(what: string, list: { any }, day: number): any
	local n = #list
	if n < 3 then
		return list[day % n + 1]
	end
	local function order(round: number): { number }
		local rng, out = Rng.new(Rng.seed("dyed", what, round)), {}
		for i = 1, n do
			out[i] = i
		end
		for i = n, 2, -1 do
			local j = 1 + math.floor(rng:Next() * i)
			out[i], out[j] = out[j], out[i]
		end
		return out
	end
	local round = day // n
	local now, before = order(round), order(round - 1)
	if now[1] == before[n] then
		now[1], now[2] = now[2], now[1]
	end
	return list[now[day % n + 1]]
end

function Dyed.at(land: string, day: number): { id: string, coat: string }?
	local list = known(land)
	if #list == 0 then
		return nil
	end
	return { id = turn(land, list, day), coat = turn(land .. " sky", Coats.List, day).id }
end

function Dyed.over(list: { any }, x: number, z: number): string?
	for _, one in list do
		if (one.x - x) ^ 2 + (one.z - z) ^ 2 < Dyed.R * Dyed.R then
			return one.coat
		end
	end
	return nil
end

return Dyed
