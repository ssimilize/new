--!strict
--[[
	Ripple: small drawn strokes on the water around whoever looks. The waves of the drawn ground (Drawn, tile.foam) are for the saddle and the hill;
	a kitten sees ten studs of water, and there they stand too far apart. So one sheet goes with the eye: its pattern comes again every STEP
	studs, and it moves by whole steps, so nobody sees that it moves.

		Ripple.sheet(which: 1 | 2) -> { places, normals, paints, faces, low, high }     around 0,0; two of them, they take turns
		Ripple.under(x, z) -> x, z                                                      where its middle belongs for an eye there
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Ripple = {}

Ripple.STEP = 32
Ripple.REACH = 48 -- half of the sheet: at least 32 studs of it on every side of the eye
Ripple.AFLOAT = 0.13 -- just under the foam of the drawn ground

local CELL = 4
local TIMES = Ripple.STEP // CELL
local FULL = 0.72 -- share of the cells that have a stroke
local WHITE = Color3.new(1, 1, 1)

function Ripple.under(x: number, z: number): (number, number)
	return math.round(x / Ripple.STEP) * Ripple.STEP, math.round(z / Ripple.STEP) * Ripple.STEP
end

function Ripple.sheet(which: number): any
	local places: { Vector3 }, normals: { Vector3 }, paints: { Color3 }, faces: { { number } } =
		{}, {}, {}, {}
	-- One bow, thick in its middle, pointed at both ends.
	local function stroke(x: number, z: number, long: number, turn: number)
		local cx, cz = math.cos(turn), math.sin(turn)
		local function at(u: number, v: number): number
			table.insert(places, Vector3.new(x + u * cx - v * cz, Ripple.AFLOAT, z + u * cz + v * cx))
			table.insert(normals, Vector3.yAxis)
			table.insert(paints, WHITE)
			return #places
		end
		local upper = at(-long, 0)
		local under = upper
		for n = 1, 3 do
			local u = n / 2 - 1
			local bow = 1 - u * u
			local up, down =
				at(u * long, (-0.42 * long - 0.045) * bow), at(u * long, (-0.42 * long + 0.075) * bow)
			table.insert(faces, { upper, down, up })
			if under ~= upper then
				table.insert(faces, { upper, under, down })
			end
			upper, under = up, down
		end
		table.insert(faces, { upper, under, at(long, 0) })
	end
	local many = Ripple.REACH // CELL
	for a = -many, many - 1 do
		for b = -many, many - 1 do
			-- the same dice in every repetition
			local dice = Rng.new(Rng.seed("ripple", a % TIMES, b % TIMES))
			if (a + b) % 2 == which % 2 and dice:Next() < FULL then
				local x, z = (a + dice:Float(0.15, 0.85)) * CELL, (b + dice:Float(0.15, 0.85)) * CELL
				stroke(x, z, dice:Float(0.32, 0.85), dice:Float(-0.35, 0.35))
			end
		end
	end
	local low, high = places[1], places[1]
	for _, place in places do
		low, high = low:Min(place), high:Max(place)
	end
	return { places = places, normals = normals, paints = paints, faces = faces, low = low, high = high }
end

return Ripple
