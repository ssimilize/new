--!strict
--[[
	Things: what can stand at a home, by the id that lies in the bag and in the save.

	  "toon/cottage"   a recipe of a land, pocketed there. Kitten-sized until somebody gives it lights
	  "toon_bouncer"   a finished piece of content/Decor with its own act. As large as a horse by nature: that costs nothing
	  "work_oven"      a workplace (content/Powers). It is moved about, never put away and never resized

		Things.get(id) -> { id, kind = "land" | "toy" | "work", natural, cap, radius, height, world } | nil
		Things.scale(thing, size) -> how much larger or smaller than it was made
		Things.wide(thing, size) -> studs of ground it keeps for itself, from its middle
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Decor = require(replicated.Content.Decor)
local Powers = require(replicated.Content.Powers)
local Config = require(script.Parent.Config)
local Measure: { [string]: { number } } = require(script.Parent.Measure) :: any

export type Thing = {
	id: string,
	kind: string,
	natural: number,
	cap: number,
	radius: number,
	height: number,
	world: string,
}

local Things = {}

local WORK = { radius = 6, height = 8 }
-- Ground, water, skies and pieces of giants: nothing one could carry home.
local NOT = {
	"far$",
	"_far_",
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

local known: { [string]: Thing | false } = {}

local function make(id: string): Thing | false
	local row = Decor.ById[id]
	if row then
		return {
			id = id,
			kind = "toy",
			natural = 1,
			cap = 3,
			radius = row.size,
			height = 8, -- they were made for a horse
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
	return {
		id = id,
		kind = "land",
		natural = 0,
		cap = 3,
		radius = math.max(0.5, size[1]),
		height = math.max(0.5, size[3] - math.max(size[2], -4)), -- what is deep in the ground does not count
		world = world,
	}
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
	if size == 1 and thing.kind ~= "land" then
		return 1
	end
	local high = Big.SIZES[size + 1].studs / math.max(thing.height, thing.radius)
	return math.min(high, Config.ROUND[size + 1] / thing.radius)
end

function Things.wide(thing: Thing, size: number): number
	return math.min(Config.WIDE, thing.radius * Things.scale(thing, size) * Config.SNUG)
end

return Things
