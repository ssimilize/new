--[[
	Robot Hangar: a launch tower over a planet, in the morning. In the middle, held by his tower, stands the robot, as high as a church,
	asleep on his feet. Around him platforms with cranes, radars that listen, tanks that snore; far away the mother ship, a hen on her
	nest, and more towers.
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)
local Robot = require(script.Parent.Robot)

type Any = any

local BIG = 1.9 -- the robot and his tower
local C = CFrame.new

local NEAR = {
	{ name = "platform", size = 0.86, low = -20, wide = 38 },
	{ name = "radar", size = 1.15, low = -18, wide = 20 },
	{ name = "tank", size = 1.05, low = -22, wide = 20 },
	{ name = "satellite", size = 0.9, low = 0, wide = 34 },
}

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 42))
	for index = 1, count do
		local kind = NEAR[index % #NEAR + 1]
		local share = 0.06 + (index - 0.5) / count * 0.86
		local size = kind.size * rng:Float(0.9, 1.15)
		Far.Put(
			place,
			"mecha/" .. kind.name,
			place:At(share, index * 0.382 + 0.1, rng:Float(130, 196 - kind.wide * size))
				* C(0, kind.low * size, 0),
			{
				scale = size,
				shadow = false,
				live = { bob = 3, sway = 3, period = 7, phase = index * 0.3, far = 900 },
			}
		)
	end
	-- Marshals between them, on their plates.
	for index = 1, place:Few(6) do
		local thing, life = Far.Put(
			place,
			"mecha/marshal",
			place:At(0.1 + index * 0.13, index * 0.27 + 0.02, 150),
			{ scale = 1.7, shadow = false, live = { bob = 4, period = 3, phase = index * 0.4, far = 700 } }
		)
		place:Watch(thing.instance, { life = life, near = 420, turn = 4 })
	end
end

local FAR = { "hen", "tower", "satellite" }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 44))
	for index = 1, count do
		local kind = FAR[index % #FAR + 1]
		Far.Put(
			place,
			"mecha/" .. kind,
			place:At(0.02 + (index - 0.5) / count * 0.8, index * 0.382 + 0.3, 372 + rng:Float(0, 40)),
			{
				scale = (if kind == "satellite" then 1.9 else 1) * rng:Float(0.95, 1.15),
				shadow = false,
			}
		)
	end
end

local Pack = {
	Id = "mecha",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		local foot = place:At(0, 0, 0, 74)
		place:Put("mecha/tower", foot, { scale = BIG, shadow = false })
		Robot.Build(place, foot, BIG)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number, dt: number)
		Far.Step(place, dt)
		Robot.Step(place, beat)
	end,

	-- From far away: the tower with the robot's body and head, the mother ship, two doors of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 1 do
				place:Put("mecha/door", place:At(0, index / 2, 215), { scale = 2.4, shadow = false })
			end
		else
			local foot = place:At(0, 0, 0, 74)
			local hips = foot * C(0, Robot.STAND * BIG, 0)
			place:Put("mecha/tower", foot, { scale = BIG, shadow = false })
			place:Put("mecha/robot_hips", hips, { scale = BIG, shadow = false })
			place:Put("mecha/robot_chest", hips * C(0, 4 * BIG, 0), { scale = BIG, shadow = false })
			place:Put("mecha/robot_head", hips * C(0, 32.4 * BIG, 0), { scale = BIG, shadow = false })
			for side = -1, 1, 2 do
				local leg = hips * C(side * 7.6 * BIG, -4 * BIG, 0)
				place:Put("mecha/robot_thigh", leg, { scale = BIG, shadow = false })
				place:Put("mecha/robot_shin", leg * C(0, -19 * BIG, 0), { scale = BIG, shadow = false })
			end
			place:Put("mecha/hen", place:At(0.45, 0.4, 360), { scale = 1.2, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "mecha/star",
		ring = "mecha/ring",
		glow = "mecha/glow",
		hazard = "mecha/mine",
		nest = "mecha/nest",
		cell = "mecha/cell",
	},
} :: Any

return Pack
