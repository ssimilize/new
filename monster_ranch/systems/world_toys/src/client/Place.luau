--[[
	Toy Room: a child's room in the evening, and one is as large as a toy. In the middle, on her cushion, a kitten as high as a house
	sleeps until the train wakes her; from then on she grows as long as she has to, to see who flies there. Around her balloons with
	toys in their baskets, mobiles, towers of blocks; far away, on shelves, a doll's house, a rocking horse, a mushroom that glows.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Kitten = require(script.Parent.Kitten)
local Moments = require(script.Parent.Moments)
local Riders = require(script.Parent.Riders)

type Any = any

local BIG = 3.2 -- the kitten
local SEAT = 26 -- how high her cushion lies
local C, A = CFrame.new, CFrame.Angles

local function near(place: Any)
	local rng = place.Rng
	place.Data.trips = {}
	-- Towers of blocks grow through the floor.
	for index = 1, 4 do
		local size = 1.5 + 0.3 * (index % 3)
		Far.Put(
			place,
			"toys/stack",
			place:At(0, index / 4 + 0.09, 166, -10),
			{ scale = size, shadow = false }
		)
	end
	local count = place:Few(math.floor(place.Height / 48))
	for index = 1, count do
		local share = 0.14 + (index - 0.5) / count * 0.78
		local size = rng:Float(1.2, 1.5)
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(128, 176 - 20 * size))
		if index % 3 == 0 then
			Far.Put(place, "toys/mobile", cframe * C(0, 30, 0), {
				scale = size * 0.85,
				shadow = false,
				live = { spin = 1, period = 24, phase = index * 0.3, far = 700 },
			})
		else
			table.insert(place.Data.trips, {
				index = index,
				home = cframe * C(0, 20, 0),
				size = size,
				bunch = Far.Put(place, "toys/balloons", cframe, { scale = size, shadow = false }),
				rider = Riders.New(place, if index % 2 == 0 then "robot" else "teddy", size * 0.62),
			})
		end
	end
	Riders.Flock(place, place:Few(3))
end

local FAR = { "house", "horse", "lamp" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 40))
	for index = 1, count do
		local share = 0.04 + (index - 0.5) / count * 0.84
		local size = rng:Float(1.15, 1.4)
		local cframe = place:At(share, index * 0.382 + 0.3, 372 + rng:Float(0, 45))
		place:Put("toys/shelf", cframe, { scale = size, shadow = false })
		place:Put(
			"toys/" .. FAR[index % #FAR + 1],
			cframe * A(0, rng:Float(-0.4, 0.4), 0),
			{ scale = size, shadow = false }
		)
	end
end

local Pack = {
	Id = "toys",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		place:Put("toys/cushion", place:At(0, 0, 0, SEAT), { scale = 3.1, shadow = false })
		Kitten.Build(place, place:At(0, 0, 0, SEAT), BIG)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number)
		Far.Step(place, dt)
		Kitten.Step(place, beat)
		Riders.Fly(place, beat)
		local trips = place.Data.trips or {}
		for index = #trips, 1, -1 do
			local trip = trips[index]
			if trip.bunch.lost then -- a moment needed the room
				Riders.Drop(place, trip.rider)
				table.remove(trips, index)
				continue
			end
			-- They drift up and down and wave.
			local at = trip.home
				* C(0, math.sin(beat / 4 + trip.index) * 4, 0)
				* A(0, 0, math.sin(beat / 3 + trip.index) * 0.06)
			trip.bunch.instance:PivotTo(at)
			Riders.Pose(
				trip.rider,
				at * C(0, -31 * trip.size, 0.5 * trip.size),
				28 + 24 * math.sin(beat * math.pi + trip.index)
			)
		end
	end,

	-- From far away: she on her cushion, two houses, three drums of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("toys/drum_red", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			local foot = place:At(0, 0, 0, SEAT)
			place:Put("toys/cushion", foot, { scale = 3.1, shadow = false })
			place:Put("toys/kitten_base", foot, { scale = BIG, shadow = false })
			place:Put("toys/kitten_link", foot * C(0, 40 * BIG, 0), { scale = BIG, shadow = false })
			place:Put("toys/kitten_head", foot * C(0, 58 * BIG, 7 * BIG), { scale = BIG, shadow = false })
			place:Put("toys/house", place:At(0.3, 0.3, 340), { scale = 1.4, shadow = false })
			place:Put("toys/lamp", place:At(0.6, 0.75, 340), { scale = 1.4, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "toys/star",
		ring = "toys/ring",
		glow = "toys/glow",
		hazard = "toys/jack",
		nest = "toys/nest",
		cell = "toys/cell",
	},
} :: Any

return Pack
