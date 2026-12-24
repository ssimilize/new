--[[
	Temple of the Winds: marble and gold high over the clouds. In the middle a tower of round temples, on it a throne as high as a
	house, on it a hamster; over him the dark cloud he makes of himself. Around it islands of cloud with statues that move
	only when nobody looks, laurel trees, winged ponies; far away long temples, ruins, and a paw of marble out of the clouds.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local God = require(script.Parent.God)
local Moments = require(script.Parent.Moments)
local Ponies = require(script.Parent.Ponies)
local Statues = require(script.Parent.Statues)

type Any = any

local STOREY = 60
local HIGH = 0.4 -- share of the world up to which the tower goes
local KINDS = { "cat", "bear", "bunny" }

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height * HIGH / STOREY + 0.5))
	local scale = place.Height * HIGH / count / STOREY
	for index = 0, count - 1 do
		place:Put(
			if index % 2 == 0 then "temple/storey_look" else "temple/storey_game",
			place:At(0, index * 0.11, 0, index * STOREY * scale),
			{ scale = scale, shadow = false }
		)
	end
	-- Clouds hold it.
	place:Around(46, 8, function(cframe, index)
		place:Put("temple/puff", cframe * CFrame.new(0, 6 + (index % 3) * 4, 0), {
			scale = 2.2,
			shadow = false,
			live = { bob = 1.5, period = 8, phase = index * 0.17, far = 700 },
		})
	end)
	God.Build(place, place:At(0, 0, 0, place.Height * HIGH), scale)
end

local function near(place: Any)
	local rng = place.Rng
	place.Data.statues = {}
	local count = place:Few(math.floor(place.Height / 48))
	for index = 1, count do
		local size = rng:Float(1.3, 1.8)
		local share = 0.06 + (index - 0.5) / count * 0.8
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(112, 172 - 20 * size))
		Far.Put(place, "temple/isle", cframe, { scale = size, shadow = false })
		if index % 2 == 1 and #place.Data.statues < 6 then
			local home = cframe * CFrame.new(1.5 * size, 1.6 * size, 5 * size)
			local statue = Statues.New(place, KINDS[index // 2 % 3 + 1], home, size * 1.35)
			statue.home = home
			statue.pose = index
			table.insert(place.Data.statues, statue)
		else
			Far.Put(place, "temple/laurel", cframe * CFrame.new(3 * size, 1.2 * size, 1 * size), {
				scale = size * 1.1,
				shadow = false,
				live = { sway = 3, period = 4, phase = index * 0.3, far = 600 },
			})
		end
	end
	-- Bits of cloud that float between them.
	for index = 1, place:Few(14) do
		Far.Put(place, "temple/puff", place:At(0.05 + index * 0.062, index * 0.291, rng:Float(90, 176)), {
			scale = rng:Float(0.6, 1.2),
			shadow = false,
			live = { bob = 2, drift = 6, period = 8, phase = index * 0.17, far = 500 },
		})
	end
	Ponies.Herd(place, place:Few(4))
end

local FAR = { "long", "ruin", "long", "paw", "puff" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 22))
	for index = 1, count do
		local share = 0.1 + (index - 0.5) / count * 0.82
		local kind = FAR[index % #FAR + 1]
		local size = if kind == "puff" then rng:Float(3, 4.4) else rng:Float(1.15, 1.6)
		Far.Put(
			place,
			"temple/" .. kind,
			place:At(share, index * 0.382 + 0.3, 340 + rng:Float(0, 60), if kind == "puff" then 0 else -30),
			{
				scale = size,
				shadow = false,
				live = { bob = 3, period = 8, phase = index * 0.21, far = 900 },
			}
		)
	end
end

local Pack = {
	Id = "temple",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number?)
		God.Step(place, beat)
		Ponies.Run(place, beat)
		Statues.Loiter(place, dt or 1 / 60)
		Far.Step(place, dt or 1 / 60)
	end,

	-- From far away: the tower with its throne, two long temples, three discs of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put(
					if index == 1 then "temple/medal_sun" else "temple/medal_bolt",
					place:At(0, index / 3, 215),
					{ scale = 2.4, shadow = false }
				)
			end
		else
			local high = place.Height * HIGH
			place:Put("temple/storey_look", place:At(0, 0, 0), { scale = high / STOREY / 2, shadow = false })
			place:Put("temple/throne", place:At(0, 0, 0, high / 2), { scale = 2, shadow = false })
			place:Put("temple/long", place:At(0.3, 0.3, 330), { scale = 1.6, shadow = false })
			place:Put("temple/long", place:At(0.6, 0.75, 330), { scale = 1.4, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "temple/star",
		ring = "temple/ring",
		glow = "temple/glow",
		hazard = "temple/vase",
		nest = "temple/nest",
		cell = "temple/cell",
	},
} :: Any

return Pack
