--[[
	Ground: the Patchwork as pure numbers, the same on the server and on every client. Other systems ask through the API of
	Land (server and client offer the same functions).

	  Ground.At(x, z) -> land id            Ground.Height(x, z) -> studs      Ground.Hour(now) -> 0..24
	  Ground.Thing(key) -> row | nil        Ground.Things(x, z, reach) -> { row }      Ground.All(land) -> { row }
	      row = { key, recipe, land, x, z, r, natural }
	  Ground.Spots(land, kind) -> { { x, z, ... } }     bath hill print seesaw champion hole gate

	Height is 0 everywhere for now: the hills come from labs/openland, in this one function.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)

local Ground = { At = Lands.at }

local BATHS_AT = 12 -- a bath is this wide, studs from its middle
local SPOTS = {
	bath = { { -240, 180 } },
	hill = { { 330, -330 }, { -340, -300 }, { 300, 340 } },
	print = { { 60, -260 } },
	champion = { { 200, 60 }, { -200, -60 }, { 0, 260 } },
	hole = { { -120, 330 }, { 380, 40 } },
	gate = { { 130, 210 }, { -330, 60 } },
}

function Ground.Height(_x: number, _z: number): number
	return 0
end

function Ground.Hour(now: number): number
	return now % Lands.DAY / Lands.DAY * 24
end

function Ground.Spots(land: string, kind: string): { any }
	local home, list = Lands.ById[land], {}
	if kind == "seesaw" then
		for _, seam in Lands.SEAMS do
			if seam.a == land or seam.b == land then
				local dx, dz = home.x - seam.x, home.z - seam.z
				local far = math.sqrt(dx * dx + dz * dz)
				table.insert(list, {
					seam = seam.id,
					to = if seam.a == land then seam.b else seam.a,
					x = seam.x + dx / far * 45,
					z = seam.z + dz / far * 45,
				})
			end
		end
		return list
	end
	for _, at in SPOTS[kind] or error("no such spot: " .. tostring(kind)) do
		table.insert(list, { x = home.x + at[1], z = home.z + at[2], reach = BATHS_AT })
	end
	return list
end

-- Free of the ranches and of the places above?
local function free(land: string, x: number, z: number): boolean
	if land == "toon" then
		for _, site in Lands.SITES do
			if math.abs(site.x - x) < 80 and math.abs(site.z - z) < 80 then
				return false
			end
		end
	end
	for kind in SPOTS do
		for _, spot in Ground.Spots(land, kind) do
			if math.abs(spot.x - x) < 40 and math.abs(spot.z - z) < 40 then
				return false
			end
		end
	end
	return true
end

local made: { [string]: { any } } = {}
function Ground.All(land: string): { any }
	if made[land] then
		return made[land]
	end
	local list, home, rng = {}, Lands.ById[land], Rng.new(Rng.seed("things", land))
	local reach = Lands.SIDE / 2 - Config.MARGIN
	for n = 1, Config.COUNT do
		local size = rng:Weighted(Config.SHARE)
		local recipe = rng:Pick(Config.THINGS[land][size])
		local x, z
		repeat
			x, z = home.x + rng:Float(-reach, reach), home.z + rng:Float(-reach, reach)
		until free(land, x, z)
		list[n] = {
			key = "t_" .. land .. "_" .. n,
			recipe = recipe,
			land = land,
			x = x,
			z = z,
			r = rng:Float(0, 2 * math.pi),
			natural = size - 1,
		}
	end
	made[land] = list
	return list
end

function Ground.Thing(key: string): any
	local land, n = string.match(key, "^t_(%l+)_(%d+)$")
	return if land and Lands.ById[land] then Ground.All(land)[tonumber(n)] else nil
end

function Ground.Things(x: number, z: number, reach: number): { any }
	local list = {}
	for _, land in Lands.List do
		if math.max(math.abs(land.x - x), math.abs(land.z - z)) < Lands.SIDE / 2 + reach then
			for _, row in Ground.All(land.id) do
				if (row.x - x) ^ 2 + (row.z - z) ^ 2 <= reach * reach then
					table.insert(list, row)
				end
			end
		end
	end
	return list
end

return Ground
