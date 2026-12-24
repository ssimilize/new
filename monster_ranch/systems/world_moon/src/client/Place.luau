--[[
	The Moon, the last world with a name. What a pack is: core/client/World/README.md.

	Every evening four hares climb on each other's shoulders and hang up a fresh moon: the strong one, the sleepy one, the baker,
	and the smallest in a helmet. They sway, for each stands on somebody who sways, and they look at whoever flies past. Around
	them biscuits and craters with neighbours on them, a toy station, a duck with sails, and far out the old moons, who sleep until
	somebody comes. The ground is a biscuit (Biscuit.luau). Everything here weighs little, so everybody hops high and comes
	down late.
]]

local Biscuit = require(script.Parent.Biscuit)
local Moments = require(script.Parent.Moments)

type Any = any

local TAU = 2 * math.pi
local C = Color3.fromRGB
-- From the bottom to the top: who, and the colour of their lids.
local HARES = {
	{ "moon/giant_strong", C(142, 123, 234) },
	{ "moon/giant_sleepy", nil },
	{ "moon/giant_baker", C(255, 157, 187) },
	{ "moon/giant_small", C(143, 208, 255) },
}
local TALL = 84 -- a hare from its feet to where the next one stands (Giant.TALL)
local TOP = 96 -- the moon over the head of the last one
local FOOT = 8 -- over the biscuit
local LEAN = 0.07 -- radians by which each of them leans towards whoever flies by, on top of the one below: 80 studs at the top

local function tower(place: Any)
	local size = (place.Height - FOOT - 24) / (#HARES * TALL + TOP)
	local data = place.Data
	data.hares, data.size = {}, size
	for index, row in HARES do
		local home = place:At(0, 0, 0, FOOT + (index - 1) * TALL * size)
		data.hares[index] = {
			turn = index,
			high = home.Position.Y,
			thing = place:Put(row[1], home, { scale = size, shadow = false, stay = true }),
			lids = if row[2]
				then place:Put("moon/giant_lids", home, {
					scale = size,
					colour = row[2],
					shadow = false,
					stay = true,
				})
				else nil,
		}
	end
	data.tonight = place:Put(
		"moon/fresh",
		place:At(0, 0, 0, FOOT + #HARES * TALL * size),
		{ scale = size, shadow = false, stay = true }
	)
end

-- Who stands on somebody who sways, sways more: each one starts where the one below ends.
local function balance(place: Any, beat: number, dt: number)
	local data = place.Data
	local eye = place:Eye()
	local size = data.size
	if not data.hares or math.abs(eye.Y - place.Floor - place.Height / 2) > 1100 then
		return
	end
	local base = place:At(0, 0, 0, FOOT).Position
	local lean = CFrame.identity
	-- All four want to see who comes, and the whole tower comes along.
	local over = Vector3.new(eye.X - base.X, 0, eye.Z - base.Z)
	over = if over.Magnitude > 1 then Vector3.new(over.Z, 0, -over.X).Unit * LEAN else Vector3.zero
	data.over = if data.over then data.over:Lerp(over, math.min(1, dt * 1.5)) else over
	local much = data.over.Magnitude
	local bow = if much > 0.001 then CFrame.fromAxisAngle(data.over / much, much) else CFrame.identity
	for index, hare in data.hares do
		local wind = (beat / 8 + index * 0.11) * TAU
		local swing = 0.016 + 0.006 * index
		-- On every beat they give a little in the knees.
		local bend = 1.6 * math.abs(math.sin((beat - index * 0.12) * math.pi))
		lean *= bow * CFrame.Angles(swing * math.sin(wind), 0, swing * math.cos(wind * 0.75 + 1))
		local away = eye - base
		local want = math.atan2(away.X, away.Z)
		hare.turn += ((want - hare.turn + math.pi) % TAU - math.pi) * math.min(1, dt * 2.5)
		local stand = CFrame.new(base - Vector3.yAxis * bend) * lean * CFrame.Angles(0, hare.turn, 0)
		hare.thing:PivotTo(stand)
		if hare.lids then
			-- They blink, each when it likes; and in a fright, when somebody shoots past.
			local blink = (beat + index * 2.7) % 7 < 0.22
			hare.lids:PivotTo(if blink then stand else CFrame.new(0, -4000, 0))
		end
		base += (lean * CFrame.new(0, TALL * size, 0)).Position
	end
	-- The moon hangs from nothing at all: they only pretend to hold it.
	local last = data.hares[#data.hares]
	data.tonight:PivotTo(
		CFrame.new(base)
			* lean
			* CFrame.Angles(0, last.turn, 0)
			* CFrame.new(0, 46 * size, 0)
			* CFrame.Angles(0, 0, 0.5 + 0.12 * math.sin(beat / 4 * TAU))
	)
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
	{
		"moon/isle_biscuit",
		{ "moon/hare", 4, 4.4, 4, 1.9, "w" },
		{ "moon/crystals", -8, 4.4, -5, 0.8 },
	},
	{
		"moon/isle_biscuit",
		{ "moon/lamp", -7, 4.4, -3, 1.1 },
		{ "moon/goldfish", 6, 4.6, 5, 1.6, "w" },
		{ "moon/moth", -7, 19, 7, 1.2, "m" },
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
	local count = place:Few(math.floor(place.Height / 76))
	for index = 1, count do
		local size = rng:Float(1, 1.35)
		local radius = rng:Float(112, 180 - 22 * size)
		local cframe = place:At(0.1 + (index - 0.5) / count * 0.84, index * 0.382 + 0.1, radius)
			* CFrame.Angles(0, rng:Float(-0.6, 0.6), 0)
		home(place, index, cframe, size)
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 80))
	for index = 1, count do
		local size = rng:Float(1.8, 2.8)
		local cframe = place:At(
			0.07 + (index - 0.5) / count * 0.88,
			index * 0.382 + 0.3,
			316 + 22 * size + rng:Float(0, 50)
		)
		place:Put(
			if index % 2 == 0 then "moon/isle_crater" else "moon/isle_biscuit",
			cframe,
			{ scale = size, shadow = false, live = { bob = 2, period = 15, far = 900 } }
		)
		if index % 2 == 0 then
			place:Put(
				"moon/crystals",
				cframe * CFrame.new(2 * size, 2 * size, 2 * size),
				{ scale = size * 1.4, shadow = false }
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
	-- The moons of the last weeks. One does not fly past them unnoticed; the dark one sleeps with her back to everything.
	for index, row in { { 0.2, 0.55, 1.1 }, { 0.46, 0.94, 0.9 }, { 0.68, 0.62, 1.7, C(110, 118, 206) } } do
		local old, life = place:Put("moon/old_nap", place:At(row[1], row[2], 330 + 42 * row[3]), {
			scale = row[3],
			colour = row[4],
			shadow = false,
			live = { bob = 3, sway = 4, period = 16, phase = index * 0.3, far = 1200 },
		})
		place:Watch(old, {
			life = life,
			near = 420,
			turn = 1.8,
			tilt = 0.35,
			seen = function(on)
				place:Swap(old, if on then "moon/old_wake" else "moon/old_nap")
			end,
		})
	end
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
	Floor = Biscuit.Build,
	Gate = Biscuit.Gate,
	Burst = Biscuit.Burst,
	FloorStep = Biscuit.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		rockets(place)
	end,

	Step = function(place: Any, beat: number, dt: number)
		balance(place, beat, dt)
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

	-- From far away: the biscuit with its face, two of the hares and the moon they hang up.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("moon/biscuit", place:At(0, 0, 0), { scale = 2.6, shadow = false })
			place:Put("moon/face_nap", place:At(0, 0, 0, 8), { scale = 2.6, shadow = false })
			return
		end
		local size = (place.Height - FOOT - 24) / (#HARES * TALL + TOP)
		for index, row in HARES do
			place:Put(
				row[1],
				place:At(0, 0, 0, FOOT + (index - 1) * TALL * size),
				{ scale = size, shadow = false }
			)
		end
		place:Put(
			"moon/fresh",
			place:At(0, 0, 0, FOOT + (#HARES * TALL + 46) * size),
			{ scale = size, shadow = false }
		)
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
