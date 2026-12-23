--!strict
--[[
	Star Birth, the rules: who may leave, who lifts her, and what the button shows before it is pressed. Pure: the
	server decides with `preview`, and the client shows the same numbers.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Config = require(script.Parent.Config)

export type Pet = { line: string, kg: number, rank: number }
export type Purse = {
	flight: number?, -- stars the last flight brought (profile.Flight.last)
	jar: number?, -- stars that lie ready
	crew: number?, -- pets on the back
}
export type Back = { stars: number, flights: number?, seconds: number? }
export type Preview = {
	ready: boolean,
	reason: string?, -- "too_light" or "others_light"
	missing: { her: number, others: number }, -- kg, 0 when it is enough
	kg: number, -- what she weighs now
	others: number, -- what lifts her
	before: number, -- kg of the whole team
	after: number,
	share: number, -- of the team's weight that is gone: one half at most when she is ready
	metres: { before: number, after: number }, -- the ruler
	rank: number, -- her new one
	times: number, -- so many times a star counts for her then
	nextKg: number, -- when she can leave again
	back: Back,
}

local Rules = {}

-- Sums of kilograms are a hair off sometimes; a hair never stops a birth.
local HAIR = 1e-9

local function missing(kg: number, need: number): number
	return if kg >= need * (1 - HAIR) then 0 else need - kg
end

-- Who jumps for her: the rest of the team, the heaviest last, so it gets louder and louder. As heavy as each
-- other: in the order of the team.
function Rules.jumpers(team: { Pet }, line: string): { Pet }
	local rows: { { pet: Pet, slot: number } } = {}
	for slot, pet in team do
		if pet.line ~= line then
			table.insert(rows, { pet = pet, slot = slot })
		end
	end
	table.sort(rows, function(a, b)
		return if a.pet.kg ~= b.pet.kg then a.pet.kg < b.pet.kg else a.slot < b.slot
	end)
	local list = {}
	for index, row in rows do
		list[index] = row.pet
	end
	return list
end

-- What a star is worth at this height, without steps between the worlds.
local function worth(metres: number): number
	local z = Laws.z(metres)
	local place = math.floor(z) + 1
	local low, high = Laws.starValue(place), Laws.starValue(place + 1)
	return low * (high / low) ^ (z % 1)
end

-- Until she weighs `kg` again. The jar is hers at once, then every star of every flight. A flight pays as the
-- last one did, less by as much as the stars are worth less where the lighter team gets to.
function Rules.back(kg: number, others: number, rank: number, purse: Purse?): Back
	local need = math.ceil(Laws.eatenFor(kg, rank))
	local pay = purse and purse.flight or 0
	if pay < 1 then
		return { stars = need }
	end
	local crew = purse and purse.crew or 0
	local full = worth(Laws.ruler(others + kg, crew))
	local eaten, flights = purse and purse.jar or 0, 0
	while eaten < need and flights < Config.MOST_FLIGHTS do
		eaten += pay * worth(Laws.ruler(others + Laws.kg(eaten, rank), crew)) / full
		flights += 1
	end
	return { stars = need, flights = flights, seconds = flights * Config.CYCLE }
end

-- `team` = the jumpers. nil only for a pet that is not among them: there is nothing to show then.
function Rules.preview(team: { Pet }, line: string, purse: Purse?): Preview?
	local her: Pet? = nil
	local others = 0
	for _, pet in team do
		if pet.line == line then
			her = pet
		else
			others += pet.kg
		end
	end
	if not her then
		return nil
	end
	local floor = Laws.starReadyKg(her.rank)
	local short = {
		her = missing(her.kg, floor),
		others = missing(others, math.max(her.kg, floor)), -- they have to lift her as she will be then
	}
	local crew = purse and purse.crew or 0
	local before, after = others + her.kg, others + Laws.NEWBORN_KG
	local rank = her.rank + 1
	return {
		ready = short.her == 0 and short.others == 0,
		reason = if short.her > 0 then "too_light" elseif short.others > 0 then "others_light" else nil,
		missing = short,
		kg = her.kg,
		others = others,
		before = before,
		after = after,
		share = 1 - after / before,
		metres = { before = Laws.ruler(before, crew), after = Laws.ruler(after, crew) },
		rank = rank,
		times = 4 ^ rank,
		nextKg = Laws.starReadyKg(rank),
		back = Rules.back(her.kg, others, rank, purse),
	}
end

return Rules
