--[[
	Star Academy: a school of magic under a green night. In the middle, on seven books as large as beds, the professor sleeps through his
	own lesson. Around him stairs that lead nowhere, bookcases that drift, candles that fight against sleep, small planets in rings of gold;
	far away the towers of the school with lit windows.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)
local Owl = require(script.Parent.Owl)

type Any = any

local BIG, BOOKS = 2.1, 1.25 -- the professor, his books
local HIGH = 40 -- where the books begin
local C = CFrame.new

local NEAR = {
	{ name = "stairs", size = 1.1, low = -20 },
	{ name = "globe", size = 1.2, low = 0 },
	{ name = "shelf", size = 1.3, low = -16 },
}

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 34))
	for index = 1, count do
		local kind = NEAR[index % #NEAR + 1]
		local size = kind.size * rng:Float(0.9, 1.15)
		local at = place:At(0.05 + (index - 0.5) / count * 0.86, index * 0.382 + 0.1, rng:Float(128, 164))
		Far.Put(
			place,
			"academy/" .. kind.name,
			at * C(0, kind.low * size, 0) * CFrame.Angles(0, index * 1.1, 0),
			{
				scale = size,
				shadow = false,
				live = { bob = 3, sway = 3, period = 7, phase = index * 0.3, far = 900 },
			}
		)
	end
	-- Candles in the air, everywhere.
	for index = 1, place:Few(18) do
		local at = place:At(0.03 + index * 0.051, index * 0.382 + 0.27, rng:Float(110, 172))
		local thing, life = Far.Put(place, "academy/candle", at, {
			scale = rng:Float(1.1, 1.6),
			shadow = false,
			live = { bob = 4, period = 5, phase = index * 0.23, far = 700 },
		})
		place:Watch(thing.instance, { life = life, near = 420, turn = 4 })
	end
	for index = 1, place:Few(8) do
		Far.Put(
			place,
			"academy/cloud",
			place:At(0.06 + index * 0.11, index * 0.382 + 0.45, rng:Float(130, 172)),
			{
				scale = rng:Float(0.8, 1.2),
				shadow = false,
				live = { bob = 2, period = 7, phase = index * 0.2, far = 900 },
			}
		)
	end
end

local FAR = { "school", "cloud", "globe", "school", "stairs" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 28))
	for index = 1, count do
		local kind = FAR[index % #FAR + 1]
		local size = (if kind == "school" then 1.05 elseif kind == "cloud" then 2.8 else 2.2)
			* rng:Float(0.9, 1.15)
		Far.Put(
			place,
			"academy/" .. kind,
			place:At(0.02 + (index - 0.5) / count * 0.86, index * 0.382 + 0.3, 376 + rng:Float(0, 44)),
			{ scale = size, shadow = false }
		)
	end
end

local Pack = {
	Id = "academy",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		place:Put("academy/books", place:At(0, 0, 0, HIGH), { scale = BOOKS, shadow = false })
		Owl.Build(place, place:At(0, 0, 0, HIGH + 86 * BOOKS), BIG)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number)
		Far.Step(place, dt)
		Owl.Step(place, beat)
	end,

	-- From far away: the professor on his books, two schools, three windows of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("academy/window", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			local foot = place:At(0, 0, 0, HIGH + 86 * BOOKS)
			place:Put("academy/books", place:At(0, 0, 0, HIGH), { scale = BOOKS, shadow = false })
			place:Put("academy/owl", foot, { scale = BIG, shadow = false })
			place:Put("academy/owl_head", foot * C(0, 25 * BIG, 0), { scale = BIG, shadow = false })
			place:Put("academy/owl_sleep", foot * C(0, 25 * BIG, 0), { scale = BIG, shadow = false })
			place:Put("academy/owl_hat", foot * C(0, 45.6 * BIG, -1.6 * BIG), { scale = BIG, shadow = false })
			place:Put("academy/school", place:At(0.3, 0.3, 350), { scale = 1.3, shadow = false })
			place:Put("academy/school", place:At(0.6, 0.75, 350), { scale = 1.3, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "academy/star",
		ring = "academy/ring",
		glow = "academy/glow",
		hazard = "academy/frog",
		nest = "academy/nest",
		cell = "academy/cell",
	},
} :: Any

return Pack
