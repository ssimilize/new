--!strict
--[[
	Worlds, the rules: what a height opens, when a page is done, which medal a flight earned and what was missing
	to the next floor. Pure: server, result card and ladder ask the same functions.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Worlds = require(replicated.Content.Worlds)
local Config = require(script.Parent.Config)

export type Missing = {
	place: number, -- the place that was not reached
	metres: number, -- up to its floor
	by: string, -- "rings", "beat" or "weight": the cheapest thing that would have done it
	count: number, -- so many rings, percent of beat or kilograms on the plank
}

local Rules = {}

-- The places a height opens beyond the highest open one, from low to high.
function Rules.opened(open: number, metres: number): { number }
	local list = {}
	if metres > 0 then -- false for NaN as well
		for place = open + 1, Laws.place(metres) do
			table.insert(list, place)
		end
	end
	return list
end

-- `has(line)`: does she live here? Zones have no page.
function Rules.pageDone(place: number, has: (string) -> boolean): boolean
	local world = Worlds.List[place]
	if not world then
		return false
	end
	for _, row in Lines.ByWorld[world.id] do
		if not has(row.id) then
			return false
		end
	end
	return true
end

-- 0 none, 1 bronze, 2 silver, 3 gold.
function Rules.medal(caught: number, of: number): number
	local medal = 0
	if of >= Config.MEDAL_STARS then
		for index, share in Config.MEDALS do
			if caught / of >= share - 1e-9 then
				medal = index
			end
		end
	end
	return medal
end

-- What would have carried a flight through the next floor. `ringsOf` = rings that hung there, `beat` = 1 to 1.15,
-- `kg` = weight of the jumpers.
function Rules.missing(
	flight: { metres: number, rings: number, ringsOf: number, beat: number, kg: number }
): Missing
	local place = Laws.place(flight.metres) + 1
	local floor = Laws.floor(place)
	local push = Laws.ringPush(flight.rings)
	local need = math.ceil((floor / (flight.metres / push) - 1) / Laws.RING_PUSH - 1e-6)
	local best = 1 + Laws.GRADES[1].bonus
	local by, count
	if need <= math.min(flight.ringsOf, Laws.MAX_RINGS) then
		by, count = "rings", math.max(1, need - flight.rings)
	elseif flight.metres * best / flight.beat >= floor then
		by, count = "beat", math.ceil((floor / flight.metres * flight.beat - 1) * 100 - 1e-6)
	else
		by, count = "weight", math.ceil(flight.kg * (floor / flight.metres - 1))
	end
	return { place = place, metres = floor - flight.metres, by = by, count = count }
end

return Rules
