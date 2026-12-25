--!strict
--[[
	Village, the rules: who sits down in front of which door, and what a shop has tonight. No clock and no dice of its own: the same
	ranch, player and day always give the same answer.

	  shops = { [who] = { slot, since = real day } }        who lives here (profile.Village.shops)

		Rules.most(step, now) -> n                            shops a home of that step has room for; none before content/Opening lets them in
		Rules.doors(pieces, shops) -> { slot }                houses that are large enough and still free
		Rules.likes(who, pieces, slot) -> slot | true | nil   what it likes about this house: the thing beside it, or the place itself
		Rules.comes(pieces, step, shops, user, day, now) -> who, slot | nil      somebody new sits there this morning on a suitcase
		Rules.stays(who, pieces, slot) -> boolean             does it still sit there? A lodger stays, whatever the house has become
		Rules.shelf(who, size) -> { { id, kind, size, stars } }            what the shop has: all up to the size of the house
		Rules.good(who, size, n) -> good | nil                the one for the size n = 0 to 3; nil: not tonight
		Rules.awake(hour) -> boolean
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local systems = ReplicatedStorage.Systems
local Opening = require(ReplicatedStorage.Content.Opening)
local HomeConfig = require(systems.Home.Config)
local Kinds = require(systems.Home.Kinds)
local Stack = require(systems.Home.Stack)
local Things = require(systems.Home.Things)
local Config = require(script.Parent.Config)
local Match = require(script.Parent.Match)
local Shops = require(script.Parent.Shops)

type Pieces = { [string]: any }
export type Lodger = { slot: string, since: number }
export type Lodgers = { [string]: Lodger }
export type Offer = { id: string, kind: string, size: number, stars: number }

local Rules = {}

function Rules.most(step: number, now: number): number
	if not Opening.open("shops", now, { step = step }) then
		return 0
	end
	return math.clamp(step - 1, 0, Config.MOST)
end

-- A house of a land, or a toy one can go into. It has a door for whoever comes.
function Rules.house(recipe: string): boolean
	local thing = Things.get(recipe)
	return thing ~= nil and thing.kind ~= "work" and (Stack.hollow(recipe) or Kinds.of(recipe) == "house")
end

function Rules.doors(pieces: Pieces, shops: Lodgers): { string }
	local taken = {}
	for _, one in shops do
		taken[one.slot] = true
	end
	local list = {}
	for slot, piece in pieces do
		-- What stands on something else has its door in the air.
		if not taken[slot] and not piece.on and piece.size >= Config.HOUSE and Rules.house(piece.recipe) then
			table.insert(list, slot)
		end
	end
	table.sort(list, Match.before)
	return list
end

-- A free circle that wide with its rim at the rim of the house, somewhere around it.
local function flat(yard: Match.Yard, house: Match.Spot, across: number): boolean
	local r = across / 2
	for index = 0, 15 do
		local a = index / 16 * 2 * math.pi
		local x, z = house.x + math.sin(a) * (house.wide + r), house.z + math.cos(a) * (house.wide + r)
		local free = math.sqrt(x * x + z * z) + r <= HomeConfig.FENCE
		for _, place in { HomeConfig.GATE, HomeConfig.NEST, HomeConfig.TOWN } do
			free = free and (x - place.x) ^ 2 + (z - place.z) ^ 2 >= (place.r + r) ^ 2
		end
		for _, other in yard do
			if not free then
				break
			elseif other.ground and other ~= house then
				free = (x - other.x) ^ 2 + (z - other.z) ^ 2 >= (other.wide + r) ^ 2
			end
		end
		if free then
			return true
		end
	end
	return false
end

local function liked(who: string, pieces: Pieces, yard: Match.Yard, slot: string): any
	local row, house = Shops.ById[who], yard[slot]
	if not row or not house then
		return nil
	end
	local want = row.beside
	if want.flat then
		return if flat(yard, house, want.flat) then true else nil
	elseif want.sky then
		return if #Stack.on(pieces, slot, "top") == 0 then true else nil
	end
	local best, away, count = nil, math.huge, 0
	for _, spot in Match.list(yard, want) do
		local gap = Match.gap(house, spot)
		if spot.slot ~= slot and gap <= Config.BESIDE then
			count += 1
			if gap < away then
				best, away = spot.slot, gap
			end
		end
	end
	if best and count >= (want.count or 1) then
		return best
	elseif
		want.edge and math.sqrt(house.x ^ 2 + house.z ^ 2) + house.wide >= HomeConfig.FENCE - want.edge
	then
		return true
	end
	return nil
end

function Rules.likes(who: string, pieces: Pieces, slot: string): any
	return liked(who, pieces, Match.yard(pieces), slot)
end

function Rules.stays(who: string, pieces: Pieces, slot: string): boolean
	local house = pieces[slot]
	return house ~= nil
		and not house.on
		and house.size >= Config.HOUSE
		and Rules.house(house.recipe)
		and Rules.likes(who, pieces, slot) ~= nil
end

-- Whole numbers from what is known, the same on every machine.
local function dice(a: number, b: number, most: number): number
	local state = (a * 31 + b * 7919 + 17) % 2147483647
	for _ = 1, 3 do
		state = (state * 16807 + 11) % 2147483647
	end
	return state // 127 % most + 1
end

function Rules.comes(
	pieces: Pieces,
	step: number,
	shops: Lodgers,
	user: number,
	day: number,
	now: number
): (string?, string?)
	local many = 0
	for _ in shops do
		many += 1
	end
	if many >= Rules.most(step, now) then
		return nil, nil
	end
	local doors = Rules.doors(pieces, shops)
	if #doors == 0 then
		return nil, nil
	end
	local yard, list = Match.yard(pieces), {}
	for _, row in Shops.List do
		if not row.soon and not shops[row.id] then
			for _, slot in doors do
				if liked(row.id, pieces, yard, slot) ~= nil then
					table.insert(list, { who = row.id, slot = slot })
					break -- each of them once, whoever has more doors to like
				end
			end
		end
	end
	if #list == 0 then
		return nil, nil
	end
	local one = list[dice(user, day, #list)]
	return one.who, one.slot
end

function Rules.shelf(who: string, size: number): { Offer }
	local list = {}
	for index, good in Shops.ById[who].goods do
		if index <= size + 1 then
			table.insert(
				list,
				{ id = good.id, kind = good.kind, size = index - 1, stars = Config.PRICES[index] }
			)
		end
	end
	return list
end

function Rules.good(who: string, size: number, n: number): Offer?
	return if Shops.ById[who] and n <= size then Rules.shelf(who, size)[n + 1] else nil
end

function Rules.awake(hour: number): boolean
	return hour >= Config.OPEN[1] and hour < Config.OPEN[2]
end

return Rules
