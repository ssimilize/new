--!strict
--[[
	Wind: what blows over a hill and what flies past, all of it from one seed, so nothing about it is sent. t = seconds since this wind began.

	  Wind.gusts(seed, long) -> { { at, need, long } }       need: 1 = a horse holds it, 2 = only a house does
	  Wind.now(gusts, t) -> gust | nil, share                 the gust that blows now, and how far it is
	  Wind.next(gusts, t) -> gust | nil                       the one that blows, or the one that comes next
	  Wind.bends(gusts, t) -> 0..1.6                          how far trees and grass lie: a second ahead of the gust, twice as far for a great one
	  Wind.force(gusts, t) -> about 1, in a gust to 2.4       how hard it pulls
	  Wind.feast(t, long) -> 0..1                             the last seconds: how far the ropes have run out
	  Wind.stream(seed, place, gusts, long) -> { { id, kind, lane, at, side } }   at: when it is before her; side: where it comes from
	  Wind.item(item, t) -> x, y | nil                        to the side of her place and up; nil: not to be seen
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

export type Gust = { at: number, need: number, long: number }
export type Item = { id: number, kind: string, lane: number, at: number, side: number, phase: number }

local Wind = {}
local clamp, sin, max = math.clamp, math.sin, math.max
local G = Config.GUSTS

function Wind.gusts(seed: number, long: number): { Gust }
	local rng, list = Rng.new(seed), {}
	local at, small = G.first, 0
	while at < long - Config.FEAST.long - 3 do
		-- The first two are small, and a great one never comes twice in a row.
		local great = #list >= 2 and small >= 1 and rng:Chance(0.55)
		small = if great then 0 else small + 1
		table.insert(list, { at = at, need = if great then 2 else 1, long = G.long })
		at += G.least + rng:Next() * (G.most - G.least)
	end
	return list
end

function Wind.next(gusts: { Gust }, t: number): Gust?
	for _, gust in gusts do
		if t < gust.at + gust.long then
			return gust
		end
	end
	return nil
end

function Wind.now(gusts: { Gust }, t: number): (Gust?, number)
	local gust = Wind.next(gusts, t)
	if gust and t >= gust.at then
		return gust, (t - gust.at) / gust.long
	end
	return nil, 0
end

local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function Wind.bends(gusts: { Gust }, t: number): number
	local breath = 0.1 + 0.05 * sin(t * 1.3) + 0.04 * sin(t * 2.9)
	local gust = Wind.next(gusts, t + 0.001)
	-- the one before may still be ebbing away
	local most = 0
	for _, one in { gust :: any, Wind.next(gusts, t - 1.2) :: any } do
		local come = smooth((t - one.at + Config.TELLS) / 0.55)
		local gone = smooth((t - one.at - one.long) / 1.1)
		most = max(most, come * (1 - gone) * (if one.need == 2 then 1.5 else 0.8))
	end
	return breath + most
end

function Wind.force(gusts: { Gust }, t: number): number
	local gust, share = Wind.now(gusts, t)
	local blow = if gust then sin(math.pi * share) ^ 0.6 * (if gust.need == 2 then 1.4 else 0.7) else 0
	return 1 + 0.08 * sin(t * 0.9) + 0.05 * sin(t * 2.3) + blow
end

function Wind.feast(t: number, long: number): number
	local left = long - t
	local F = Config.FEAST
	if left > F.long or left < 0 then
		return 0
	end
	return smooth((F.long - left) / 5) * smooth(left / 4)
end

function Wind.stream(seed: number, place: number, gusts: { Gust }, long: number): { Item }
	local rng = Rng.new(Rng.hash("kites" .. seed .. ":" .. place))
	local list = {}
	local at, lane, sheep = Config.FIRST, 2, Config.SHEEP.first + rng:Next() * Config.SHEEP.spread
	local last: { [number]: string } = {}
	while at < long - Config.FEAST.long - 1 do
		local from = lane
		-- What is there while a gust blows (or just after) flies where that gust can be borne: nobody is asked for two sizes at once.
		local need = 0
		for _, gust in gusts do
			if at > gust.at - 0.7 and at < gust.at + gust.long + 0.5 then
				need = gust.need
			end
		end
		lane = if need == 2 then 1 elseif need == 1 then rng:Int(1, 2) else rng:Int(1, 3)
		if need == 0 and lane == from and rng:Chance(0.7) then
			lane = lane % 3 + 1
		end
		local kinds = Config.THINGS[lane]
		local kind = kinds[rng:Int(1, #kinds)]
		if kind == last[lane] then
			kind = kinds[rng:Int(1, #kinds)]
		end
		last[lane] = kind
		if at >= sheep and need == 0 then
			kind, lane = "sheep", 2
			sheep = at + Config.SHEEP.every + rng:Next() * Config.SHEEP.spread
		end
		table.insert(list, {
			id = #list + 1,
			kind = kind,
			lane = lane,
			at = at,
			side = if rng:Chance(0.5) then 1 else -1,
			phase = rng:Next() * 6.28,
		})
		at += Config.EVERY[1] + rng:Next() * (Config.EVERY[2] - Config.EVERY[1])
	end
	return list
end

function Wind.item(item: Item, t: number): (number?, number)
	local x = (t - item.at) * Config.SPEED
	if math.abs(x) > Config.SEEN then
		return nil, 0
	end
	local y = Config.LANES[item.lane] + 0.9 * sin(t * 1.7 + item.phase) + 0.4 * sin(t * 3.1 + item.phase)
	return x * -item.side, y
end

return Wind
