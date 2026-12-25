--[[
	Side: from which side one looks at a fight. The wild one stays where it stands, and the picture (Places: the lens over 0, 0, 0, looking
	along -z) may lie round it in sixteen directions. Pure: the same place and the same sun give the same picture.

	  Side.pick(land, x, z, size?, sun?) -> x, z, yaw, told      the best one. sun = the way to the sun, or to the moon by night
	  told = { flat, wet, moves, sun, land }                     what it was worth, for the specs:
	      flat    how uneven the ground of the four rows is, 0 = a table         wet    water in the rows
	      moves   how many of its size have to make room
	      sun     how far one looks into the light, 0 to 1. Behind the lens and at its side are equally good: 0
	      land    how much of the width has something of the land behind the two, 0 to 1

	  Side.turned(yaw, sun) -> yaw      for a picture whose place is given (hold): no farther round than until the light comes from the side
	  Side.light() -> Vector3           the way to the lamp in the sky, on this screen: the sun, by night the moon

	Flat comes first, dry before everything: whoever stands in a hole or in a pond cannot be read. Among sides as good as that one the
	light decides, and then what is to be seen: against the sun both are dark before a white sky, and before an empty field a fight is
	nowhere (the first evening filmed in Roblox, 24 December 2026, fight 3 on the cream of Plush).
]]

local Places = require(script.Parent.Places)
local Room = require(script.Parent.Room)

local sin, cos, abs, max, min, floor = math.sin, math.cos, math.abs, math.max, math.min, math.floor

local Side = {}

local SIDES = 16
local AGAINST, SCENE = 0.34, 0.2 -- what looking straight into a low sun costs, and what a full horizon is worth
local SPOILS, TOWER = 0.02, 0.03 -- for each that has to make room, by its size, and for each that stands behind and is too high
local FAR = 420 -- studs: so far away something still counts as the land behind them
local COLUMNS = 12 -- of the width of the picture
local SEEN, FULL = 0.035, 0.11 -- height by distance: from here on one sees that there is something, and here it is as good as it gets
local RISES = { 150, 230, 340 } -- studs from the lens at which the ground is asked whether it rises

local HALF = Places.WEDGE * Places.PHONE -- half the width of the picture, one stud from the lens

local function turned(yaw: number, x: number, z: number): (number, number)
	local s, c = sin(yaw), cos(yaw)
	return x * c + z * s, z * c - x * s
end

local function share(high: number): number
	return math.clamp((high - SEEN) / (FULL - SEEN), 0, 1)
end

function Side.pick(
	land: any,
	x: number,
	z: number,
	size: number?,
	sun: Vector3?
): (number, number, number, any)
	local deep = Places.deep(size or 2)
	local foe = Places.home("it", 0, size or 2)
	local around = if land.Things then land:Things(x, z, FAR) else {}
	local best, bx, bz, byaw, btold = math.huge, x, z, 0, nil
	local columns = table.create(COLUMNS, 0)

	for n = 0, SIDES - 1 do
		local yaw = n * 2 * math.pi / SIDES
		-- The foe's place in the picture is where it stands now.
		local hx, hz = turned(yaw, foe.X, foe.Z)
		local ox, oz = x - hx, z - hz
		local base = Room.floor(land, ox, oz)

		local worst, sum, wet = 0, 0, 0
		for row = 0, 3 do
			local away = Places.deep(row)
			for _, across in { -0.6, 0, 0.4 } do
				local px, pz = turned(yaw, across * away, -away)
				local h = Room.floor(land, ox + px, oz + pz)
				-- A step counts by how much of the picture it is.
				local off = abs(h - base) / away
				if land:Height(ox + px, oz + pz) < 0 then
					wet += 1
					off += 1
				end
				worst, sum = max(worst, off), sum + off
			end
		end

		for column = 1, COLUMNS do
			local across = (column - 0.5) / COLUMNS * 2 - 1
			local most = 0
			for _, away in RISES do
				local px, pz = turned(yaw, across * HALF * away, -away)
				most = max(most, share((Room.floor(land, ox + px, oz + pz) - base) / away))
			end
			columns[column] = most
		end
		local moves = 0
		for _, thing in around do
			local px, pz = turned(-yaw, thing.x - ox, thing.z - oz)
			local away, tall = -pz, thing.tall or 0
			if away <= 0 or abs(px) >= away * 0.95 then
				continue
			elseif away < deep then
				moves += SPOILS * (thing.natural or 0)
			elseif away < Room.HORIZON and tall > away * Room.TOWERS then
				moves += TOWER -- it sinks into the ground (Room): two faces have the sky behind them
			else
				local worth = share(tall / away)
				if worth > 0 then
					local half = max(thing.wide or tall, 1) / 2
					local from = floor(((px - half) / away / HALF + 1) / 2 * COLUMNS) + 1
					local to = floor(((px + half) / away / HALF + 1) / 2 * COLUMNS) + 1
					for column = max(1, from), min(COLUMNS, to) do
						columns[column] = max(columns[column], worth)
					end
				end
			end
		end
		local behind = 0
		for column = 1, COLUMNS do
			behind += columns[column] / COLUMNS
		end

		-- The view goes to -z of the picture. A sun high in the sky dazzles nobody: only its level part counts.
		local into = 0
		if sun then
			local vx, vz = turned(yaw, 0, -1)
			into = max(0, vx * sun.X + vz * sun.Z)
		end

		local score = worst * 2 + sum / 12 + moves + AGAINST * into - SCENE * behind
		if score < best - 1e-6 then
			best, bx, bz, byaw = score, ox, oz, yaw
			btold = { flat = worst, wet = wet, moves = moves, sun = into, land = behind }
		end
	end
	return bx, bz, byaw, btold
end

local BESIDE = math.rad(80) -- from the way one looks to the way to the sun
local LOW = 0.5 -- the level part of the way to the sun: with less of it the sun stands high and shines in nobody's eyes
function Side.turned(yaw: number, sun: Vector3): number
	if math.sqrt(sun.X ^ 2 + sun.Z ^ 2) < LOW then
		return yaw
	end
	local there = math.atan2(-sun.X, -sun.Z)
	local off = (yaw - there + math.pi) % (2 * math.pi) - math.pi
	return if abs(off) >= BESIDE then yaw else there + (if off < 0 then -BESIDE else BESIDE)
end

function Side.light(): Vector3
	local Lighting = game:GetService("Lighting")
	local sun = Lighting:GetSunDirection()
	return if sun.Y < 0 then Lighting:GetMoonDirection() else sun
end

return Side
