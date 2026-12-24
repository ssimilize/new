--[[
	Lost Halls: rooms without end. In the middle a tower of open rooms like a doll's house, on its roof a pool with a duck as
	high as a house. Around it corners of rooms that float, small socks behind them; far away halls one looks into, stairs to
	nowhere, pools that run over, washing lines full of socks nobody has come for.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)
local Socks = require(script.Parent.Socks)

type Any = any

local STOREY = 60
local HIGH = 0.62 -- share of the world up to which the tower goes
local KINDS = { "berry", "violet" }

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height * HIGH / STOREY / 1.25 + 0.5))
	local scale = place.Height * HIGH / count / STOREY
	for index = 0, count - 1 do
		place:Put(
			if index % 3 == 1 then "halls/room_pool" else "halls/room_hall",
			place:At(0, index * 0.09, 0, index * STOREY * scale),
			{ scale = scale, shadow = false }
		)
	end
	local top = place:At(0, count * 0.09, 0, place.Height * HIGH)
	place:Put("halls/roof", top, { scale = scale, shadow = false })
	place:Put("halls/duck", top * CFrame.new(0, 10.6 * scale, 0), {
		scale = scale * 1.7,
		shadow = false,
		live = { bob = 1.5, sway = 4, period = 4, far = 900 },
	})
end

local function near(place: Any)
	local rng = place.Rng
	place.Data.socks = {}
	local count = place:Few(math.floor(place.Height / 48))
	for index = 1, count do
		local size = rng:Float(1.4, 1.9)
		local share = 0.06 + (index - 0.5) / count * 0.8
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(112, 172 - 20 * size))
		Far.Put(place, "halls/nook", cframe, { scale = size, shadow = false })
		if index % 2 == 1 and #place.Data.socks < 6 then
			table.insert(place.Data.socks, Socks.New(place, KINDS[index // 2 % 2 + 1], cframe, size))
			Far.Put(
				place,
				"halls/chair",
				cframe * CFrame.new(-6 * size, 0, 3 * size) * CFrame.Angles(0, 0.5, 0),
				{
					scale = size * 0.6,
					shadow = false,
				}
			)
		else
			Far.Put(place, "halls/plant", cframe * CFrame.new(-7 * size, 0, 0), {
				scale = size * 0.9,
				shadow = false,
				live = { sway = 3, period = 4, phase = index * 0.3, far = 600 },
			})
		end
	end
	-- What floats between them: swim rings, and chairs that have lost their room.
	for index = 1, place:Few(10) do
		Far.Put(
			place,
			if index % 3 == 0 then "halls/chair" else "halls/ring",
			place:At(0.07 + index * 0.085, index * 0.291, rng:Float(90, 176))
				* CFrame.Angles(rng:Float(0.4, 1.3), 0, rng:Float(-0.5, 0.5)),
			{
				scale = rng:Float(1.4, 2),
				shadow = false,
				live = { bob = 2, drift = 6, sway = 6, period = 8, phase = index * 0.17, far = 500 },
			}
		)
	end
end

local SOCKS = { "berry", "lagoon", "violet", "lagoon", "berry" }
local function laundry(place: Any, cframe: CFrame, size: number)
	place:Put("halls/line", cframe, { scale = size, shadow = false })
	for index, kind in SOCKS do
		local x = (index - 3) * 26
		Far.Put(
			place,
			"halls/sock_" .. kind,
			cframe * CFrame.new(x * size, ((x / 75) ^ 2 * 9 - 44) * size, 0),
			{
				scale = 1.9 * size,
				shadow = false,
				live = { sway = 5, period = 4, phase = index * 0.2, far = 900 },
			}
		)
	end
end

local FAR = { "hall", "stair", "spill", "hall", "line" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 22))
	for index = 1, count do
		local share = 0.08 + (index - 0.5) / count * 0.84
		local kind = FAR[index % #FAR + 1]
		local size = rng:Float(1.1, 1.5)
		-- They look at the way, a little past it.
		local cframe = place:At(share, index * 0.382 + 0.3, 345 + rng:Float(0, 60), -30)
			* CFrame.Angles(0, math.pi + rng:Float(-0.5, 0.5), 0)
		if kind == "line" then
			laundry(place, cframe, 1.1)
		else
			place:Put("halls/" .. kind, cframe, {
				scale = size,
				shadow = false,
				live = { bob = 3, period = 8, phase = index * 0.21, far = 900 },
			})
		end
	end
end

local Pack = {
	Id = "halls",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
	end,
	Step = function(place: Any, _: number, dt: number?)
		Socks.Peek(place, dt or 1 / 60)
		Far.Step(place, dt or 1 / 60)
	end,

	-- From far away: a tower of rooms with its duck, two halls, three pools of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("halls/pool_ring", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			local high = place.Height * HIGH
			for index = 0, 1 do
				place:Put("halls/room_hall", place:At(0, 0, 0, high / 2 * index), {
					scale = high / STOREY / 2,
					shadow = false,
				})
			end
			place:Put("halls/duck", place:At(0, 0, 0, high), { scale = 3, shadow = false })
			place:Put("halls/hall", place:At(0.3, 0.3, 330), { scale = 1.6, shadow = false })
			place:Put("halls/hall", place:At(0.6, 0.75, 330), { scale = 1.4, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "halls/star",
		ring = "halls/ring",
		glow = "halls/glow",
		hazard = "halls/dust",
		nest = "halls/nest",
		cell = "halls/cell",
	},
} :: Any

return Pack
