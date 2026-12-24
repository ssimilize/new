-- Sod: the meadow a Hill of Toon Meadows still wears when it gets up. Pets stand 150 high; each piece has its anchor at the origin,
-- y out of the body, -z where the pet looks (Forms.luau, `load`).
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local GRASS, FRESH, DEEP, EARTH, ROOT = 0x63C945, 0x8FE055, 0x45AE40, 0x9A5F38, 0xD9A066
local toon = Skin.toon

local function blade(Shape: Any, tall: number, wide: number, colour: number): Any
	return Shape.lathe(
		{ { 0, tall, true }, { wide * 0.6, tall * 0.45 }, { wide, -tall * 0.08 }, { 0, -tall * 0.2 } },
		{ sides = 5, smooth = 1, colour = colour }
	)
end

-- Torn turf that hangs down: a tongue of grass, earth at its end, and here and there a root.
local function hang(
	Shape: Any,
	into: Any,
	x: number,
	y: number,
	z: number,
	a: number,
	long: number,
	i: number
)
	local tongue = Shape.ball(Vector3.new(17, long, 6), 1):Paint(if i % 2 == 0 then GRASS else DEEP)
	tongue:Split(function(_, py)
		return -long * 0.27 - py
	end, EARTH)
	into:Add(tongue:Turn(0, 90 - math.deg(a), 0), x, y - long * 0.3, z)
	if i % 4 == 0 then
		local c, s = math.cos(a), math.sin(a)
		into:Add(Shape.tube({
			{ x, y - long * 0.6, z },
			{ x + c * 3, y - long * 0.85, z + s * 3 },
			{ x + c * 1 - s * 3, y - long * 1.15, z + s * 1 + c * 3 },
		}, function(t)
			return 1.3 - t
		end, { sides = 4, smooth = 1, colour = ROOT }))
	end
end

return {
	-- On the crown, between the ears.
	["toon/sod_cap"] = function(make: Any)
		local Shape = make.Shape
		local cap = Shape.ball(Vector3.new(50, 17, 40), 3):Paint(GRASS):Move(0, 1, 12)
		cap:Split(function(_, y)
			return -2.5 - y
		end, EARTH)
		for i = 0, 8 do -- a fringe over the brow and the temples
			local a = math.rad(180 + i * 22.5)
			hang(Shape, cap, math.cos(a) * 22, 1, 12 + math.sin(a) * 18, a, 9 + (i % 3) * 2, i + 1)
		end
		for i, at in
			{ { -13, 4, 26, 22 }, { -4, 2, 32, 6 }, { 6, 6, 27, -8 }, { 14, 9, 22, -24 }, { 0, 20, 24, 4 } }
		do
			cap:Add(
				blade(Shape, at[3] * 0.8, 4.4, if i % 2 == 0 then FRESH else GRASS):Turn(-8, 0, at[4]),
				at[1],
				7,
				at[2]
			)
		end
		return toon(make, cap, 50, 0.6)
	end,
	-- Round the neck: a collar of meadow with daisies in it.
	["toon/sod_collar"] = function(make: Any)
		local Shape = make.Shape
		local collar = Shape.new()
		local points = {}
		for i = 0, 13 do
			local a = i / 14 * 2 * math.pi
			-- low on the chest, high on the nape
			points[i + 1] = { math.cos(a) * 38, -9 + 9 * math.sin(a), 8 + math.sin(a) * 27 }
		end
		collar:Add(Shape.tube(points, function(t)
			return 6.5 + 1.2 * math.sin(t * 40)
		end, { closed = true, sides = 6, smooth = 1, colour = GRASS }))
		for i = 0, 11 do
			local a = i / 12 * 2 * math.pi
			local x, y, z = math.cos(a) * 41, -9 + 9 * math.sin(a), 8 + math.sin(a) * 30
			hang(Shape, collar, x, y - 2, z, a, 15 + (i % 3) * 4, i)
			if i % 2 == 1 then
				local daisy = Shape.lathe(
					{ { 0, 1.4 }, { 5, 0.7 }, { 5, -0.7 }, { 0, -1 } },
					{ sides = 7, colour = 0xFFFFFF }
				)
				daisy:Add(Shape.ball(3.4, 1):Paint(0xFFC933), 0, 1.2, 0)
				collar:Add(
					daisy:Turn(62, 90 - math.deg(a), 0),
					x + math.cos(a) * 5,
					y + 4,
					z + math.sin(a) * 5
				)
			end
		end
		return toon(make, collar, 60, 0.6)
	end,
	-- Over the back and down both flanks.
	["toon/sod_rug"] = function(make: Any)
		local Shape = make.Shape
		local rug = Shape.ball(Vector3.new(98, 40, 88), 3, 2.3):Paint(GRASS):Move(0, -14, 8)
		rug:Split(function(x, y, z)
			return math.min(Skin.soft(x, z, 24, 6) - 0.3, y + 12)
		end, FRESH)
		rug:Split(function(_, y)
			return -20 - y
		end, EARTH)
		for i = 0, 13 do
			local a = i / 14 * 2 * math.pi
			hang(Shape, rug, math.cos(a) * 47, -14, 8 + math.sin(a) * 42, a, 26 + (i * 7 % 5) * 4, i)
		end
		return toon(make, rug, 90, 0.7)
	end,
}
