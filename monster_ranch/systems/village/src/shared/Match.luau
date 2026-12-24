--!strict
--[[
	Match: which things of a ranch somebody means, and how near two of them stand. Pure; Shops, Wishes and Streets ask here.

	  want = { kind = "wet" } | { words = "bed pillow" } | { ids = "work_oven work_mill" } | { work = true } | { any = true } | { flat = true }
	         several of them: one is enough. A workplace is only meant when it is named

		Match.is(recipe, want) -> boolean
		Match.yard(pieces) -> { [slot] = { slot, recipe, size, x, y, z, turn, wide, ground = nothing below it } }    without what is tucked in
		Match.gap(a, b) -> studs between their rims                 Match.list(yard, want) -> { spot }, always in the same order
		Match.front(spot) -> x, z        one stud long: where its door looks
]]

local systems = game:GetService("ReplicatedStorage").Systems
local Kinds = require(systems.Home.Kinds)
local Stack = require(systems.Home.Stack)
local Things = require(systems.Home.Things)

export type Want = { [string]: any }
export type Spot = {
	slot: string,
	recipe: string,
	size: number,
	x: number,
	y: number,
	z: number,
	turn: number,
	wide: number,
	ground: boolean,
}
export type Yard = { [string]: Spot }

local Match = {}

-- A word of a want also means it with a number or in the plural: puddle, puddles.
local function has(name: string, words: string): boolean
	for word in string.gmatch(words, "%S+") do
		for part in string.gmatch(name, "%a+") do
			if part == word or part == word .. "s" then
				return true
			end
		end
	end
	return false
end

function Match.is(recipe: string, want: Want): boolean
	local thing = Things.get(recipe)
	if not thing then
		return false
	end
	if want.ids then
		for id in string.gmatch(want.ids, "%S+") do
			if id == recipe then
				return true
			end
		end
	end
	if thing.kind == "work" then
		return want.work == true
	end
	if want.any or want.kind and Kinds.of(recipe) == want.kind then
		return true
	elseif want.words then
		-- without the land: a cat of the plush land is no plush
		if
			has(string.match(recipe, "/(.+)$") or string.match(recipe, "^%l+_(.+)$") or recipe, want.words)
		then
			return true
		end
	end
	if want.flat then
		local high, half = Stack.top(recipe)
		return high <= half -- broad and low: one can stand on it and sing
	end
	return false
end

function Match.yard(pieces: { [string]: any }): Yard
	local yard: Yard = {}
	for slot, piece in pieces do
		local thing = Things.get(piece.recipe)
		local at = thing and not Stack.tucked(pieces, slot) and Stack.spot(pieces, slot)
		if thing and at then
			yard[slot] = {
				slot = slot,
				recipe = piece.recipe,
				size = piece.size,
				x = at.x,
				y = at.y,
				z = at.z,
				turn = at.turn,
				wide = Things.wide(thing, piece.size),
				ground = piece.on == nil,
			}
		end
	end
	return yard
end

function Match.gap(a: Spot, b: Spot): number
	return math.max(0, math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) - a.wide - b.wide)
end

function Match.before(a: string, b: string): boolean
	return if #a ~= #b then #a < #b else a < b
end

function Match.list(yard: Yard, want: Want): { Spot }
	local list = {}
	for _, spot in yard do
		if Match.is(spot.recipe, want) then
			table.insert(list, spot)
		end
	end
	table.sort(list, function(a, b)
		return Match.before(a.slot, b.slot)
	end)
	return list
end

function Match.front(spot: Spot): (number, number)
	local a = math.rad(spot.turn * 45)
	return math.sin(a), math.cos(a)
end

return Match
