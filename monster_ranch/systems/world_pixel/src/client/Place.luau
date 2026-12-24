--[[
	Pixel Land: the inside of an old game. In the middle his castle, and on it the final boss, who has been waiting for years. Around it
	platforms with trees and presents, a shop, the fire where one saves, clouds that sleep, bats, slimes, a ship under a balloon, the flag
	of the last level; far away hills with a road to the top, and villages.
]]

local Boss = require(script.Parent.Boss)
local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local BIG, CASTLE = Boss.BIG, 1.35 -- the boss, his castle
local HIGH = 58 -- where the castle's ground is
local C = CFrame.new

local NEAR = { "platform", "shop", "platform", "goal", "camp", "platform", "ship" }

local function near(place: Any)
	local rng = place.Rng
	local flaps = {}
	place.Data.flaps = flaps
	local count = place:Few(math.floor(place.Height / 34))
	for index = 1, count do
		local at = place:At(0.05 + (index - 0.5) / count * 0.85, index * 0.382 + 0.1, rng:Float(128, 168))
		local live = { bob = 3, period = 8, phase = index * 0.3, far = 900 }
		local kind = NEAR[(index - 1) % #NEAR + 1]
		local thing, life = place:Put("pixel/" .. kind, at, {
			scale = if kind == "platform" then rng:Float(0.85, 1.15) elseif kind == "goal" then 1.1 else 0.9,
			shadow = false,
			live = live,
		})
		if kind == "shop" or kind == "camp" then
			-- Whoever sells something turns to every customer.
			place:Watch(thing, { life = life, near = 420, turn = 2 })
		elseif kind == "platform" then
			-- Somebody stands on it, or would like to.
			local slime, own =
				place:Put("pixel/slime", at * C(2, 0, 4), { scale = 0.8, shadow = false, live = live })
			place:Watch(slime, { life = own, near = 420, turn = 4 })
		end
	end
	for index = 1, place:Few(16) do
		local at = place:At(0.03 + index * 0.056, index * 0.382 + 0.29, rng:Float(124, 176))
		place:Put("pixel/cloud", at, {
			scale = rng:Float(0.8, 1.3),
			shadow = false,
			live = { bob = 2, period = 7, phase = index * 0.2, far = 900 },
		})
	end
	-- Coins, where one would like to jump.
	for index = 1, place:Few(8) do
		local at = place:At(0.07 + index * 0.1, index * 0.382 + 0.19, rng:Float(118, 150))
		place:Put("pixel/coins", at, {
			scale = 1.1,
			shadow = false,
			live = { bob = 4, period = 4, phase = index * 0.23, far = 900 },
		})
	end
	-- Bats: two pictures each, one after the other.
	for index = 1, place:Few(7) do
		local at = place:At(0.1 + index * 0.115, index * 0.382 + 0.45, rng:Float(124, 172))
		local options = { scale = 1.7, shadow = false, stay = true }
		flaps[index] = {
			at = at,
			phase = index,
			up = place:Put("pixel/bat", at, options),
			down = place:Put("pixel/bat_down", C(0, 0, 40000), options),
		}
	end
end

local FAR = { "hill", "village", "hill", "cloud", "ship", "platform" }
local SIZE: { [string]: number } = { hill = 1.6, cloud = 3.4, village = 1.5, ship = 1.8 }
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 26))
	for index = 1, count do
		local kind = FAR[index % #FAR + 1]
		local size = (SIZE[kind] or 2.4) * rng:Float(0.9, 1.15)
		place:Put(
			"pixel/" .. kind,
			place:At(0.02 + (index - 0.5) / count * 0.86, index * 0.382 + 0.3, 376 + rng:Float(0, 44)),
			{ scale = size, shadow = false }
		)
	end
end

local Pack = {
	Id = "pixel",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		place:Put("pixel/castle", place:At(0, 0, 0, HIGH), { scale = CASTLE, shadow = false })
		Boss.Build(place, place:At(0, 0, 0, HIGH + 65 * CASTLE), BIG)
		near(place)
		far(place)
	end,
	Step = function(place: Any, beat: number)
		Boss.Step(place, beat)
		local frame = math.floor(beat * 4)
		for _, bat in place.Data.flaps or {} do
			local up = (frame + bat.phase) % 2 == 0
			if bat.shown ~= up then
				bat.shown = up
				bat.up:PivotTo(if up then bat.at else C(0, 0, 40000))
				bat.down:PivotTo(if up then C(0, 0, 40000) else bat.at * C(0, 3, 0))
			end
		end
	end,

	-- From far away: the castle with the boss, two hills, three blocks of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("pixel/block", place:At(0, index / 3, 215), { scale = 2.4, shadow = false })
			end
		else
			local foot = place:At(0, 0, 0, HIGH + 65 * CASTLE)
			place:Put("pixel/castle", place:At(0, 0, 0, HIGH), { scale = CASTLE, shadow = false })
			place:Put("pixel/boss_body", foot, { scale = BIG, shadow = false })
			place:Put("pixel/boss_head", foot * C(0, 21 * BIG, 2 * BIG), { scale = BIG, shadow = false })
			place:Put("pixel/boss_mean", foot * C(0, 21 * BIG, 2 * BIG), { scale = BIG, shadow = false })
			place:Put("pixel/hill", place:At(0.3, 0.3, 350), { scale = 1.8, shadow = false })
			place:Put("pixel/hill", place:At(0.6, 0.75, 350), { scale = 1.8, shadow = false })
			place:Put("pixel/cloud", place:At(0.45, 0.55, 340), { scale = 3.4, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "pixel/star",
		ring = "pixel/ring",
		glow = "pixel/glow",
		hazard = "pixel/cactus",
		nest = "pixel/nest",
		cell = "pixel/cell",
	},
} :: Any

return Pack
