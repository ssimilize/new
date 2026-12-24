--[[
	Block Meadow: a land of cubes in the first hour of the day. In the middle, on his hill, sits the only round one and hopes that nobody
	notices. Around him pieces of meadow with trees and wheat, windmills that sleep, square clouds, sheep as sheep should be; far away
	mountains with snow and a waterfall.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)
local Sheep = require(script.Parent.Sheep)

type Any = any

local BIG, HILL = 1.35, 1.12 -- the sheep, his hill
local HIGH = 96 -- where his hill begins
local C = CFrame.new

local LANDS = { "isle", "mine", "pond", "mill", "isle", "house", "pond", "mill", "mine", "isle", "house" }

local function near(place: Any)
	local rng = place.Rng
	local mills = {}
	place.Data.mills = mills
	local count = place:Few(math.floor(place.Height / 32))
	for index = 1, count do
		local at = place:At(0.05 + (index - 0.5) / count * 0.85, index * 0.382 + 0.1, rng:Float(128, 164))
		local live = { bob = 3, period = 8, phase = index * 0.3, far = 900 }
		if index % 4 == 0 then
			Far.Put(place, "meadow/mill", at, { scale = 0.95, shadow = false })
			mills[#mills + 1] = {
				at = at * C(0, 34.2, 14.6),
				phase = index,
				thing = place:Put("meadow/sails", at, { scale = 0.95, shadow = false, stay = true }),
			}
		else
			local land = LANDS[(index - 1) % #LANDS + 1]
			Far.Put(place, "meadow/" .. land, at, { scale = rng:Float(0.85, 1), shadow = false, live = live })
			if land == "isle" then
				local who = ({ "lamb", "pig", "cow", "hen" })[index % 4 + 1]
				local thing, life = Far.Put(
					place,
					"meadow/" .. who,
					at * C(2, 6, 0),
					{ scale = if who == "hen" then 1.3 else 0.8, shadow = false, live = live }
				)
				place:Watch(thing.instance, { life = life, near = 420, turn = 4 })
			end
		end
	end
	for index = 1, place:Few(18) do
		Far.Put(
			place,
			"meadow/cloud",
			place:At(0.03 + index * 0.05, index * 0.382 + 0.29, rng:Float(122, 176)),
			{
				scale = rng:Float(0.8, 1.4),
				shadow = false,
				live = { bob = 2, period = 7, phase = index * 0.2, far = 900 },
			}
		)
	end
end

local FAR = { "mountain", "arch", "cloud", "isle" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 26))
	for index = 1, count do
		local kind = FAR[index % #FAR + 1]
		local size = (
			if kind == "mountain" then 1.2 elseif kind == "cloud" then 2.8 elseif kind == "arch" then 1.7 else 2
		) * rng:Float(0.9, 1.15)
		Far.Put(
			place,
			"meadow/" .. kind,
			place:At(0.02 + (index - 0.5) / count * 0.86, index * 0.382 + 0.3, 380 + rng:Float(0, 40)),
			{ scale = size, shadow = false }
		)
	end
end

-- Where he sits: the top of the hill is seven cubes high.
local function seat(place: Any): CFrame
	return place:At(0, 0, 0, HIGH + 61 * HILL + 31 * BIG)
end

local Pack = {
	Id = "meadow",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		place:Put("meadow/hill", place:At(0, 0, 0, HIGH), { scale = HILL, shadow = false })
		Sheep.Build(place, seat(place), BIG)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number)
		Far.Step(place, dt)
		Sheep.Step(place, beat)
		for _, mill in place.Data.mills or {} do
			mill.thing:PivotTo(mill.at * CFrame.Angles(0, 0, beat * 0.4 + mill.phase))
		end
	end,

	-- From far away: the hill and the round one, two mountains, three pieces of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("meadow/turf", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			place:Put("meadow/hill", place:At(0, 0, 0, HIGH), { scale = HILL, shadow = false })
			place:Put("meadow/sheep", seat(place), { scale = BIG, shadow = false })
			place:Put("meadow/sheep_head", seat(place), { scale = BIG, shadow = false })
			place:Put("meadow/sheep_shy", seat(place), { scale = BIG, shadow = false })
			place:Put("meadow/mountain", place:At(0.3, 0.3, 350), { scale = 1.4, shadow = false })
			place:Put("meadow/mountain", place:At(0.6, 0.75, 350), { scale = 1.4, shadow = false })
			place:Put("meadow/cloud", place:At(0.45, 0.55, 340), { scale = 3.4, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "meadow/star",
		ring = "meadow/ring",
		glow = "meadow/glow",
		hazard = "meadow/bee",
		nest = "meadow/nest",
		cell = "meadow/cell",
	},
} :: Any

return Pack
