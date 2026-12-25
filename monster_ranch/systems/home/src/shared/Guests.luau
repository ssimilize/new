--!strict
--[[
	Guests: who comes to look at a ranch, chosen by what stands there (design/wild/NUMBERS.md 6). Every family likes one kind of
	thing, everything from its own land, and large things more than small ones.

		Guests.taste(line) -> "house" | "bounce" | ...           what this family likes best
		Guests.joy(line, piece) -> 0..                           how much it likes this one
		Guests.pick(pieces, likes, user, period, extra) -> { { line, stuff, slot, body, gift = { kind, id, n } } }
		      always the same for the same ranch, player and hour. likes: who has been here comes back sooner
		      body = 0..2: how large it comes, mostly a kitten, seldom a house
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Foods = require(replicated.Content.Foods)
local Lands = require(replicated.Content.Lands)
local Lines = require(replicated.Content.Lines)
local Config = require(script.Parent.Config)
local Kinds = require(script.Parent.Kinds)
local Rules = require(script.Parent.Rules)
local Things = require(script.Parent.Things)

export type Guest = {
	line: string,
	stuff: string,
	slot: string,
	body: number,
	gift: { kind: string, id: string, n: number } | false,
}

local Guests = {}

local TASTES = { "house", "bounce", "wet", "ring", "leaf", "spin", "beast", "plain" }

local tastes: { [string]: string } = {}
for index, line in Lines.List do
	tastes[line.id] = TASTES[(index * 3) % #TASTES + 1] -- the four of one land like four different things
end

function Guests.taste(line: string): string
	return tastes[line]
end

function Guests.joy(line: string, piece: { recipe: string, size: number }): number
	local thing = Things.get(piece.recipe)
	if not thing or thing.kind == "work" then
		return 0
	end
	local joy = if Kinds.of(piece.recipe) == tastes[line] then 3 else 0.05 -- everybody is a little curious
	if thing.world == Lines.ById[line].world then
		joy += 1
	end
	return joy * (1 + 0.5 * piece.size)
end

-- Whole numbers from a seed, the same on every machine.
local function dice(seed: number): (number) -> number
	local state = seed % 2147483647
	return function(most: number): number
		state = (state * 16807 + 11) % 2147483647
		return state // 127 % most + 1
	end
end

local function gift(line: string, roll: (number) -> number): { kind: string, id: string, n: number }
	local sum = 0
	for _, row in Config.GIFTS do
		sum += row[3] :: number
	end
	local at, chosen = roll(sum), nil
	for _, row in Config.GIFTS do
		at -= row[3] :: number
		if at <= 0 and not chosen then
			chosen = row
		end
	end
	local kind, n = (chosen :: any)[1], (chosen :: any)[2]
	local world = Lines.ById[line].world
	local id = "all"
	if kind == "stuff" then
		id = Lands.ById[world].stuff
	elseif kind == "treat" then
		local own = {}
		for _, food in Foods.List do
			if food.world == world then
				table.insert(own, food.id)
			end
		end
		id = own[roll(#own)]
	elseif kind == "seed" then
		kind, id = "thing", Config.SEED.id
	elseif kind == "thing" then
		id = Decor.Season[roll(#Decor.Season)].id
	end
	return { kind = kind, id = id, n = n }
end

function Guests.pick(
	pieces: { [string]: any },
	likes: { [string]: number },
	user: number,
	period: number,
	extra: number
): { Guest }
	local slots = {}
	for slot, piece in pieces do
		local thing = Things.get(piece.recipe)
		if thing and thing.kind ~= "work" then
			table.insert(slots, slot)
		end
	end
	table.sort(slots)
	local most = math.min(Config.GUESTS.most, math.ceil(#slots / Config.GUESTS.each)) + extra
	if #slots == 0 then
		return {}
	end
	local open = {}
	for _, land in Rules.lands() do
		open[land.id] = true
	end
	local pool, sum = {}, 0
	for _, line in Lines.List do
		if line.rarity <= 3 and open[line.world] then -- legends are met out there
			local joy, best, found = 0, 0, nil
			for _, slot in slots do
				local one = Guests.joy(line.id, pieces[slot])
				joy += one
				if one > best then
					best, found = one, slot
				end
			end
			if found then
				local weight = math.ceil(4 * joy / line.rarity) * (if likes[line.id] then 6 else 1)
				sum += weight
				table.insert(pool, { line = line, weight = weight, slot = found })
			end
		end
	end
	local roll, list = dice(user * 31 + period * 7919), {}
	while #list < most and #pool > 0 do
		local at = roll(sum)
		for index, one in pool do
			at -= one.weight
			if at <= 0 then
				table.remove(pool, index)
				sum -= one.weight
				local size = roll(10)
				table.insert(list, {
					line = one.line.id,
					stuff = Lands.ById[one.line.world].stuff,
					slot = one.slot,
					body = if size <= 5 then 0 elseif size <= 9 then 1 else 2,
					gift = gift(one.line.id, roll),
				})
				break
			end
		end
	end
	return list
end

-- One she has asked for herself comes to a ranch where nothing but workplaces stand, too: it looks at one of those. nil: a legend, or its
-- land is not there yet, or nothing stands at all.
function Guests.called(pieces: { [string]: any }, line: string, user: number, period: number): Guest?
	local row, slots = Lines.ById[line], {}
	for slot in pieces do
		table.insert(slots, slot)
	end
	local open = false
	for _, land in Rules.lands() do
		open = open or row ~= nil and land.id == row.world
	end
	if not open or row.rarity > 3 or #slots == 0 then
		return nil
	end
	table.sort(slots)
	local roll = dice(user * 31 + period * 7919)
	return {
		line = line,
		stuff = Lands.ById[row.world].stuff,
		slot = slots[roll(#slots)],
		body = roll(2) - 1,
		gift = gift(line, roll),
	}
end

return Guests
