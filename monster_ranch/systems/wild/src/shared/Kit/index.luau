--[[
	Wild, recipes: somebody under a blanket (NUMBERS.md 21.4). The form is shared/Lump.

	  wild/mark_leaf, mark_pin, mark_berry    what says that it is wild, in the fur of its head
	  wild/blanket    cloud wool over a body, a cord tied round it
	  wild/foot       one of the feet that look out: nearly white, it takes the colour of its family. The sole is +z, the heel stands on the origin
	  wild/knot       a knot of the cord, front +z
	  wild/leaf       a leaf over somebody who sleeps, 1 = as tall as whoever lies there. Nearly white: it takes the green of its land
	  wild/peep       the two eyes that look out of that leaf, in the same place
]]

local Lump = require(script.Parent.Parent.Lump)

local TAU = 2 * math.pi
local WOOL, PATCH, SHADE, CORD = 0xF6F4FF, 0xBFD4FF, 0xDCD6F6, 0xFFB92E

-- The leaf: a = angle, 0 = its tip; s = 0 in the middle, 1 at the rim. Higher over the back of whoever lies there.
local function leaf(a: number, s: number): (number, number, number)
	local tip = math.max(0, math.cos(a)) ^ 5
	local stem = math.max(0, -math.cos(a)) ^ 9
	local rim = 0.6 + 0.26 * tip + 0.06 * stem + 0.018 * math.cos(11 * a)
	local x, z = math.sin(a) * rim * s, math.cos(a) * rim * 1.12 * s
	local y = 0.6 * (1 - s ^ 2.6) - 0.05
	y -= 0.05 * math.exp(-(x / 0.07) ^ 2) * (1 - s) -- the fold along its middle
	y += 0.03 * math.sin(3 * a + 1) * s * (1 - s) * 4
	return x, y, z
end

return {
	["wild/leaf"] = function(make)
		local Shape = make.Shape
		local whole = Shape.sheet(1, 1, {
			cells = { 28, 8 },
			soft = 180,
			colour = 0xFFFFFF,
			at = function(u, v)
				return leaf(-u * TAU, 1 - v * 0.999)
			end,
		})
		local function vein(points, thick: number)
			local way = {}
			for n, p in points do
				local x, y, z = leaf(p[1], p[2])
				way[n] = { x, y + 0.008, z }
			end
			whole:Add(Shape.tube(way, thick, { sides = 4, smooth = 2, soft = 180, colour = 0xD9E8C4 }))
		end
		vein({ { math.pi, 0.96 }, { math.pi, 0.5 }, { 0, 0.02 }, { 0, 0.5 }, { 0, 0.95 } }, 0.022)
		for side = -1, 1, 2 do
			for n, a in { 0.5, 1.15, 1.85, 2.5 } do
				vein(
					{ { side * a * 0.6, 0.12 }, { side * a * 0.9, 0.5 }, { side * a, 0.86 } },
					0.016 - 0.001 * n
				)
			end
		end
		-- The stem stands up behind, a little crooked.
		local x, y, z = leaf(math.pi, 0.94)
		whole:Add(Shape.tube({
			{ x, y, z },
			{ x + 0.02, y + 0.08, z - 0.12 },
			{ x + 0.07, y + 0.24, z - 0.17 },
			{ x + 0.05, y + 0.36, z - 0.11 },
		}, 0.034, { sides = 6, smooth = 2, soft = 180, colour = 0xC8D6A8 }))
		return { make.Craft.piece(whole, "SmoothPlastic") }
	end,

	-- The mark of whoever is wild (client/Mark): 1 = as wide as its head, 0,0,0 = where it is stuck into the fur, y up, one mesh each.
	["wild/mark_leaf"] = function(make)
		local Shape = make.Shape
		local function blade(more: number, thick: number, colour: number)
			return Shape.sheet(1, 1, {
				cells = { 8, 12 },
				soft = 180,
				thick = thick,
				colour = colour,
				at = function(u, v)
					local t = v * (1 + more * 0.6) - more * 0.3
					local wide = 0.23 * math.sin(math.pi * math.clamp(v, 0.02, 0.985) ^ 0.8) ^ 0.8
						+ more * 0.22
					local side = u * 2 - 1
					-- It leans back a little, its rims stand up, its tip curls forward.
					local z = 0.2 * t - 0.3 * t * t + 0.07 * side * side - thick * 0.5
					return side * wide, 0.13 + 0.66 * t, z
				end,
			})
		end
		-- The dark one is larger and thinner: a line around the leaf from both sides.
		local whole = blade(0.14, 0.03, 0x24402A)
		whole:Add(blade(0, 0.075, 0x62D94E), 0, 0, 0)
		local rib = {}
		for i = 0, 5 do
			local t = i / 5 * 0.86
			rib[i + 1] = { 0, 0.13 + 0.66 * t, 0.2 * t - 0.3 * t * t }
		end
		whole:Add(Shape.tube(rib, 0.05, { sides = 6, smooth = 1, soft = 180, colour = 0xC9F29B }), 0, 0, 0)
		whole:Add(
			Shape.tube(
				{ { 0, -0.1, 0 }, { 0.01, 0.04, 0.02 }, { 0, 0.18, 0.02 } },
				0.045,
				{ sides = 6, smooth = 2, soft = 180, colour = 0x7A4A2E }
			),
			0,
			0,
			0
		)
		return { make.Craft.piece(whole, "SmoothPlastic") }
	end,

	-- A large safety pin: bent in one piece from the clasp down, once around at the foot, and up again into the clasp.
	["wild/mark_pin"] = function(make)
		local Shape = make.Shape
		local way = { { -0.17, 0.8, 0 }, { -0.19, 0.5, 0 }, { -0.17, 0.2, 0 } }
		for i = 0, 6 do
			local a = math.pi + i / 6 * 2 * math.pi
			table.insert(way, { -0.05 + 0.12 * math.cos(a), 0.06 + 0.12 * math.sin(a), 0.03 * (i / 3 - 1) })
		end
		table.insert(way, { 0.1, 0.14, 0 })
		table.insert(way, { 0.2, 0.42, 0 })
		table.insert(way, { 0.17, 0.8, 0 })
		local function wire(thick: number, colour: number)
			return Shape.tube(way, thick, { sides = 7, smooth = 2, soft = 180, colour = colour })
		end
		local whole = wire(0.062, 0xFFD21F)
		local clasp = Shape.ball(Vector3.new(0.5, 0.27, 0.19), 2):Paint(0xFFB81F):Soft(180)
		whole:Add(clasp, 0, 0.82, 0)
		-- The line around it from before and behind: the same, larger and flat.
		local line = wire(0.1, 0x4A2A12)
		line:Add(Shape.ball(Vector3.new(0.6, 0.37, 0.12), 2):Paint(0x4A2A12):Soft(180), 0, 0.82, 0)
		for i = 1, #line.z do
			line.z[i] *= 0.3
		end
		whole:Add(line, 0, 0, 0)
		whole:Move(0, 0.08, 0)
		return { make.Craft.piece(whole, "SmoothPlastic", { tile = false }) }
	end,

	-- A red berry on its stalk with two leaves.
	["wild/mark_berry"] = function(make)
		local Shape = make.Shape
		local whole = Shape.ball(Vector3.new(0.54, 0.52, 0.5), 3):Paint(0xF5283C):Soft(180):Move(0, 0.36, 0)
		whole:Add(Shape.ball(Vector3.new(0.65, 0.63, 0.07), 3):Paint(0x4A1026):Soft(180), 0, 0.36, 0)
		local stalk = { { 0, -0.1, 0 }, { -0.01, 0.06, 0 }, { 0, 0.16, 0 } }
		whole:Add(Shape.tube(stalk, 0.05, { sides = 6, smooth = 2, soft = 180, colour = 0x3F7A33 }), 0, 0, 0)
		for side = -1, 1, 2 do
			whole:Add(
				Shape.ball(Vector3.new(0.13, 0.16, 0.06), 2):Paint(0xFFFFFF):Soft(180),
				-0.1,
				0.46,
				side * 0.225
			)
			local function blade(wide: number, long: number, thick: number, colour: number)
				local one = Shape.ball(Vector3.new(wide, long, thick), 2):Paint(colour):Soft(180)
				one:Turn(0, 0, -side * 55)
				whole:Add(one, side * 0.17, 0.7, 0)
			end
			blade(0.2, 0.42, 0.13, 0x5FDD4A)
			blade(0.28, 0.5, 0.06, 0x24402A)
		end
		return { make.Craft.piece(whole, "SmoothPlastic", { tile = false }) }
	end,

	-- Two holes in it, and somebody looks out of them. A piece of its own, for the leaf takes the colour of its land and white has to stay white.
	["wild/peep"] = function(make)
		local Shape = make.Shape
		local eyes
		for side = -1, 1, 2 do
			local x, y, z = leaf(side * 0.5, 0.66)
			local function ball(
				size: Vector3,
				fine: number,
				colour: number,
				dx: number,
				dy: number,
				dz: number
			)
				local one = Shape.ball(size, fine):Paint(colour):Soft(180)
				if eyes then
					eyes:Add(one, x + dx, y + dy, z + dz)
				else
					eyes = one:Move(x + dx, y + dy, z + dz)
				end
			end
			ball(Vector3.new(0.25, 0.3, 0.14), 2, 0xFFFFFF, 0, 0.03, 0)
			ball(Vector3.new(0.17, 0.22, 0.1), 2, 0x1E1830, -side * 0.015, 0.027, 0.05)
			ball(Vector3.new(0.065, 0.075, 0.03), 1, 0xFFFFFF, -0.035, 0.08, 0.1)
		end
		return { make.Craft.piece(eyes, "SmoothPlastic") }
	end,

	["wild/blanket"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local sides, rows = 34, 11
		local wool = Shape.sheet(1, 1, {
			cells = { sides, rows },
			soft = 180,
			colour = WOOL,
			at = function(u, v)
				return Lump.skin(-u * TAU, v * Lump.HIGH * 0.999)
			end,
		})
		-- Mended twice, by somebody who had other wool at hand.
		wool:Paint(PATCH, function(x, y, z)
			return (x - 2.1) ^ 2 + (y - 2.9) ^ 2 + (z + 1) ^ 2 < 1.5
		end)
		wool:Paint(SHADE, function(x, y, z)
			return (x + 2.6) ^ 2 + (y - 1.6) ^ 2 + (z - 2.2) ^ 2 < 1.1 or y < 0.3
		end)
		local pieces = Craft.fluff(wool, { unit = 5, puffs = 95, length = 0.1, seed = 3 })
		local ring = {}
		for n = 0, 29 do
			local a = n / 30 * TAU
			local x, y, z = Lump.skin(a, Lump.CORD)
			table.insert(ring, { x + math.sin(a) * 0.14, y, z + math.cos(a) * 0.14 })
		end
		local cord =
			Shape.tube(ring, 0.17, { sides = 6, smooth = 1, closed = true, soft = 180, colour = CORD })
		table.insert(pieces, Craft.piece(cord, "Snow", { tile = false }))
		return pieces
	end,

	["wild/foot"] = function(make)
		local Shape = make.Shape
		local foot = Shape.ball(Vector3.new(1.5, 1.75, 1.3), 4, 2.4):Paint(0xFFFFFF)
		for toe = -1, 1 do
			foot:Add(
				Shape.ball(Vector3.new(0.56, 0.6, 0.7), 2):Paint(0xFFFFFF),
				toe * 0.44,
				0.78 - math.abs(toe) * 0.12,
				0.16
			)
			foot:Add(
				Shape.ball(Vector3.new(0.3, 0.32, 0.16), 1):Paint(0x7F6A78),
				toe * 0.42,
				0.62 - math.abs(toe) * 0.12,
				0.56
			)
		end
		foot:Add(Shape.ball(Vector3.new(0.78, 0.66, 0.22), 2):Paint(0x7F6A78), 0, -0.14, 0.58)
		foot:Move(0, 0.8, 0)
		return { make.Craft.piece(foot:Soft(180), "SmoothPlastic") }
	end,

	["wild/knot"] = function(make)
		local Shape = make.Shape
		local knot = Shape.ball(Vector3.new(0.52, 0.56, 0.44), 3):Paint(CORD)
		for side = -1, 1, 2 do
			knot:Add(
				Shape.tube({
					{ 0, 0, 0.05 },
					{ side * 0.3, 0.3, 0.12 },
					{ side * 0.62, 0.16, 0.08 },
					{ side * 0.34, -0.06, 0.1 },
					{ 0, 0, 0.08 },
				}, 0.085, { sides = 5, smooth = 2, soft = 180, colour = 0xFFD66B }),
				0,
				0,
				0
			)
			knot:Add(
				Shape.tube(
					{ { 0, 0, 0.05 }, { side * 0.14, -0.3, 0.12 }, { side * 0.26, -0.56, 0.06 } },
					0.08,
					{ sides = 5, smooth = 1, soft = 180, colour = 0xFFD66B }
				),
				0,
				0,
				0
			)
		end
		return { make.Craft.piece(knot, "Snow", { tile = false }) }
	end,
}
