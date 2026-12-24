--!strict
--[[
	Any-size hide and seek: five who play hide themselves as things of the land, a mushroom beside the mushrooms, a bale beside the bales, a tree among
	trees. Each has grown to the size of what it plays, and whoever wants to have it must be as large. What they hide as comes from what
	really stands there (Land.Things), so every land and every round has its own, and nobody has to write a list.

		Seek.make(seed, place) -> { { recipe, x, z, r, scale, wide, tall, size, line } }      the same on both sides
		Seek.reach(row, size) -> studs from the middle of the thing within which somebody of this size touches it
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Things = require(ReplicatedStorage.Systems.Land.Things)

local Seek = {}

Seek.COUNT = 4 -- seconds one counts with closed eyes
Seek.TIME = 240 -- after that they come out by themselves and laugh
Seek.WANT = { 2, 2, 1 } -- how many of each size
Seek.NEAR, Seek.FAR = 42, 185 -- studs from the stump
local TALL = { { 1.5, 5.5 }, { 7, 15 }, { 17, 37 } } -- what a kitten, a horse, a house can play
local LINES = { "boolet", "mochibun", "inklet", "budling", "twinklet", "mossbun", "cindlet", "jellow" }
local GAP = { 1.5, 3, 6 } -- between it and the real one

local function class(thing: any): number?
	for size, tall in TALL do
		if thing.tall >= tall[1] and thing.tall <= tall[2] then
			return size - 1
		end
	end
	return nil
end

-- Flat, dry, not on a road.
local function firm(x: number, z: number, r: number): boolean
	local low, high = math.huge, -math.huge
	for i = 0, 7 do
		local a = i / 8 * 2 * math.pi
		local y, road = Ground.Fine(x + math.sin(a) * r, z + math.cos(a) * r)
		low, high = math.min(low, y), math.max(high, y)
		if y < 1.2 or road > 0 then
			return false
		end
	end
	return high - low < 1.5 + r * 0.35
end

local cache: any = {}

function Seek.make(seed: number, place: any): { any }
	if cache.seed == seed and cache.id == place.id then
		return cache.rows
	end
	local rng = Rng.new(seed)
	local around: { any }, could: { { any } } = {}, { {}, {}, {} }
	for _, thing in Things.of(place.land) do
		local far = math.sqrt((thing.x - place.x) ^ 2 + (thing.z - place.z) ^ 2)
		if far < Seek.FAR + 40 and thing.wide then
			table.insert(around, thing)
			local size = class(thing)
			if
				size
				and not thing.on
				and not thing.flat
				and thing.wide < Big.SIZES[size + 1].studs * 2.2 + 4
				and far > Seek.NEAR
				and far < Seek.FAR
				and math.abs(Things.place(thing).Position.Y - Ground.Height(thing.x, thing.z)) < 6
			then
				table.insert(could[size + 1], thing)
			end
		end
	end
	local rows: { any }, had: { [string]: number } = {}, {}
	local function free(x: number, z: number, r: number): boolean
		for _, thing in around do
			local gap = r * 0.8 + thing.wide * 0.4
			if (thing.x - x) ^ 2 + (thing.z - z) ^ 2 < gap * gap then
				return false
			end
		end
		for _, row in rows do
			if (row.x - x) ^ 2 + (row.z - z) ^ 2 < 40 * 40 then
				return false -- one by one, and not two in one bush
			end
		end
		return firm(x, z, r)
	end
	for size, want in Seek.WANT do
		local left = rng:Shuffle(could[size])
		-- first a kind nobody plays yet, then again
		for most = 1, 3 do
			for _, thing in left do
				if want == 0 then
					break
				elseif (had[thing.recipe] or 0) < most then
					local a = rng:Next() * 2 * math.pi
					local r = thing.wide / 2
					for i = 0, 5 do
						local way, far = a + i * math.pi / 3, r * 2 + GAP[size]
						local x, z = thing.x + math.sin(way) * far, thing.z + math.cos(way) * far
						if free(x, z, r) then
							had[thing.recipe] = (had[thing.recipe] or 0) + 1
							want -= 1
							table.insert(rows, {
								recipe = thing.recipe,
								x = x,
								z = z,
								r = a,
								scale = thing.scale,
								wide = thing.wide,
								tall = thing.tall,
								size = size - 1,
								line = LINES[1 + math.floor(rng:Next() * #LINES)],
							})
							break
						end
					end
				end
			end
		end
	end
	cache = { seed = seed, id = place.id, rows = rows }
	return rows
end

function Seek.reach(row: any, size: number): number
	return 3 + row.wide * 0.4 + Big.SIZES[size + 1].studs * 0.35
end

return Seek
