--!strict
--[[
	Eggs, the rules: sizes, odds, which nest is meant when nobody picks one, and the book. The odds on the shell
	and the draw on the server come from the same function.
]]

local replicated = game:GetService("ReplicatedStorage")
local Lines = require(replicated.Content.Lines)
local Worlds = require(replicated.Content.Worlds)
local Config = require(script.Parent.Config)

export type Odds = { number } -- percent: common, uncommon, rare, legendary
export type Shell = {
	line: string,
	rarity: number,
	new: boolean,
	twins: number,
	family: number,
	up: boolean,
	coat: string | false,
	newCoat: boolean,
	size: number,
	nest: number,
}
export type Page = { place: number, lines: { string }, found: number, coats: number }

local Rules = {}

local NESTS = #Worlds.List

-- 1 small to 4 giant, by the place the flight reached.
function Rules.size(place: number): number
	return math.clamp(math.ceil(place / 2), 1, #Config.ODDS)
end

-- `glow` = glow rings caught on the way down, `factor` = events that make rare ones likelier. Common pays for it.
-- `twin` = the rarity this nest does not give to a player with one single line (Rules.twin): its share goes to uncommon.
function Rules.odds(size: number, glow: number, factor: number?, twin: number?): Odds
	local row = Config.ODDS[math.clamp(size, 1, #Config.ODDS)]
	local better = (1 + Config.GLOW * math.clamp(glow, 0, Config.GLOW_RINGS)) * (factor or 1)
	local rare, legendary = row[3] * better, row[4] * better
	local room = 100 - row[2]
	if rare + legendary > room then
		local fit = room / (rare + legendary)
		rare, legendary = rare * fit, legendary * fit
	end
	local odds = { room - rare - legendary, row[2], rare, legendary }
	if twin then
		local other = Rules.instead(twin)
		odds[other] += odds[twin]
		odds[twin] = 0
	end
	return odds
end

-- The second pet is somebody new: while one single line lives on the ranch, the nest she comes from has no twin of her.
-- `pets` = the save, by line. Returns her rarity, or nil when this nest gives everybody.
function Rules.twin(nest: number, pets: { [string]: any }): number?
	local line = next(pets)
	if line == nil or next(pets, line) ~= nil then
		return nil
	end
	for _, row in Lines.ByWorld[Worlds.List[nest].id] do
		if row.id == line then
			return row.rarity
		end
	end
	return nil
end

-- Who comes instead of the twin: the uncommon one, or the common one when the uncommon one is the single pet.
function Rules.instead(twin: number): number
	return if twin == 2 then 1 else 2
end

-- The rarity for a roll from 0 to 1. Legendaries lie at the bottom, so a lower roll is never worse.
function Rules.rarity(odds: Odds, roll: number): number
	local left = roll * 100
	for rarity = #odds, 2, -1 do
		left -= odds[rarity]
		if left < 0 then
			return rarity
		end
	end
	return if odds[1] > 0 then 1 else 2
end

-- Each nest has one line of each rarity.
function Rules.line(nest: number, rarity: number): string
	for _, row in Lines.ByWorld[Worlds.List[nest].id] do
		if row.rarity == rarity then
			return row.id
		end
	end
	error(string.format("no line of rarity %d in world %d", rarity, nest))
end

-- The highest nest that was passed.
function Rules.highestNest(place: number): number
	return math.clamp(math.floor(place), 1, NESTS)
end

-- The nest a hand would pick: the highest passed one where a line is still missing, else the highest.
function Rules.defaultNest(place: number, has: (string) -> boolean): number
	local highest = Rules.highestNest(place)
	for nest = highest, 1, -1 do
		for _, row in Lines.ByWorld[Worlds.List[nest].id] do
			if not has(row.id) then
				return nest
			end
		end
	end
	return highest
end

-- Counting eggs until the promised legendary, the promised one included.
function Rules.promise(misses: number): number
	return math.max(1, Config.PROMISE - misses)
end

-- The nine pages of the book, read off the pets: it can never disagree with them.
function Rules.book(pets: { [string]: any }): { pages: { Page }, found: number, coats: number }
	local book = { pages = {}, found = 0, coats = 0 }
	for place = 1, #Worlds.List do
		local page: Page = { place = place, lines = {}, found = 0, coats = 0 }
		for rarity = 1, #Lines.Rarities do
			local line = Rules.line(place, rarity)
			local pet = pets[line]
			table.insert(page.lines, line)
			if pet then
				page.found += 1
				page.coats += #pet.coats
			end
		end
		table.insert(book.pages, page)
		book.found += page.found
		book.coats += page.coats
	end
	return book
end

return Rules
