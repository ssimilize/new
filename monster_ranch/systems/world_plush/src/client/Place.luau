--[[
	Plush Hills. What a pack is: core/client/World/README.md; how one is made: systems/world_toon/README.md.

	The tower is a stack of cushions as big as houses, held together by a scarf that is still being knitted at the top, as far
	as the cat allows it. Around it hats that fly on their heads, footstools, hills that are backs, buttons for suns, whales
	that were socks, and the sheep one counts. The ground is somebody's blanket (Quilt.luau).
]]

local Moments = require(script.Parent.Moments)
local Quilt = require(script.Parent.Quilt)

type Any = any

local TAU = 2 * math.pi
local PIECE = 100 -- studs of four cushions
local TOP = 150 -- studs left for the knitting and its needles

local function tower(place: Any)
	local tall = place.Height - TOP
	local count = math.floor(tall / PIECE + 0.5)
	local scale = tall / PIECE / count
	for index = 0, count - 1 do
		local at = place:At(index * PIECE * scale / place.Height, 0.1, 0)
		-- The scarf goes around once in a piece; only the face knows where the front is.
		place:Put("plush/tower", at, { scale = scale, shadow = false })
		local mood = if index % 2 == 0 then "plush/tower_smile" else "plush/tower_nap"
		local face = place:Put(mood, at, { scale = scale, shadow = false })
		place:Watch(face, {
			near = 420,
			turn = 0.001,
			hop = 0,
			seen = function(on)
				place:Swap(face, if on then "plush/tower_wow" else mood)
			end,
		})
	end
	local wool = place:At(1 - TOP / place.Height, 0.3, 0)
	place:Put("plush/knitting", wool, { shadow = false, live = { breathe = 0.02, period = 8, far = 800 } })
	for side = -1, 1, 2 do
		place:Put(
			"plush/needle",
			wool * CFrame.new(side * 20, 18, -22) * CFrame.Angles(0, 0, -side * 0.42),
			{ shadow = false, live = { sway = 5, period = 1, phase = side, far = 800 } }
		)
	end
end

local GUESTS = {
	"plush/bunny",
	"plush/owl",
	"plush/elephant",
	"plush/mouse",
	"plush/pincushion",
	"plush/duck",
	"plush/caterpillar",
}
local STANDS = { "plush/tree", "plush/spool", "plush/flowers" }
local ISLES = { "plush/isle_hat", "plush/isle_cap", "plush/isle_stool" }

local function guest(place: Any, name: string, cframe: CFrame, scale: number)
	local thing, life = place:Put(name, cframe, { scale = scale, live = { breathe = 0.05, period = 2 } })
	place:Watch(thing, { life = life, near = 150, hop = 3 * scale, tilt = 0.25 })
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 44))
	for index = 1, count do
		local size = rng:Float(0.8, 1.35)
		local radius = rng:Float(100, 186 - 21 * size)
		local share = 0.08 + (index - 0.5) / count * 0.78
		local cframe = place:At(share, index * 0.382 + 0.05, radius)
		place:Put(ISLES[index % 3 + 1], cframe, { scale = size, shadow = false })
		place:Put(
			STANDS[index % #STANDS + 1],
			cframe * CFrame.new(-7 * size, 0, -4 * size),
			{ scale = size * rng:Float(0.55, 0.8) }
		)
		guest(place, GUESTS[index % #GUESTS + 1], cframe * CFrame.new(6 * size, 0, 5 * size), 0.8)
		-- And somebody on a thread below: that side is the one a climber sees.
		if index % 2 == 0 then
			place:Put(
				if index % 4 == 0 then "plush/lamp" else "plush/octopus",
				cframe * CFrame.new(0, if index % 4 == 0 then -62 else -46, 0),
				{
					scale = if index % 4 == 0 then 0.5 else 1.1,
					shadow = false,
					live = { sway = 7, period = 6 },
				}
			)
		end
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 27))
	for index = 1, count do
		local share = 0.06 + (index - 0.5) / count * 0.86
		local angle = index * 0.382 + 0.3
		local kind = index % 5
		local size, name = rng:Float(1, 1.4), "plush/hill"
		if kind == 1 then
			name, size = "plush/whale", size * 1.6
		elseif kind == 3 then
			name, size = "plush/sun", size * 1.1
		elseif kind == 4 then
			name, size = "plush/isle_stool", size * 1.9
		end
		local cframe = place:At(share, angle, 326 + 34 * size + rng:Float(0, 70))
		if kind == 1 then
			cframe *= CFrame.Angles(0, 0.9, 0)
		end
		local thing, life = place:Put(name, cframe, {
			scale = size,
			shadow = false,
			live = if kind == 3
				then { sway = 9, period = 8, far = 1000 }
				else { bob = if kind == 1 then 6 else 2, period = 13, far = 1000 },
		})
		if name == "plush/hill" then
			place:Watch(thing, { life = life, near = 330, turn = 3, hop = 7 })
		elseif kind == 4 then
			place:Put("plush/tree", cframe * CFrame.new(-10 * size, 0, 0), { scale = size * 1.2 })
			place:Put("plush/elephant", cframe * CFrame.new(8 * size, 0, 6 * size), { scale = size * 1.4 })
		end
	end
end

local function clouds(place: Any)
	local rng = place.Rng
	for index = 1, place:Few(math.floor(place.Height / 26)) do
		local outer = index % 3 ~= 0
		local size = if outer then rng:Float(1.4, 3) else rng:Float(0.6, 1)
		local radius = if outer then 316 + 22 * size + rng:Float(0, 90) else rng:Float(84, 160)
		place:Put(
			if index % 4 == 1 then "plush/moth" else "plush/cloud",
			place:At(0.05 + index / 32 % 0.86, index * 0.618, radius),
			{
				scale = size,
				shadow = false,
				live = { drift = 7, bob = 2, period = 26, far = 1000 },
			}
		)
	end
end

-- Nine sheep, one after the other, hop on the beat. Do not count them.
local function sheep(place: Any)
	local flock = {}
	for index = 1, place:Few(9) do
		flock[index] = place:Put("plush/sheep", place:At(0.5, 0, 172), { scale = 1.15, shadow = false })
	end
	place.Data.sheep = flock
end

local function hop(place: Any, beat: number)
	if math.abs(place:Eye().Y - place.Floor - place.Height / 2) > place.Height then
		return
	end
	for index, one in place.Data.sheep do
		local jump = beat / 2 - index * 0.2
		local air = math.abs(math.sin(jump * math.pi))
		local a = beat * 0.02 - index * 0.036
		one:PivotTo(
			place:At(0.46 + 0.22 * math.sin(beat * 0.03), a, 172, 24 * air)
				* CFrame.Angles(0, math.pi / 2, 0)
				* CFrame.Angles(
					0.5 * math.cos(jump * math.pi) * (if math.sin(jump * math.pi) > 0 then -1 else 1),
					0,
					0
				)
		)
	end
end

return {
	Id = "plush",

	Floor = Quilt.Build,
	Gate = Quilt.Gate,
	Burst = Quilt.Burst,
	FloorStep = Quilt.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		clouds(place)
		sheep(place)
	end,
	Step = function(place: Any, beat: number)
		if place.Data.sheep then
			hop(place, beat)
		end
	end,

	-- From far away: the quilt in one piece, three times four cushions, hills and a sun. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("plush/quilt_far", place:At(0, 0, 0), { shadow = false })
			return
		end
		for index = 0, 2 do
			place:Put(
				"plush/tower",
				place:At(index / 3, 0.1, 0),
				{ scale = place.Height / (3 * PIECE), shadow = false }
			)
			place:Put(
				if index == 1 then "plush/sun" else "plush/hill",
				place:At(0.2 + index * 0.27, index * 0.382, 340),
				{ scale = 1.6, shadow = false }
			)
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "plush/star",
		ring = "plush/ring",
		glow = "plush/glow",
		hazard = "plush/yarn",
		nest = "plush/nest",
		cell = "plush/cell",
	},
}
