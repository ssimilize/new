--[[
	Pirate Sky: ships sail on the clouds of a red evening. In the middle hangs the kraken, as large as an island, with a ship in his arms,
	and half sleeps. Around him boats, tubs and small islands; far away galleons, lighthouses, and a mountain that is a capybara asleep.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Kraken = require(script.Parent.Kraken)
local Moments = require(script.Parent.Moments)

type Any = any

local BIG = 1.3 -- the kraken
local HIGH = 150 -- where his arms begin
local C = CFrame.new

local function near(place: Any)
	local rng = place.Rng
	-- Boats with somebody in them, in no hurry.
	for index = 1, place:Few(8) do
		local at = place:At(0.08 + index * 0.105, index * 0.382 + 0.1, rng:Float(130, 172))
			* CFrame.Angles(0, index * 1.3, 0)
		local live = { bob = 4, sway = 5, period = 5, phase = index * 0.3, far = 900 }
		Far.Put(place, "pirate/boat", at, { scale = 1.7, shadow = false, live = live })
		Far.Put(
			place,
			if index % 4 == 0 then "pirate/captain" else "pirate/sailor",
			at * C(0, 3.4, 0),
			{ scale = 1.25, shadow = false, live = live }
		)
	end
	for index = 1, place:Few(6) do
		Far.Put(
			place,
			"pirate/" .. (if index % 3 == 0 then "lighthouse" else "island"),
			place:At(0.04 + index * 0.14, index * 0.382 + 0.36, 158),
			{ scale = 0.72, shadow = false, live = { bob = 2, period = 8, phase = index * 0.3, far = 900 } }
		)
	end
	for index = 1, place:Few(18) do
		Far.Put(
			place,
			"pirate/cloud",
			place:At(0.02 + index * 0.052, index * 0.382 + 0.22, rng:Float(120, 176))
				* CFrame.Angles(0, index * 2, 0),
			{
				scale = rng:Float(0.6, 1.1),
				shadow = false,
				live = { bob = 2, period = 7, phase = index * 0.2, far = 900 },
			}
		)
	end
end

local FAR = { "ship", "mountain", "cloud", "ship", "lighthouse", "cloud", "island" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 26))
	for index = 1, count do
		local kind = FAR[index % #FAR + 1]
		local size = (
			if kind == "cloud" then 2.6 elseif kind == "island" or kind == "lighthouse" then 1.5 else 1.15
		) * rng:Float(0.9, 1.15)
		Far.Put(
			place,
			"pirate/" .. kind,
			place:At(0.02 + (index - 0.5) / count * 0.86, index * 0.382 + 0.3, 376 + rng:Float(0, 44))
				* CFrame.Angles(
					0,
					if kind == "ship" then math.pi / 2 + (if index % 2 == 0 then 0.5 else -0.5) else 0,
					0
				),
			{ scale = size, shadow = false }
		)
	end
end

local Pack = {
	Id = "pirate",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		Kraken.Build(place, place:At(0, 0, 0, HIGH), BIG)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number)
		Kraken.Step(place, beat)
		Far.Step(place, dt)
	end,

	-- From far away: the kraken's head and his ship, two galleons, the mountain, three gold pieces of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("pirate/coin", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			local body = place:At(0, 0, 0, HIGH)
			place:Put("pirate/kraken_head", body, { scale = BIG, shadow = false })
			place:Put("pirate/kraken_sleepy", body, { scale = BIG, shadow = false })
			place:Put(
				"pirate/ship",
				body * C(0, 0, 44 * BIG) * CFrame.Angles(0, math.pi / 2, 0),
				{ scale = BIG * 0.92, shadow = false }
			)
			place:Put("pirate/ship", place:At(0.3, 0.3, 350), { scale = 1.4, shadow = false })
			place:Put("pirate/ship", place:At(0.7, 0.55, 350), { scale = 1.4, shadow = false })
			place:Put("pirate/mountain", place:At(0.5, 0.8, 350), { scale = 1.4, shadow = false })
			for index = 0, 2 do
				place:Put(
					"pirate/cloud",
					place:At(0.15 + index * 0.3, 0.15 + index * 0.35, 330),
					{ scale = 3, shadow = false }
				)
			end
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "pirate/star",
		ring = "pirate/ring",
		glow = "pirate/glow",
		hazard = "pirate/puffer",
		nest = "pirate/nest",
		cell = "pirate/cell",
	},
} :: Any

return Pack
