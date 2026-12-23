--[[
	The Moon, the last world with a name. What a pack is: core/client/World/README.md.

	Its tower is the pile of old moons, each asleep in its cradle; who is flown past wakes up. Around it: stones, biscuits,
	a toy station, a duck with sails. Everything here weighs little, so everybody hops high and comes down late.
]]

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local PAIR = 100 -- studs of a moon and its cradle

local function tower(place: Any)
	local count = math.floor(place.Height / PAIR + 0.5)
	for index = 0, count - 1 do
		local lean = CFrame.new(3 * math.sin(index * 2.1), 0, 3 * math.cos(index * 1.7))
		local cframe = lean * place:At((index + 0.55) / count, index * 0.31 + 0.08, 0)
		place:Put("moon/cradle", cframe * CFrame.Angles(0, 0, 0.07 * math.sin(index * 3)), { shadow = false })
		local capped = index % 3 == 1
		local thing, life = place:Put(if capped then "moon/old_cap" else "moon/old_nap", cframe, {
			shadow = false,
			live = { sway = 4, period = 8, far = 800 },
		})
		place:Watch(thing, {
			life = life,
			near = 420,
			turn = 2.5,
			tilt = 0.35,
			hop = if capped then 0 else 6,
			seen = function(on)
				if not capped then
					place:Swap(thing, if on then "moon/old_wake" else "moon/old_nap")
				end
			end,
		})
		if index % 2 == 0 then
			place:Put("moon/ladder", place:At((index + 0.95) / count, index * 0.31 + 0.2, 53), {
				shadow = false,
				live = { swing = 4, period = 6 },
			})
		end
	end
end

-- Somebody on an island: turns to the flyer, waves, and hops as one hops where nothing weighs much.
local function guest(place: Any, name: string, cframe: CFrame, scale: number)
	local thing, life = place:Put(name, cframe, { scale = scale, live = { hop = 2.4 * scale, period = 5 } })
	place:Watch(thing, {
		life = life,
		near = 150,
		hop = 7 * scale,
		tilt = 0.3,
		seen = if name == "moon/hare"
			then function(on)
				place:Swap(thing, if on then "moon/hare_glad" else "moon/hare")
			end
			else nil,
	})
end

-- What an island is and who lives on it: { island, { recipe, x, y, z, scale } ... }; h = hangs below, w = watches.
local HOMES: { Any } = {
	{
		"moon/isle_crater",
		{ "moon/mole", 0, -1.6, 0, 1.6, "w" },
		{ "moon/bat", 13, -5, 6, 1.6, "h" },
		{ "moon/crystals", -13, 1.6, 3, 0.8 },
	},
	{ "moon/isle_biscuit", { "moon/hare", 4, 4.4, 4, 1.7, "w" }, { "moon/rack", 0, 5, -8, 0.55 } },
	{
		"moon/isle_shard",
		{ "moon/lamp", -5, 1, -3, 1.1 },
		{ "moon/goldfish", 5, 1.2, 4, 1.4, "w" },
		{ "moon/moth", -5, 16, 9, 1, "m" },
	},
	{
		"moon/isle_crater",
		{ "moon/robot", 12, 2, 5, 1.2, "w" },
		{ "moon/hare", -13, 1.8, 4, 1.4, "w" },
		{ "moon/crystals", 0, -12, 0, -1.1 },
	},
	{
		"moon/isle_biscuit",
		{ "moon/baker", 2, 4.4, 6, 1.8, "w" },
		{ "moon/lamp", -9, 4.4, -4, 0.9 },
		{ "moon/bat", 7, -3, 2, 1.7, "h" },
	},
}

local function home(place: Any, index: number, cframe: CFrame, size: number)
	local row = HOMES[(index - 1) % #HOMES + 1]
	place:Put(row[1], cframe, { scale = size, shadow = false })
	for k = 2, #row do
		local one = row[k]
		local at = cframe * CFrame.new(one[2] * size, one[3] * size, one[4] * size)
		local scale, how = math.abs(one[5]) * size, one[6]
		if one[5] < 0 then
			at *= CFrame.Angles(math.pi, 0, 0)
		end
		if how == "w" then
			guest(place, one[1], at, scale)
		else
			place:Put(one[1], at, {
				scale = scale,
				live = if how == "h"
					then { swing = 8, period = 4 }
					elseif how == "m" then { drift = 4, bob = 2, period = 3 }
					else nil,
			})
		end
	end
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 62))
	for index = 1, count do
		local size = rng:Float(0.8, 1.2)
		local radius = rng:Float(98, 180 - 22 * size)
		local cframe = place:At(0.1 + (index - 0.5) / count * 0.84, index * 0.382 + 0.1, radius)
			* CFrame.Angles(0, rng:Float(-0.6, 0.6), 0)
		home(place, index, cframe, size)
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 46))
	for index = 1, count do
		local size = rng:Float(1.6, 2.6)
		local cframe = place:At(
			0.07 + (index - 0.5) / count * 0.88,
			index * 0.382 + 0.3,
			312 + 22 * size + rng:Float(0, 50)
		)
		local kind = index % 3
		place:Put(
			if kind == 0
				then "moon/isle_shard"
				elseif kind == 1 then "moon/isle_crater"
				else "moon/isle_biscuit",
			cframe,
			{ scale = size, shadow = false, live = { bob = 2, period = 15, far = 900 } }
		)
		if index % 2 == 0 then
			place:Put(
				"moon/crystals",
				cframe * CFrame.new(2 * size, (if kind == 2 then 4 else 2) * size, 2 * size),
				{
					scale = size * 1.4,
					shadow = false,
				}
			)
		end
	end
	-- Toys that drift around out here.
	for index = 1, 2 do
		place:Put("moon/station", place:At(0.16 + index * 0.27, index * 0.41 + 0.05, 350), {
			scale = 1.5 + 0.3 * index,
			shadow = false,
			live = { drift = 6, sway = 5, period = 18, far = 1000 },
		})
	end
	for index = 1, 3 do
		local thing, life = place:Put(
			"moon/duck",
			place:At(0.05 + index * 0.24, index * 0.47 + 0.2, if index == 2 then 150 else 318),
			{
				scale = 1.5 + 0.5 * index,
				shadow = false,
				live = { bob = 6, drift = 6, period = 14, far = 900 },
			}
		)
		place:Watch(thing, { life = life, near = 260, turn = 2, tilt = 0.4 })
	end
	-- The dark side: she sleeps with her back to everything. One does not fly past her unnoticed.
	local dark, life = place:Put("moon/old_nap", place:At(0.66, 0.62, 400), {
		scale = 1.7,
		colour = Color3.fromRGB(96, 104, 190),
		shadow = false,
		live = { bob = 3, period = 16, far = 1200 },
	})
	place:Watch(dark, {
		life = life,
		near = 420,
		turn = 1.6,
		tilt = 0.4,
		seen = function(on)
			place:Swap(dark, if on then "moon/old_wake" else "moon/old_nap")
		end,
	})
	for index = 1, place:Few(9) do
		place:Put("moon/dust", place:At(index / 10, index * 0.618, if index % 3 == 0 then 130 else 330), {
			scale = rng:Float(1, 2.2),
			shadow = false,
			live = { drift = 5, bob = 3, period = 20, far = 900 },
		})
	end
end

-- Two tin rockets race around the tower, one of them the wrong way round.
local function rockets(place: Any)
	place.Data.rockets = {}
	for index = 1, 2 do
		place.Data.rockets[index] =
			place:Put("moon/rocket", place:At(index / 3, 0, 74), { scale = 0.9, shadow = false })
	end
end

return {
	Id = "moon",
	Floor = Ceiling.Build,
	Ceiling = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		rockets(place)
	end,

	Step = function(place: Any, beat: number)
		for index, rocket in place.Data.rockets or {} do
			local way = if index == 1 then 1 else -1
			local angle = (beat / 14 * way + index * 0.37) % 1
			local share = 0.5 + 0.44 * math.sin(beat / 23 + index * 2)
			rocket:PivotTo(
				place:At(share, angle, 75)
					* CFrame.Angles(0, way * -math.pi / 2, 0)
					* CFrame.Angles(0.2 * math.sin(beat / 3), 0, beat * 0.4)
			)
		end
	end,

	-- From far away: three moons on top of each other and a ring of biscuits.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("moon/tile", place:At(0, index / 3, 205), { scale = 2, shadow = false })
			end
		else
			for index = 0, 2 do
				place:Put(
					"moon/old_nap",
					place:At((index + 0.5) / 3, index * 0.3, 0),
					{ scale = place.Height / 420, shadow = false }
				)
			end
			place:Put("moon/isle_shard", place:At(0.6, 0.4, 280), { scale = 4, shadow = false })
		end
	end,

	Moments = Moments,

	Items = {
		star = "moon/star",
		ring = "moon/ring",
		glow = "moon/glow",
		hazard = "moon/meteor",
		falls = true, -- the rule of this world: it comes across the way
		nest = "moon/nest",
		cell = "moon/cell",
	},
}
