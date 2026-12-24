--[[
	Sugar Kingdom: a land of cake under a sky of mint ice cream. In the middle, on two storeys of cake, stands the king, a pudding as
	high as a house, and wobbles. Around him ice-cream cones that dream, lollipops, towers of macaroons, puddings that sleep like hills;
	far away the castle of waffle and cliffs of cake with rivers of chocolate.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local King = require(script.Parent.King)
local Moments = require(script.Parent.Moments)

type Any = any

local BIG = 2.4 -- the king
local C = CFrame.new

local NEAR = {
	{ name = "cone", size = 1.05, low = -30 },
	{ name = "macaroons", size = 1.1, low = -24 },
	{ name = "pops", size = 1.3, low = -24 },
}

local function near(place: Any)
	local rng = place.Rng
	place.Data.hills = {}
	-- Puddings that sleep around the foot of the tower; whoever flies past makes them tremble.
	for index = 1, 4 do
		local at = place:At(0, index / 4 + 0.09, 158, -6)
		local size = 0.95 + 0.12 * (index % 3)
		local thing =
			Far.Put(place, "sugar/hill", at, { scale = size, shadow = false, live = { far = 1500 } })
		place.Data.hills[index] = { thing = thing, phase = index * 0.7 }
	end
	local count = place:Few(math.floor(place.Height / 30))
	for index = 1, count do
		local kind = NEAR[index % #NEAR + 1]
		local share = 0.14 + (index - 0.5) / count * 0.78
		local size = kind.size * rng:Float(0.9, 1.2)
		Far.Put(
			place,
			"sugar/" .. kind.name,
			place:At(share, index * 0.382 + 0.1, rng:Float(128, 178 - 18 * size)) * C(0, kind.low * size, 0),
			{
				scale = size,
				shadow = false,
				live = { bob = 3, sway = 4, period = 6, phase = index * 0.3, far = 900 },
			}
		)
	end
end

-- Little clouds of cream, some with a cupcake on them who looks after the flyer.
local function clouds(place: Any)
	local rng = place.Rng
	for index = 1, place:Few(16) do
		local at = place:At(0.05 + index * 0.055, index * 0.382 + 0.2, rng:Float(120, 176))
		local size = rng:Float(2.6, 4)
		Far.Put(place, "sugar/dollop", at, {
			scale = size,
			shadow = false,
			live = { bob = 3, period = 5, phase = index * 0.3, far = 700 },
		})
		if index % 3 == 0 then
			local thing, life = Far.Put(place, "sugar/cupcake", at * C(0, 5 * size, 0), {
				scale = 1.6,
				shadow = false,
				live = { bob = 3, sway = 4, period = 5, phase = index * 0.3, far = 700 },
			})
			place:Watch(thing.instance, { life = life, near = 420, turn = 4 })
		end
	end
end

local FAR = { "castle", "cliff", "hill" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 30))
	for index = 1, count do
		local share = 0.02 + (index - 0.5) / count * 0.84
		Far.Put(
			place,
			"sugar/" .. FAR[index % #FAR + 1],
			place:At(share, index * 0.382 + 0.3, 366 + rng:Float(0, 50)),
			{ scale = rng:Float(1.2, 1.5), shadow = false }
		)
	end
end

local Pack = {
	Id = "sugar",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		place:Put("sugar/tier", place:At(0, 0, 0, 0), { scale = 2.9, shadow = false })
		place:Put("sugar/tier", place:At(0, 0, 0, 62), { scale = 2.1, shadow = false })
		King.Build(place, place:At(0, 0, 0, 122), BIG)
		near(place)
		clouds(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number)
		Far.Step(place, dt)
		King.Step(place, beat)
		for _, hill in place.Data.hills or {} do
			if hill.thing.life then
				local wave = math.sin((beat + hill.phase) * 2 * math.pi)
				hill.thing.life:Stretch(Vector3.new(1 - 0.03 * wave, 1 + 0.06 * wave, 1 - 0.03 * wave))
			end
		end
	end,

	-- From far away: the cake with the king, a castle, a cliff, three biscuits of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("sugar/cookie", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			place:Put("sugar/tier", place:At(0, 0, 0, 0), { scale = 2.9, shadow = false })
			place:Put("sugar/tier", place:At(0, 0, 0, 62), { scale = 2.1, shadow = false })
			place:Put("sugar/king", place:At(0, 0, 0, 122), { scale = BIG, shadow = false })
			place:Put("sugar/king_crown", place:At(0, 0, 0, 122 + 41 * BIG), { scale = BIG, shadow = false })
			place:Put("sugar/castle", place:At(0.3, 0.3, 350), { scale = 1.5, shadow = false })
			place:Put("sugar/cliff", place:At(0.6, 0.75, 350), { scale = 1.5, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "sugar/star",
		ring = "sugar/ring",
		glow = "sugar/glow",
		hazard = "sugar/broccoli",
		nest = "sugar/nest",
		cell = "sugar/cell",
	},
} :: Any

return Pack
