--!strict
--[[
	Eggs, the rules: sizes, odds, which nest is meant when nobody picks one, and the book. The odds on the shell
	and the draw on the server come from the same function.
]]

local replicated = game:GetService("ReplicatedStorage")
local Coats = require(replicated.Content.Coats)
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
	prints: number | false, -- a twin: paw prints on the nest of her world, hers included; false when it collects none
	called: boolean, -- eight prints brought her
	gift: boolean, -- eight prints brought her coat
}
export type Page = { place: number, lines: { string }, found: number, coats: number }

local Rules = {}

local NESTS = #Worlds.List
local NEST: { [string]: number } = {}
for nest, world in Worlds.List do
	NEST[world.id] = nest
end
local WANTED = #Lines.Rarities - 1 -- paw prints bring everybody but the legendary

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

-- ─── Paw prints ──────────────────────────────────────────────────────────────────────
-- Every twin leaves one on the nest of her world; the egg after the last one is somebody who is still missing there.
-- When nobody is missing whom they could bring, that egg wears a coat its pet does not have yet. They never bring a
-- legendary and never change how likely she is.
-- `prints` = the save: how many, by world id. A twin who comes to a full nest is counted on top, for the next eight.

-- The lowest rarity that is missing in a nest, the legendary left out. nil: nobody a print could bring.
function Rules.lacks(nest: number, pets: { [string]: any }): number?
	for rarity = 1, WANTED do
		if not pets[Rules.line(nest, rarity)] then
			return rarity
		end
	end
	return nil
end

local function wears(pet: any, coat: string): boolean
	return type(pet) == "table" and type(pet.coats) == "table" and table.find(pet.coats, coat) ~= nil
end

-- The coats prints may bring to this pet: first those that nobody of her nest has, then those she lacks, and the prism, who
-- has an hour of its own, when it is the last one. Empty: she has them all.
function Rules.wardrobe(line: string, pets: { [string]: any }): { string }
	local fresh, lacking, last = {}, {}, nil
	for index, coat in Coats.List do
		if wears(pets[line], coat.id) then
			continue
		elseif index == #Coats.List then
			last = coat.id
			continue
		end
		table.insert(lacking, coat.id)
		local seen = false
		for _, sister in Lines.ByWorld[Lines.ById[line].world] do
			seen = seen or wears(pets[sister.id], coat.id)
		end
		if not seen then
			table.insert(fresh, coat.id)
		end
	end
	return if #fresh > 0 then fresh elseif #lacking > 0 then lacking elseif last then { last } else {}
end

-- The lowest rarity here that still lacks a coat, the legendary left out.
local function bare(nest: number, pets: { [string]: any }): number?
	for rarity = 1, WANTED do
		if #Rules.wardrobe(Rules.line(nest, rarity), pets) > 0 then
			return rarity
		end
	end
	return nil
end

-- What eight prints bring in a nest. nil: they rest, there is nothing left they could bring.
function Rules.goal(nest: number, pets: { [string]: any }): ("friend" | "coat")?
	return if Rules.lacks(nest, pets) then "friend" elseif bare(nest, pets) then "coat" else nil
end

-- As the save has them, also more than eight.
function Rules.counted(nest: number, prints: { [string]: number }?): number
	local count = prints and prints[Worlds.List[nest].id]
	return if type(count) == "number" then math.clamp(count, 0, 2 * Config.PRINTS) else 0
end

-- Prints on a nest, or nil when it collects none.
function Rules.prints(nest: number, pets: { [string]: any }, prints: { [string]: number }?): number?
	return if Rules.goal(nest, pets) then math.min(Rules.counted(nest, prints), Config.PRINTS) else nil
end

-- The nest is full: this rarity is in its next egg, whatever its size.
function Rules.due(nest: number, pets: { [string]: any }, prints: { [string]: number }?): number?
	return if Rules.prints(nest, pets, prints) == Config.PRINTS then Rules.lacks(nest, pets) else nil
end

-- The nest is full and calls nobody: its next egg wears a new coat.
function Rules.dressed(nest: number, pets: { [string]: any }, prints: { [string]: number }?): boolean
	return Rules.goal(nest, pets) == "coat" and Rules.counted(nest, prints) >= Config.PRINTS
end

-- What this player finds in the next egg of a nest. The server draws with it, and cards, shell and book show it.
function Rules.chances(
	nest: number,
	size: number,
	glow: number,
	pets: { [string]: any },
	prints: { [string]: number }?,
	factor: number?
): Odds
	local due = Rules.due(nest, pets, prints)
	if due then
		local odds = table.create(#Lines.Rarities, 0)
		odds[due] = 100
		return odds
	end
	local odds = Rules.odds(size, glow, factor, Rules.twin(nest, pets))
	if Rules.dressed(nest, pets, prints) then
		-- Who has every coat gives way to a sister who does not; the legendary stays as likely as she was.
		local other = bare(nest, pets) :: number
		for rarity = 1, WANTED do
			if rarity ~= other and #Rules.wardrobe(Rules.line(nest, rarity), pets) == 0 then
				odds[other] += odds[rarity]
				odds[rarity] = 0
			end
		end
	end
	return odds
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
	for rarity = 1, #odds do
		if odds[rarity] > 0 then
			return rarity
		end
	end
	return 1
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

-- The nest a line comes from.
function Rules.nest(line: string): number
	return NEST[Lines.ById[line].world]
end

-- The highest nest that was passed.
function Rules.highestNest(place: number): number
	return math.clamp(math.floor(place), 1, NESTS)
end

-- The nest a hand would pick: the highest passed one where somebody is missing whom twins can bring, then one where only
-- the legendary is, else the highest.
function Rules.defaultNest(place: number, pets: { [string]: any }): number
	local highest = Rules.highestNest(place)
	local legend
	for nest = highest, 1, -1 do
		if Rules.lacks(nest, pets) then
			return nest
		elseif not legend and not pets[Rules.line(nest, #Lines.Rarities)] then
			legend = nest
		end
	end
	return legend or highest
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
