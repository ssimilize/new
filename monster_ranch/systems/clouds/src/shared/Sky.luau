--!strict
--[[
	Sky: the clouds as pure rules. Where one is follows from its row and the time, the same on both sides.

	A row  { land, x, z      where it set out          path = { { x, z } } | false    the corners it rolls along, the last one is where it rests
	         at              when, unix                hop = how much higher than usual it flies, in taps
	         coat, full      what is in it, 0..1       since = unix | false           it has been drinking since then
	         by = { userId } | false                   who holds it: then it is where the first of them is
	         ears = 0..3 | false                       somebody is asleep in it; so often it was pushed
	         low = y | false                           it lies down where its way ends, its middle so high }

		Sky.homes(land) -> { { x, z } }                       where the three hang
		Sky.at(row, now) -> x, y, z, speed                    its middle; y over the zero of the land
		Sky.rests(row, now) -> boolean
		Sky.full(row, now) -> 0..1
		Sky.bat(row, now, dx, dz, others) -> path, id | nil, seconds      others = { [id] = { x, z } }: which one it runs into, and when
		Sky.push(land, x, z, dx, dz, far) -> path                          rolls so far and bounces off the rim of its land
		Sky.hours(sky, hour) -> boolean
		Sky.source(facts) -> Skies row | nil                  what it would drink here. facts = { hour, water, hill, smoke, bloom, still }
		Sky.clash(a, b) -> coat | nil                         what the one becomes that was batted into the other
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Skies = require(ReplicatedStorage.Content.Skies)
local Config = require(script.Parent.Config)

type Any = any
type Spot = { number }

local Sky = {}

local sqrt, min, max, clamp, sin, cos, pi =
	math.sqrt, math.min, math.max, math.clamp, math.sin, math.cos, math.pi

function Sky.homes(land: string): { Spot }
	local row = Lands.ById[land]
	local list = {}
	for n = 1, Config.EACH do
		local a = n / Config.EACH * 2 * pi + #land
		list[n] = { row.x + cos(a) * 300, row.z + sin(a) * 300 }
	end
	return list
end

local function length(x: number, z: number, path: { Spot }): number
	local sum = 0
	for _, to in path do
		sum += sqrt((to[1] - x) ^ 2 + (to[2] - z) ^ 2)
		x, z = to[1], to[2]
	end
	return sum
end

local function seconds(far: number): number
	return max(Config.FLIGHT * min(1, far / Config.ROLL + 0.2), far / Config.SPEED)
end

function Sky.at(row: Any, now: number): (number, number, number, number)
	local x, z, t = row.x, row.z, max(0, now - row.at)
	local y, speed = Config.HIGH, 0
	local path = row.path
	if path then
		local far = length(x, z, path)
		local whole = seconds(far)
		local u = min(1, t / whole)
		local gone = far * (1 - (1 - u) ^ 2)
		speed = if u < 1 then 2 * far * (1 - u) / whole else 0
		-- Over the ground it hops like a ball of wool: high first, then less.
		y += sin(min(1, u * 1.15) * pi) * (6 + Config.HOP * (row.hop or 0))
		for _, to in path do
			local leg = sqrt((to[1] - x) ^ 2 + (to[2] - z) ^ 2)
			if gone <= leg or to == path[#path] then
				local v = if leg > 0 then min(1, gone / leg) else 1
				x, z = x + (to[1] - x) * v, z + (to[2] - z) * v
				break
			end
			gone -= leg
			x, z = to[1], to[2]
		end
		t = max(0, t - whole)
		if row.low then
			local down = u * u * (3 - 2 * u)
			return x, y + (row.low - Config.HIGH) * down + sin(t * 0.7) * 0.8, z, speed
		end
	end
	-- It drifts: a slow round that begins where it lies.
	local drift = Config.DRIFT
	local a = t / drift.period * 2 * pi
	return x + sin(a) * drift.r, y + sin(t * 0.7) * drift.bob, z + (1 - cos(a)) * drift.r, speed
end

function Sky.rests(row: Any, now: number): boolean
	return not row.path or now - row.at >= seconds(length(row.x, row.z, row.path))
end

function Sky.full(row: Any, now: number): number
	return clamp((row.full or 0) + (if row.since then max(0, now - row.since) / Config.DRINK else 0), 0, 1)
end

function Sky.push(land: string, x: number, z: number, dx: number, dz: number, far: number): { Spot }
	local row = Lands.ById[land]
	local half = Lands.SIDE / 2 - Config.RIM
	local d = sqrt(dx * dx + dz * dz)
	if d < 1e-3 then
		dx, dz, d = 0, 1, 1
	end
	dx, dz = dx / d, dz / d
	-- whoever hangs over the rim already is brought inside first
	x, z = clamp(x, row.x - half, row.x + half), clamp(z, row.z - half, row.z + half)
	local path = {}
	for _ = 1, 4 do
		local tx = if dx > 0
			then (row.x + half - x) / dx
			elseif dx < 0 then (row.x - half - x) / dx
			else math.huge
		local tz = if dz > 0
			then (row.z + half - z) / dz
			elseif dz < 0 then (row.z - half - z) / dz
			else math.huge
		local leg = min(far, tx, tz)
		x, z = x + dx * leg, z + dz * leg
		if leg > 0.01 then
			table.insert(path, { x, z })
		end
		far -= leg
		if far <= 0.01 then
			break
		end
		if tx <= tz then
			dx = -dx
		else
			dz = -dz
		end
	end
	if #path == 0 then
		table.insert(path, { x, z })
	end
	return path
end

function Sky.bat(
	row: Any,
	now: number,
	dx: number,
	dz: number,
	others: { [string]: Spot }
): ({ Spot }, string?, number)
	local x, _, z = Sky.at(row, now)
	local d = sqrt(dx * dx + dz * dz)
	if d < 1e-3 then
		dx, dz, d = 0, 1, 1
	end
	dx, dz = dx / d, dz / d
	local best, hit: string?, near = Config.AIM, nil, 0
	for id, at in others do
		local ox, oz = at[1] - x, at[2] - z
		local far = sqrt(ox * ox + oz * oz)
		if far > 1 and far < Config.SEES then
			local way = (ox * dx + oz * dz) / far
			if way > best then
				best, hit, near = way, id, far
			end
		end
	end
	if hit then
		local at = others[hit]
		local share = max(0.05, near - Config.TOUCH) / near
		-- the other one may have drifted to the rim: this one does not follow it out there
		local land, half = Lands.ById[row.land], Lands.SIDE / 2 - Config.RIM
		local path = {
			{
				clamp(x + (at[1] - x) * share, land.x - half, land.x + half),
				clamp(z + (at[2] - z) * share, land.z - half, land.z + half),
			},
		}
		return path, hit, seconds(length(x, z, path))
	end
	local path = Sky.push(row.land, x, z, dx, dz, Config.ROLL)
	return path, nil, seconds(length(x, z, path))
end

function Sky.hours(sky: Any, hour: number): boolean
	if not sky.hours then
		return true
	end
	for _, span in sky.hours do
		if hour >= span[1] and hour < span[2] then
			return true
		end
	end
	return false
end

function Sky.source(facts: Any): Any
	for _, sky in Skies.List do
		local here = if sky.how == "water"
			then facts.water
			elseif sky.how == "hill" then facts.hill
			elseif sky.how == "smoke" then facts.smoke
			elseif sky.how == "bloom" then facts.bloom
			elseif sky.how == "light" then facts.still
			else false
		if here and Sky.hours(sky, facts.hour) then
			return sky
		end
	end
	return nil
end

local function made(how: string): string
	for _, sky in Skies.List do
		if sky.how == how then
			return sky.coat
		end
	end
	error("no such sky")
end

function Sky.clash(a: Any, b: Any): string?
	if a.full >= 1 and b.full >= 1 then
		return if a.coat ~= b.coat then made("mix") else nil
	elseif a.full <= 0 and b.full <= 0 then
		return made("hit")
	end
	return nil
end

return Sky
