--!strict
--[[
	Things: what can stand at a home, by the id that lies in the bag and in the save.

	  "toon/cottage"   a recipe of a land, pocketed there. Kitten-sized until somebody gives it lights
	  "toon/cottage@jelly"  the same made of the stuff of another land (content/Stuffs; core bakes it), what a rare guest brings along
	  "toon_bouncer"   a finished piece of content/Decor with its own act. As large as a horse by nature: that costs nothing
	  "home_seed"      a seed, a kitten by nature; "home_bloom_jelly" what becomes of it: a house by nature, so it is free as a house
	"dream_paper_moon"  a keepsake from a dream (Keeps.luau), as large as a horse by nature
	  "made_flower"    a work (content/Works), a kitten by nature
	  "work_oven"      a workplace (content/Powers). It is moved about, never put away and never resized

		Things.get(id) -> { id, kind = "land" | "toy" | "work" | "grown" | "dream", recipe?, natural, cap, radius, height, lift, world } | nil
		Things.scale(thing, size) -> how much larger or smaller than it was made
		Things.wide(thing, size) -> studs of ground it keeps for itself, from its middle
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Decor = require(replicated.Content.Decor)
local Lands = require(replicated.Content.Lands)
local Powers = require(replicated.Content.Powers)
local Stuffs = require(replicated.Content.Stuffs)
local Works = require(replicated.Content.Works)
local Config = require(script.Parent.Config)
local Keeps = require(script.Parent.Keeps)
local Measure: { [string]: { number } } = require(script.Parent.Measure) :: any

export type Thing = {
	id: string,
	kind: string,
	natural: number,
	cap: number,
	radius: number,
	height: number,
	lift: number, -- made around its middle: so much it is raised to stand
	world: string,
	recipe: string?, -- what it looks like, when that is not its id
}

local Things = {}

local WORK = { radius = 6, height = 8 }
-- Ground, water, skies and pieces of giants: nothing one could carry home.
local NOT = {
	"far$",
	"_far_",
	"_near$", -- the second skin of a house
	"land$",
	"river",
	"brook",
	"field$",
	"street",
	"plaza",
	"sea$",
	"water",
	"sky",
	"ceil",
	"wall$",
}

local works: { [string]: boolean } = {}
for _, power in Powers.List do
	works["work_" .. power.work] = true
end

local GROWN: { [string]: Thing } = {}
local function grown(id: string, natural: number, radius: number, height: number, world: string)
	GROWN[id] = {
		id = id,
		kind = "grown",
		natural = natural,
		cap = 3,
		radius = radius,
		height = height,
		lift = 0,
		world = world,
	}
end
grown(Config.SEED.id, 0, 1.6, 3, "toon")
grown("home_brick", 1, 2.5, 8, "toon") -- what it does and looks like: systems/chain
-- The two one can live in; and the island, whose lawn is thirty studs across as a house and carries others (Stack).
local WIDE = { cake = 5.4, pumpkin = 5.4, island = 4.6 }
for _, work in Works.List do -- what comes out of a workplace, made 8 studs high; its look and act: systems/work
	grown("made_" .. work.id, 0, WIDE[work.id] or 4, 8, "toon")
end
for _, land in Lands.List do
	grown("home_bloom_" .. land.id, 2, 3, 9, land.id)
end

for id, recipe in Keeps do
	local size = Measure[recipe]
	local lift = if size[2] < -0.3 * (size[3] - size[2]) then -size[2] else 0
	GROWN["dream_" .. id] = {
		id = "dream_" .. id,
		kind = "dream",
		natural = 1,
		cap = 3,
		radius = math.max(0.5, size[1]),
		height = math.max(0.5, size[3] + lift),
		lift = lift,
		world = string.match(recipe, "^%l+") :: string,
		recipe = recipe,
	}
end

local known: { [string]: Thing | false } = {}

local make: (id: string) -> Thing | false

-- As large as the plain one; its walls inside, its lamp and what a second one costs are those of the land of its stuff.
local function foreign(plain: string, stuff: string): Thing | false
	local row, thing = Stuffs.ById[stuff], make(plain)
	if not row or not thing or thing.kind ~= "land" and thing.kind ~= "toy" or thing.world == row.land then
		return false
	end
	local other = table.clone(thing)
	other.id, other.world = plain .. "@" .. stuff, row.land
	return other
end

function make(id: string): Thing | false
	if GROWN[id] then
		return GROWN[id]
	end
	local plain, stuff = string.match(id, "^([^@]+)@(%l+)$")
	if plain and stuff then
		return foreign(plain, stuff)
	end
	local row = Decor.ById[id]
	if row then
		return {
			id = id,
			kind = "toy",
			natural = 1,
			cap = 3,
			radius = row.size,
			height = 8, -- they were made for a horse
			lift = 0,
			world = row.world,
		}
	elseif works[id] then
		return {
			id = id,
			kind = "work",
			natural = 1,
			cap = 1,
			radius = WORK.radius,
			height = WORK.height,
			lift = 0,
			world = "toon",
		}
	end
	local size = Measure[id]
	local world, name = string.match(id, "^(%l+)/(.+)$")
	if not size or not world or not name or string.find(name, "^decor_") then
		return false
	end
	for _, pattern in NOT do
		if string.find(name, pattern) then
			return false
		end
	end
	local low, high = size[2], size[3]
	local lift = if low < -0.3 * (high - low) then -low else 0 -- less than that is roots, or a wall set into the ground
	return {
		id = id,
		kind = "land",
		natural = 0,
		cap = 3,
		radius = math.max(0.5, size[1]),
		height = math.max(0.5, high + lift),
		lift = lift,
		world = world,
	}
end

-- Where it lies while it is not standing: kind and id in the bag.
function Things.bag(id: string): (string, string)
	local dream = string.match(id, "^dream_(.+)$")
	return if dream then "dream" else "thing", dream or id
end

function Things.get(id: string): Thing?
	local thing = known[id]
	if thing == nil then
		thing = make(id)
		if not thing and not Measure[id] then
			return nil -- a word somebody made up is not kept
		end
		known[id] = thing
	end
	return thing or nil
end

function Things.scale(thing: Thing, size: number): number
	if size == 1 and thing.kind ~= "land" and thing.kind ~= "dream" then -- those two were made in any size at all
		return 1
	end
	local high = Big.SIZES[size + 1].studs / math.max(thing.height, thing.radius)
	return math.min(high, Config.ROUND[size + 1] / thing.radius)
end

function Things.wide(thing: Thing, size: number): number
	return math.min(Config.WIDE, thing.radius * Things.scale(thing, size) * Config.SNUG)
end

return Things
