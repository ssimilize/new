--[[
	Lawn: what grows on a ranch by itself, as a pure function of whose it is and how wide it is: clover and flowers along the wreath
	and round the well of the village, high grass in a few corners, daisies here and there, a molehill. The way from the gate to the
	middle stays mown. Every home has two flowers of its own, so two lawns are never the same.

		Lawn.list(seed, edge) -> { { id, x, z, turn, scale, r } }      the most important first: a weak machine draws only the beginning
		Lawn.free(plant, pieces) -> boolean                          nothing she has put down stands on it
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)
local Measure: { [string]: { number } } = require(script.Parent.Measure) :: any
local Things = require(script.Parent.Things)

export type Plant = { id: string, x: number, z: number, turn: number, scale: number, r: number }

local Lawn = {}

local FLOWERS = { "toon/tuft_sun", "toon/tuft_pink", "toon/tuft_lilac", "toon/tuft_bud" }
local STEP = 5.2 -- studs from plant to plant along the wreath
local WAY = 5 -- so far from the line gate to middle it is mown
local HERD = 9 -- blades in one corner of high grass
local MOLE = 1.7 -- studs, half as wide as the molehill: that of the land is a hole for a kitten
local AIR = 0.5 -- studs between a thing and what steps aside for it

function Lawn.list(seed: number, edge: number): { Plant }
	local rng = Rng.new(seed)
	local first = rng:Int(1, #FLOWERS)
	local second = (first + rng:Int(0, #FLOWERS - 2)) % #FLOWERS + 1
	local mine = { FLOWERS[first], FLOWERS[second] }
	local rows: { { Plant } } = { {}, {}, {}, {} } -- wreath, well, corners, here and there
	local function put(list: { Plant }, id: string, x: number, z: number, scale: number, r: number)
		if x * x + z * z > (edge - 1) ^ 2 or (z > 0 and math.abs(x) < WAY + r) then
			return
		end
		for _, no in { Config.NEST, Config.GATE } do
			if (x - no.x) ^ 2 + (z - no.z) ^ 2 < (no.r + r) ^ 2 then
				return
			end
		end
		table.insert(list, { id = id, x = x, z = z, turn = rng:Float(0, 360), scale = scale, r = r })
	end

	local count = math.floor(2 * math.pi * edge / STEP)
	for index = 1, count do
		local a = (index + rng:Float(-0.3, 0.3)) / count * 2 * math.pi
		local far = edge - rng:Float(1.4, 3.4)
		local flower = index % 3 == 0
		put(
			rows[1],
			if flower then mine[1 + index // 3 % 2] else "toon/tuft_clover",
			math.sin(a) * far,
			math.cos(a) * far,
			rng:Float(0.4, 0.62) * (if flower then 1 else 0.9),
			1
		)
	end

	local town = Config.TOWN
	for index = 1, 9 do
		local a = (index + rng:Float(-0.25, 0.25)) / 9 * 2 * math.pi
		local far = town.r + rng:Float(0.4, 1.2)
		put(
			rows[2],
			if index % 2 == 0 then "toon/bit_daisy" else "toon/tuft_clover",
			town.x + math.sin(a) * far,
			town.z + math.cos(a) * far,
			if index % 2 == 0 then rng:Float(1, 1.4) else rng:Float(0.35, 0.5),
			0.7
		)
	end

	for _ = 1, 5 do -- corners where nobody has mown yet
		local a, far = rng:Float(0, 2 * math.pi), edge * rng:Float(0.45, 0.82)
		local X, Z = math.sin(a) * far, math.cos(a) * far
		for index = 1, HERD do
			local b, out = rng:Float(0, 2 * math.pi), 4.2 * math.sqrt(rng:Float(0, 1))
			local tall = index % 3 ~= 0
			put(
				rows[3],
				if tall then "toon/tuft_tall" elseif index == 9 then mine[1] else "toon/tuft",
				X + math.sin(b) * out,
				Z + math.cos(b) * out,
				rng:Float(0.3, 0.45) * (if tall then 1 else 1.4),
				0.8
			)
		end
	end

	for index = 1, math.floor(edge * 0.9) do
		local a, far = rng:Float(0, 2 * math.pi), (edge - 5) * math.sqrt(rng:Float(0.02, 1))
		local small = index % 3 == 0
		put(
			rows[4],
			if index == 1 then "toon/molehill" elseif small then "toon/bit_clover" else "toon/bit_daisy",
			math.sin(a) * far,
			math.cos(a) * far,
			if index == 1 then MOLE / Measure["toon/molehill"][1] else rng:Float(0.75, 1.25),
			if index == 1 then MOLE else 0.4
		)
	end

	-- One of each in turn, so a weak machine has a little of everything.
	local all, index = {}, 1
	local most = math.max(#rows[1], #rows[2], #rows[3], #rows[4])
	while index <= most do
		for _, list in rows do
			if list[index] then
				table.insert(all, list[index])
			end
		end
		index += 1
	end
	return all
end

function Lawn.free(plant: Plant, pieces: any): boolean
	for _, piece in pieces do
		local thing = not piece.on and Things.get(piece.recipe)
		if thing then
			local room = Things.wide(thing, piece.size) / Config.SNUG + plant.r + AIR
			if (piece.x - plant.x) ^ 2 + (piece.z - plant.z) ^ 2 < room * room then
				return false
			end
		end
	end
	return true
end

return Lawn
