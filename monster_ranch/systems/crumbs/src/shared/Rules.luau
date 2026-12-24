--[[
	Rules: where the crumbs lie, and how many she may find. The same on both sides, so nothing about a crumb is ever sent before it is found.

	  Rules.day(unix) -> n                                 the game day: with it all of them lie somewhere else
	  Rules.at(cx, cz, day) -> { x, y, z, land, stuff, tree } | nil      the crumb of a cell; tree = { x, z, wide, tall } | nil, what a house shakes
	  Rules.cell(x, z) -> cx, cz                           Rules.id(cx, cz) -> number
	  Rules.meets(crumb, size, ax, az, bx, bz, extra, gold?) -> boolean        was it within reach on her way from a to b? In golden light
	                                                       none hides in a tree
	  Rules.around(ax, az, bx, bz, size, fn(cx, cz))       every cell she could find something in
	  Rules.purse(now) -> purse      Rules.left(purse, now) -> units      Rules.take(purse, now, n) -> boolean
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Things = require(ReplicatedStorage.Systems.Land.Things)
local Config = require(ReplicatedStorage.Systems.Crumbs.Config)

local CELL = Config.CELL
local TRIES = 5
local EDGE = Lands.HALF

local Rules = {}

function Rules.day(unix: number): number
	return unix // Lands.DAY
end

function Rules.cell(x: number, z: number): (number, number)
	return x // CELL, z // CELL
end

function Rules.id(cx: number, cz: number): number
	return (cx + 512) * 1024 + cz + 512
end

-- The thing a house brushes against: the nearest one that is about as large as a horse, or larger.
local function tree(land: string, x: number, z: number): any
	local best, near = nil, Config.TREE
	for _, row in Things.of(land) do
		if not row.on and not row.none and row.tall >= 6 and row.wide < 60 then
			local dx, dz = row.x - x, row.z - z
			if math.abs(dx) < Config.TREE + 30 and math.abs(dz) < Config.TREE + 30 then
				local far = math.sqrt(dx * dx + dz * dz) - row.wide / 2
				if far < near then
					best, near = row, far
				end
			end
		end
	end
	return best and { x = best.x, z = best.z, wide = best.wide, tall = best.tall }
end

local made: { [number]: any } = {}
local of, count = -1, 0

local function find(cx: number, cz: number, day: number): any
	local mx, mz = (cx + 0.5) * CELL, (cz + 0.5) * CELL
	if math.max(math.abs(mx), math.abs(mz)) > EDGE then
		return false
	end
	local rng = Rng.new(Rng.seed("crumb", cx, cz, day))
	for _ = 1, TRIES do
		local x, z = mx + rng:Float(-0.45, 0.45) * CELL, mz + rng:Float(-0.45, 0.45) * CELL
		local land = Ground.At(x, z)
		if Lands.open(land) and Things.free(land, x, z, 2, Things.of(land)) then
			return {
				x = x,
				y = Ground.Floor(x, z),
				z = z,
				land = land,
				stuff = Lands.ById[land].stuff,
				tree = tree(land, x, z),
			}
		end
	end
	return false
end

function Rules.at(cx: number, cz: number, day: number): any
	if of ~= day or count > 4000 then -- two days are never needed at once
		table.clear(made)
		of, count = day, 0
	end
	local id = Rules.id(cx, cz)
	local row = made[id]
	if row == nil then
		row = find(cx, cz, day)
		made[id] = row
		count += 1
	end
	return row or nil
end

function Rules.meets(
	crumb: any,
	size: number,
	ax: number,
	az: number,
	bx: number,
	bz: number,
	extra: number,
	gold: boolean?
): boolean
	local x, z, reach = crumb.x, crumb.z, Config.REACH[size + 1] + extra
	if size == 2 and crumb.tree and not gold then
		x, z = crumb.tree.x, crumb.tree.z
		reach = Big.SIZES[3].studs * 0.42 + crumb.tree.wide * 0.4 + extra
	end
	local dx, dz = bx - ax, bz - az
	local long = dx * dx + dz * dz
	local t = if long > 0 then math.clamp(((x - ax) * dx + (z - az) * dz) / long, 0, 1) else 0
	return (ax + dx * t - x) ^ 2 + (az + dz * t - z) ^ 2 <= reach * reach
end

function Rules.around(
	ax: number,
	az: number,
	bx: number,
	bz: number,
	size: number,
	fn: (number, number) -> ()
)
	local reach = Config.REACH[size + 1] + Config.EXTRA + (if size == 2 then Config.TREE + 30 else 0)
	local x1, z1 = Rules.cell(math.min(ax, bx) - reach, math.min(az, bz) - reach)
	local x2, z2 = Rules.cell(math.max(ax, bx) + reach, math.max(az, bz) + reach)
	for cx = x1, x2 do
		for cz = z1, z2 do
			fn(cx, cz)
		end
	end
end

-- ─── How many: a purse that fills again by itself ────────────────────────────────────

function Rules.purse(now: number): any
	return { has = Config.FULL, at = now }
end

function Rules.left(purse: any, now: number): number
	return math.min(Config.FULL, purse.has + math.max(0, now - purse.at) * Config.BACK / 60)
end

function Rules.take(purse: any, now: number, n: number): boolean
	local left = Rules.left(purse, now)
	if left < n then
		return false
	end
	purse.has, purse.at = left - n, now
	return true
end

return Rules
