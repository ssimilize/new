-- The tower of Toon Meadows: a beanstalk of three vines, a face in every knot, and Grandpa Bean at its foot.
local Ink = require(script.Parent.Parent.Ink)

local GREEN, DEEP, LIME = 0x7FE65C, 0x3FBF62, 0xCBF76A

-- A leaf with a rib, 1 long, lying along +z, a little hollow.
local function leaf(Shape, long: number, wide: number, colour, rib, fine: number?): any
	local out = Shape.slab(Shape.Outline.leaf(long, wide, fine or 4), long * 0.05, { colour = colour })
	out:Split(function(x)
		return math.abs(x) - long * 0.022
	end, nil, rib)
	return out:Turn(-90, 0, 0)
end

-- What all knots share: the bulge with its collar of leaves.
local function knot(make): any
	local Shape = make.Shape
	local body = Shape.ball(Vector3.new(63, 49, 61), 3, 2.3):Paint(GREEN)
	-- A lighter face, its edge in waves like on a mask.
	body:Split(function(x, y, z)
		return if z < 0 then -9 else 21 + 2 * math.sin(x * 0.4) - math.sqrt(x * x * 0.62 + (y + 2) ^ 2 * 1.3)
	end, LIME)
	for i = 0, 4 do
		local a = i / 5 * 360 + 36
		body:Add(
			leaf(Shape, 34, 17, if i % 2 == 0 then DEEP else GREEN, LIME, 2):Move(0, 0, 14):Turn(-38, a, 0),
			math.sin(math.rad(a)) * 15,
			17,
			math.cos(math.rad(a)) * 15
		)
	end
	return body
end

-- With its face: sockets cut into the wood, eyes that are balls, a bud for a nose.
local function smile(make, options: any): any
	local face = table.clone(options)
	face.y, face.size, face.apart, face.cute = 6, 15, 0.7, true
	face.iris, face.cheeks, face.hair, face.cell, face.sides = 0x2F9E6B, Ink.CHEEK, DEEP, 2.1, 10
	face.skin = 0xB6EC63
	local pieces = make.Craft.toon(
		knot(make),
		{ unit = 34, line = 0.8, strokes = 0, shine = false, shade = 0.28, face = face }
	)
	pieces[1].shape:Add(make.Shape.ball(Vector3.new(9, 8, 8), 2):Paint(DEEP):Soft(180), 0, -1.5, 32.5)
	return pieces
end

return {
	-- 100 studs of the stalk. The vines turn by a third on the way up, so the pieces stand on each other without a seam.
	["toon/stalk"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local stalk = Shape.new()
			for v = 0, 2 do
				local points = {}
				for i = 0, 6 do
					local t = i / 6
					local a = (v + t) / 3 * 2 * math.pi
					points[i + 1] = { math.cos(a) * 11.5, t * 100, math.sin(a) * 11.5 }
				end
				stalk:Add(Shape.tube(points, function(t)
					return 10.5 + 1.1 * math.sin(t * 4 * math.pi + v)
				end, { sides = 7, smooth = 1, cap = "flat", colour = ({ GREEN, DEEP, LIME })[v + 1] }))
			end
			-- Curls that hold on to nothing.
			for i = 0, 1 do
				local a = i / 2 * 2 * math.pi + 0.7
				local curl = {}
				for k = 0, 6 do
					local t = k / 6
					local r = 7 * (1 - t * 0.8)
					curl[k + 1] = { 8 + math.sin(t * 9) * r, t * 5, (1 - math.cos(t * 9)) * r }
				end
				stalk:Add(
					Shape.tube(curl, function(t)
						return 1.5 * (1 - 0.6 * t)
					end, { sides = 4, smooth = 1, colour = LIME }):Turn(0, -math.deg(a), 0),
					math.cos(a) * 15,
					22 + i * 44,
					math.sin(a) * 15
				)
			end
			return make.Craft.toon(
				stalk,
				{ unit = 34, line = 0.8, strokes = 0, seed = 6, shine = false, shade = 0.28 }
			)
		end,
	},

	-- A knot asleep: 60 across, its middle in the stalk.
	["toon/knot_nap"] = {
		landmark = true,
		make = function(make)
			return smile(make, { lid = 1, mouth = "o", wide = 0.42, drop = 1.06 })
		end,
	},
	-- The same one when somebody flies by.
	["toon/knot"] = {
		landmark = true,
		make = function(make)
			return smile(make, { lid = 0.04, mouth = "laugh", wide = 1.02, drop = 0.98, brow = -8 })
		end,
	},

	-- A leaf as big as a tennis court, its stem at the origin, along +z: up from the stalk, level where one stands, and the tip hangs.
	-- 48 long, 27 wide, folded a little along its rib; 6.5 over the origin in the middle (systems/toon Stalk reckons with that).
	["toon/leaf"] = function(make)
		local Shape = make.Shape
		local function high(u: number): number
			return 6.5 * (1 - (1 - math.min(u / 0.34, 1)) ^ 2) - 8 * math.max(0, (u - 0.62) / 0.38) ^ 2
		end
		local big = Shape.sheet(1, 1, {
			cells = { 10, 8 },
			thick = 1.1,
			soft = 50,
			at = function(u, v)
				local across = (v - 0.5) * 2
				local half = 1.3 + 12.4 * math.sin(math.pi * math.clamp(u, 0, 1) ^ 0.74) ^ 0.72
				local wave = 0.5 * math.sin(u * 17) * across * across
				return across * half, high(u) + math.abs(across) * half * 0.13 + wave, 2 + 46 * u
			end,
		}):Paint(function(x, _, z)
			local side = math.abs(x)
			local vein = math.abs((z - side * 0.8) % 9.2 - 4.6) -- ribs run out and forward
			return if side < 0.9 or (vein < 0.55 and side > 1) then LIME else GREEN
		end)
		big:Add(
			Shape.tube(
				{ { 0, -3.4, -7 }, { 0, -0.8, 0 }, { 0, 3.4, 8 }, { 0, 5, 18 }, { 0, 5.2, 30 } },
				function(t)
					return 1.9 * (1 - 0.75 * t)
				end,
				{ sides = 6, smooth = 1, colour = LIME }
			)
		)
		return make.Craft.toon(big, { unit = 26, line = 0.5, strokes = 0, shine = false, shade = 0.26 })
	end,

	-- The roots at its foot. 118 across, 34 tall.
	["toon/roots"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local roots = Shape.lathe(
				{ { 0, 30 }, { 24, 30 }, { 27, 14 }, { 36, 2 }, { 38, -2 }, { 0, -2 } },
				{
					sides = 9,
					colour = DEEP,
				}
			)
			for i = 0, 6 do
				local a = i / 7 * 2 * math.pi + 0.35
				local c, s, long = math.cos(a), math.sin(a), 48 + 9 * (i % 2)
				roots:Add(Shape.tube({
					{ c * 16, 27, s * 16 },
					{ c * 29, 17, s * 29 },
					{ c * 38 - s * 5, 4, s * 38 + c * 5 },
					{ c * long + s * 3, -0.5, s * long - c * 3 },
				}, function(t)
					return 9 - 6 * t
				end, { sides = 5, smooth = 1, colour = if i % 2 == 0 then GREEN else DEEP }))
			end
			return make.Craft.toon(roots, { unit = 34, line = 0.7, strokes = 0, shine = false, shade = 0.28 })
		end,
	},

	-- Grandpa Bean, 58 tall: the oldest knot of all, with a moustache of leaves. Front +z, his chin at 0.
	["toon/grandpa"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = Shape.ball(Vector3.new(63, 57, 57), 3, 2.4):Paint(GREEN):Move(0, 27, 0)
			head:Split(function(x, y, z)
				return if z < 0
					then -9
					else 22 + 2 * math.sin(x * 0.4) - math.sqrt(x * x * 0.6 + (y - 24) ^ 2 * 1.3)
			end, LIME)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				-- A leaf for a brow and three for half a moustache.
				face:Add(
					leaf(Shape, 17, 8, 0xF4FBE8, 0xCFE8B8):Turn(90, 0, side * 106):Turn(8, side * 30, 0),
					side * 16.5,
					43,
					23
				)
				for k = 0, 2 do
					face:Add(
						leaf(Shape, 33 - 5 * k, 11, 0xFFFFFF, 0xCFE8B8, 3)
							:Move(0, 0, 13 - 2 * k)
							:Turn(90, 0, side * (100 - 24 * k))
							:Turn(0, side * 13, 0),
						side * 2,
						17 - k * 1.6,
						34.5 - k * 0.8
					)
				end
			end
			face:Add(Shape.ball(Vector3.new(14, 12, 12), 2):Paint(0xFF8A5B), 0, 22, 33)
			-- A sprout for hair.
			for i = -1, 1 do
				face:Add(
					leaf(Shape, 26, 12, if i == 0 then LIME else DEEP, GREEN, 2)
						:Move(0, 0, 11)
						:Turn(-66, 0, 0)
						:Turn(0, 0, i * 42),
					i * 2,
					52,
					0
				)
			end
			head:Add(face)
			return make.Craft.toon(head, {
				unit = 34,
				line = 0.8,
				strokes = 0,
				shine = false,
				shade = 0.28,
				face = {
					y = 31,
					size = 13.5,
					apart = 0.84,
					mouth = false,
					lid = 0.36,
					iris = 0x2F7F9E,
					cheeks = Ink.CHEEK,
					skin = 0x9BE25C,
					cute = true,
					cell = 1.6,
					sides = 11,
				},
			})
		end,
	},
}
