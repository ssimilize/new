--[[
	Midnight Sea: the bottom of the deep sea, where everybody carries a light. In the middle the anglerfish sits in his bed, an open
	shell, and cannot sleep. Around him rocks with towns of shells, woods of kelp with lamps in them, a submarine that has lost its way;
	far away whales that sleep standing upright, in nightcaps.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Angler = require(script.Parent.Angler)
local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local BIG = 2 -- the anglerfish and his bed
local HIGH = 128 -- where the bed drifts
local C = CFrame.new

local NEAR = {
	{ name = "reef", size = 0.9, low = 0 },
	{ name = "kelp", size = 1.1, low = -28 },
	{ name = "submarine", size = 1.35, low = 0 },
	{ name = "coral", size = 1.5, low = -14 },
	{ name = "clam", size = 1.7, low = -8 },
}

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 34))
	for index = 1, count do
		local kind = NEAR[index % #NEAR + 1]
		local size = kind.size * rng:Float(0.9, 1.15)
		local at = place:At(0.05 + (index - 0.5) / count * 0.86, index * 0.382 + 0.1, rng:Float(130, 164))
		local thing, life = Far.Put(place, "deep/" .. kind.name, at * C(0, kind.low * size, 0), {
			scale = size,
			shadow = false,
			live = { bob = 3, sway = 3, period = 7, phase = index * 0.3, far = 900 },
		})
		if kind.name == "clam" then
			place:Watch(thing.instance, { life = life, near = 420, turn = 4 })
		end
	end
	-- Small lights everywhere: jellyfish, seahorses with lanterns.
	for index = 1, place:Few(18) do
		local at = place:At(0.03 + index * 0.051, index * 0.382 + 0.27, rng:Float(110, 172))
		local horse = index % 3 == 0
		local thing, life = Far.Put(place, if horse then "deep/seahorse" else "deep/jelly", at, {
			scale = if horse then rng:Float(1.5, 1.9) else rng:Float(1, 1.7),
			shadow = false,
			live = { bob = 5, period = 5, phase = index * 0.23, far = 700 },
		})
		place:Watch(thing.instance, { life = life, near = 420, turn = 4 })
	end
end

local FAR = { "whale", "reef", "vent", "whale", "kelp", "coral" }
local SIZE = { whale = 1.15, reef = 1.9, vent = 2.6, kelp = 2, coral = 3.2 }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 26))
	for index = 1, count do
		local kind = FAR[index % #FAR + 1]
		Far.Put(
			place,
			"deep/" .. kind,
			place:At(0.02 + (index - 0.5) / count * 0.86, index * 0.382 + 0.3, 372 + rng:Float(0, 46)),
			{ scale = SIZE[kind] * rng:Float(0.9, 1.15), shadow = false }
		)
	end
end

local Pack = {
	Id = "deep",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		-- A rock below him, so that he does not float over nothing.
		place:Put("deep/reef", place:At(0, 0.4, 0, HIGH - 62), { scale = 1.7, shadow = false })
		Angler.Build(place, place:At(0, 0, 0, HIGH), BIG)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number)
		Far.Step(place, dt)
		Angler.Step(place, beat)
	end,

	-- From far away: the anglerfish in his bed, two whales, three rays of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("deep/ray", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			local bed = place:At(0, 0, 0, HIGH)
			local at = bed * C(0, Angler.Lying * BIG, 0)
			for _, name in { "angler", "angler_scared" } do
				place:Put("deep/" .. name, at, { scale = BIG, shadow = false })
			end
			place:Put("deep/angler_jaw", at * C(0, -4 * BIG, -8 * BIG), { scale = BIG, shadow = false })
			place:Put("deep/lamp", at * C(0, 13.4 * BIG, 3 * BIG), { scale = BIG, shadow = false })
			place:Put("deep/bed", bed, { scale = BIG, shadow = false })
			place:Put("deep/whale", place:At(0.3, 0.3, 350), { scale = 1.3, shadow = false })
			place:Put("deep/whale", place:At(0.6, 0.75, 350), { scale = 1.3, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "deep/star",
		ring = "deep/ring",
		glow = "deep/glow",
		hazard = "deep/puffer",
		nest = "deep/nest",
		cell = "deep/cell",
	},
} :: Any

return Pack
