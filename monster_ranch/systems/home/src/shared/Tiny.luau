--!strict
--[[
	Tiny: somebody with a suitcase stands before the plank and looks for a home: one of her own small things, the picture over its head says
	which. She puts it near the plank, as small as it is by nature: whoever stood there moves in, and all who live there build something
	onto their plank. One a real day; after every fifth they feast at night.

		Tiny.pick(pieces, bag, day, user) -> recipe | nil      nil: she has nothing that would do. Then nobody comes today
		Tiny.met(pieces, recipe) -> slot | nil                 it stands there
		Tiny.built(n) -> { name }                              what stands on the plank after so many
		Tiny.feast(n) -> boolean
		Tiny.who(recipe) -> number                             the same number for whoever waits and whoever lives there

	save.tiny = { n = moved in so far, day, want = recipe | false, slot = where the last one lives }
]]

local Rules = require(script.Parent.Rules)
local Things = require(script.Parent.Things)

local Tiny = {}

Tiny.STARS = 30
Tiny.BUILDS = { "lamp", "ladder", "flag", "bridge", "string" }
local WIDE = 4 -- studs: what is wider would cover their street

local function fits(recipe: string): boolean
	local thing = Things.get(recipe) :: any
	return thing ~= nil
		and thing.kind ~= "work"
		and thing.natural == 0
		and thing.radius * Things.scale(thing, 0) <= WIDE
		and recipe ~= "home_seed" -- it would grow out of their roof
end

function Tiny.who(recipe: string): number
	local sum = 7
	for i = 1, #recipe do
		sum = (sum * 31 + string.byte(recipe, i)) % 65521
	end
	return sum
end

function Tiny.pick(pieces: { [string]: any }, bag: { [string]: number }, day: number, user: number): string?
	local near, seen, list = {}, {}, {}
	for _, slot in Rules.village(pieces) do
		near[pieces[slot].recipe] = true
	end
	local function add(recipe: string)
		if not seen[recipe] and not near[recipe] and fits(recipe) then
			seen[recipe] = true
			table.insert(list, recipe)
		end
	end
	for recipe, count in bag do
		if count > 0 then
			add(recipe)
		end
	end
	for _, piece in pieces do
		if piece.size == 0 and not piece.on then
			add(piece.recipe)
		end
	end
	table.sort(list)
	return if #list > 0 then list[(day * 7 + user) % #list + 1] else nil
end

function Tiny.met(pieces: { [string]: any }, recipe: string): string?
	for _, slot in Rules.village(pieces) do
		if pieces[slot].recipe == recipe then
			return slot
		end
	end
	return nil
end

function Tiny.built(n: number): { string }
	return table.move(Tiny.BUILDS, 1, math.min(n, #Tiny.BUILDS), 1, {})
end

function Tiny.feast(n: number): boolean
	return n > 0 and n % 5 == 0
end

return Tiny
