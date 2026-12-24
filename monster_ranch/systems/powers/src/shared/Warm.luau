--!strict
--[[
	Warm: the law of an ember sky (design/wild/NUMBERS.md 21.2). As long as it lasts, warm air stands over every chimney, lamp and oven. Whoever
	jumps into it is lifted: a kitten as high as the roof and a little more, a horse half as high, a house and a hill not at all. Up there it
	lets her hang until she steers out of it. Pure, the same on both sides.

		Warm.is(recipe) -> boolean
		Warm.column(thing, size, floor) -> { key, x, z, r, foot, top }      size = how large the thing is now, floor = the ground under it
		Warm.lift(columns, x, y, z, size) -> 0..1, column | nil               for Powers:Air: so many sixtieths of 60 studs a second
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Natures = require(script.Parent.Natures)

local clamp, max, min = math.clamp, math.max, math.min

export type Column = { key: string, x: number, z: number, r: number, foot: number, top: number }

local Warm = {
	REACH = 60, -- studs: things so far off are asked
	OFF = 0.6, -- so far over the ground she has jumped: nobody is carried away who only walks past
}

local NATURES = { lamp = true, oven = true, house = true }
-- In the lagoon nobody has a chimney: the jellyfish are its lamps, and a tub and a pudding steam.
local WORDS = { "campfire", "steam", "geyser", "kettle", "stove", "medusa", "tub", "pudding" }
local HIGH = { 1, 0.5 } -- by her size
local LEAST, MOST = 28, 80 -- studs, for a kitten: over a lamp as small as a flower and over a house as large as a hill
local ROOM = 7 -- studs around the thing itself
local SOFT = 14 -- studs under the top in which it lifts her more and more slowly

function Warm.is(recipe: string): boolean
	if NATURES[Natures.of(recipe)] then
		return true
	end
	for _, word in WORDS do
		if string.find(recipe, word, 1, true) then
			return true
		end
	end
	return false
end

function Warm.column(thing: any, size: number, floor: number): Column
	local tall = Big.SIZES[size + 1].studs
	local grown = tall / Big.SIZES[(thing.natural or size) + 1].studs
	return {
		key = thing.key,
		x = thing.x,
		z = thing.z,
		r = clamp((thing.wide or tall) * grown / 2 + ROOM, 8, 34),
		foot = floor,
		top = clamp(tall * 1.3, LEAST, MOST),
	}
end

function Warm.lift(columns: { Column }, x: number, y: number, z: number, size: number): (number, Column?)
	local share = HIGH[size + 1]
	if not share then
		return 0, nil
	end
	local best, from = 0, nil
	for _, one in columns do
		local far = (x - one.x) ^ 2 + (z - one.z) ^ 2
		if far < one.r * one.r then
			-- at its rim it is only half as strong, so she slides out of it and does not fall off an edge
			local rim = 1 - max(0, math.sqrt(far) / one.r - 0.75) * 2
			local left = one.foot + one.top * share - y
			local lift = clamp(left / SOFT, 0, 1) * min(1, rim)
			if lift > best then
				best, from = lift, one
			end
		end
	end
	return best, from
end

return Warm
