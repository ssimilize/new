--[[
	Dragon Castles: a bright night full of castles. In the middle a tower, on it a dragon as large as the tower, on a hoard of
	marshmallows. Around it islands of rock with camp fires where small knights roast theirs, baby dragons that play tag, far
	away whole castles and bridges between needles of rock; behind all of it the moon.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Dragon = require(script.Parent.Dragon)
local Drakes = require(script.Parent.Drakes)
local Guard = require(script.Parent.Guard)
local Moments = require(script.Parent.Moments)
local Moon = require(script.Parent.Moon)

type Any = any

local STOREY = 56
local HIGH = 0.38 -- share of the world up to which the tower goes
local BIG = 3.5 -- the dragon
local C, A = CFrame.new, CFrame.Angles

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height * HIGH / STOREY + 0.5))
	local scale = place.Height * HIGH / count / STOREY
	for index = 0, count - 1 do
		place:Put(
			if index % 2 == 0 then "castle/storey_gate" else "castle/storey_hall",
			place:At(0, index * 0.11, 0, index * STOREY * scale),
			{ scale = scale, shadow = false }
		)
	end
	place:Put("castle/hoard", place:At(0, 0, 0, place.Height * HIGH), { scale = scale, shadow = false })
	place:Around(46, 8, function(cframe, index)
		Far.Put(place, "castle/puff", cframe * C(0, 6 + (index % 3) * 4, 0), {
			scale = 2.2,
			shadow = false,
			live = { bob = 1.5, period = 8, phase = index * 0.17, far = 700 },
		})
	end)
	Dragon.Build(place, place:At(0, 0, 0, place.Height * HIGH + 17 * scale), BIG)
	place.Data.dragon.radius = 52 * scale -- his tail lies around the hoard
end

local function near(place: Any)
	local rng = place.Rng
	place.Data.camps = {}
	local count = place:Few(math.floor(place.Height / 48))
	for index = 1, count do
		local size = rng:Float(1.3, 1.7)
		local share = 0.06 + (index - 0.5) / count * 0.8
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(112, 170 - 20 * size))
		local isle = Far.Put(place, "castle/isle", cframe, { scale = size, shadow = false })
		if index % 3 ~= 0 then
			-- Somebody holds a marshmallow into the fire and looks up at whoever flies by.
			local side = if index % 2 == 0 then 1 else -1
			local guard = Guard.New(
				place,
				if index % 2 == 0 then "bunny" else "cat",
				size * 1.15,
				size * 0.75,
				size * 0.8
			)
			table.insert(place.Data.camps, {
				guard = guard,
				isle = isle,
				index = index,
				home = cframe * C(side * -7 * size, 1 * size, 3 * size) * A(0, side * 0.5, 0),
				lean = A(0.5, 0, -side * 0.75),
			})
		else
			for k = -1, 1, 2 do
				Far.Put(place, "castle/fir", cframe * C(k * 7 * size, 0.6 * size, -4 * size), {
					scale = size * (0.9 + 0.1 * k),
					shadow = false,
					live = { sway = 3, period = 4, phase = index * 0.3 + k, far = 600 },
				})
			end
		end
	end
	for index = 1, place:Few(8) do
		Far.Put(place, "castle/puff", place:At(0.05 + index * 0.108, index * 0.291, rng:Float(80, 150)), {
			scale = rng:Float(0.7, 1.2),
			shadow = false,
			live = { bob = 2, drift = 6, period = 8, phase = index * 0.17, far = 500 },
		})
	end
	Drakes.Flock(place, place:Few(3))
end

local FAR = { "castle", "bridge", "castle", "bridge", "bridge" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 24))
	for index = 1, count do
		local share = 0.1 + (index - 0.5) / count * 0.82
		local kind = FAR[index % #FAR + 1]
		local size = rng:Float(0.95, 1.35)
		place:Put("castle/" .. kind, place:At(share, index * 0.382 + 0.3, 345 + rng:Float(0, 55), -30), {
			scale = size,
			shadow = false,
			live = { bob = 3, period = 8, phase = index * 0.21, far = 900 },
		})
	end
end

local Pack = {
	Id = "castle",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		Moon.Build(place)
	end,
	Step = function(place: Any, beat: number, dt: number?)
		Dragon.Step(place, beat)
		Drakes.Run(place, beat)
		Moon.Step(place, dt or 1 / 60)
		Far.Step(place, dt or 1 / 60)
		local camps = place.Data.camps or {}
		for index = #camps, 1, -1 do
			local camp = camps[index]
			if camp.isle.lost then -- a moment needed the room
				Guard.Drop(place, camp.guard)
				table.remove(camps, index)
				continue
			end
			local bob = math.sin((beat + camp.index) * math.pi / 2)
			Guard.Pose(camp.guard, camp.home, camp.lean * A(0, 0, bob * 0.05), math.max(0, bob) * 0.3)
		end
	end,

	-- From far away: the tower, two castles, three gates of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("castle/gate_crest", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			local high = place.Height * HIGH
			place:Put("castle/storey_gate", place:At(0, 0, 0), { scale = high / STOREY / 2, shadow = false })
			place:Put(
				"castle/storey_hall",
				place:At(0, 0, 0, high / 2),
				{ scale = high / STOREY / 2, shadow = false }
			)
			place:Put("castle/castle", place:At(0.3, 0.3, 330), { scale = 1.4, shadow = false })
			place:Put("castle/castle", place:At(0.6, 0.75, 330), { scale = 1.2, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "castle/star",
		ring = "castle/ring",
		glow = "castle/glow",
		hazard = "castle/ball",
		nest = "castle/nest",
		cell = "castle/cell",
	},
} :: Any

return Pack
