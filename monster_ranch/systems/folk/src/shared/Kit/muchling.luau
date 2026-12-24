--[[
	The Muchlings of Baron Most: round little people in coats that were made for somebody larger, each with something from a kitchen on the head.
	All folk are built like the Baron (systems/story, Kit/most): a pear in a coat, a large head, white gloves, short legs. Front +z.

	  folk/<id>          the body (Nib; of the others plush/folk_tuck, jelly/folk_drip: the word of their land); origin = the hips
	  folk/<id>_head     origin = the neck
	  folk/<id>_arm      along -y; origin = the shoulder
	  folk/<id>_foot     origin = the ankle
	  folk/sack          what he carries, larger than himself; origin = the ground under it, the knot on top
	  folk/sack_ears     two ears that look out of it; origin = the knot
	  folk/knot_1 .. 3   thread, rope, chain around the neck of the sack; origin = the knot
	  folk/sack_flat     an empty one on the washing line; origin = the peg, hangs down
]]
local TAU = math.pi * 2
local MUSTARD, CREAM, NIGHT, STEEL = 0xFFC52E, 0xFFF6E0, 0x33204A, 0xCFE4F5

local function dress(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

-- The face looks for the skin of the bare head: around the drawn one lies the shell of the ink line, turned inside out, and an
-- eye that is set on that looks to the side.
local function face(make: any, head: any, unit: number, line: number, options: any): any
	local bare = head:Clone()
	local pieces = dress(make, head, unit, line)
	local shape = pieces[1].shape
	shape.Front = function(_, x: number, y: number)
		return bare:Front(x, y)
	end
	make.Craft.Faces.put(shape, options)
	shape.Front = nil
	return pieces
end

-- What they wear on the head.
local Hats = {}

function Hats.thimble(Shape: any): any
	local hat = Shape.lathe({
		{ 0, 1.5 },
		{ 0.5, 1.46 },
		{ 0.72, 1.2 },
		{ 0.9, 0.2 },
		{ 1.08, 0.12 },
		{ 1.08, -0.06 },
		{ 0, -0.04 },
	}, { sides = 14, smooth = 1, colour = STEEL })
	-- Dimples all around, as dark squares: painted, not cut.
	hat:Split(function(x, y, z)
		local a = math.atan2(z, x) * 7 / TAU
		local row = (y - 0.3) / 0.27
		if row < 0 or row > 3 then
			return -1
		end
		local u, v = (a + math.floor(row) * 0.5) % 1 - 0.5, row % 1 - 0.5
		return 0.3 - math.abs(u) - math.abs(v)
	end, 0x8FAFCB)
	return hat
end

-- What holds tea warm. It is a hat now.
function Hats.cosy(Shape: any): any
	local hat = Shape.lathe({
		{ 0, 1.5 },
		{ 0.55, 1.4 },
		{ 0.98, 0.95 },
		{ 1.16, 0.25 },
		{ 1.2, -0.05 },
		{ 1.1, -0.2 },
		{ 0, -0.15 },
	}, {
		sides = 14,
		smooth = 1,
		colour = 0xFF8FB4,
		wave = function(a)
			return 1 + 0.045 * math.cos(a * 7) -- ribs of knitting
		end,
	})
	hat:Split(function(_, y)
		return 0.17 - math.abs(y - 0.62)
	end, CREAM)
	hat:Split(function(_, y)
		return 0.08 - y
	end, 0x6CCFC6)
	hat:Add(
		Shape.puff({ { 0, 0, 0, 0.34 }, { 0.2, 0.08, 0, 0.24 }, { -0.18, 0.06, 0.1, 0.24 } }, { detail = 1 })
			:Paint(CREAM),
		0,
		1.66,
		0
	)
	return hat
end

-- A sieve, the wrong way up: rain is no problem, he says.
function Hats.sieve(Shape: any): any
	local hat = Shape.lathe({
		{ 0, 1.05 },
		{ 0.6, 0.95 },
		{ 1.0, 0.5 },
		{ 1.16, 0.05 },
		{ 1.34, 0.02 },
		{ 1.34, -0.12 },
		{ 0, -0.1 },
	}, {
		sides = 14,
		smooth = 1,
		colour = 0xFFE27A,
	})
	for ring = 0, 1 do
		for index = 0, 4 do
			local a = (index + ring * 0.5) / 5 * TAU
			local r = 0.99 - ring * 0.32
			hat:Add(
				Shape.ball(Vector3.new(0.17, 0.17, 0.17), 1):Paint(0x9C6A1E),
				math.sin(a) * r,
				0.4 + ring * 0.42,
				math.cos(a) * r
			)
		end
	end
	for side = -1, 1, 2 do
		hat:Add(
			Shape.tube(
				{ { side * 1.25, 0, -0.35 }, { side * 1.75, 0.04, 0 }, { side * 1.25, 0, 0.35 } },
				0.1,
				{
					sides = 5,
					smooth = 1,
					colour = 0xFFE27A,
				}
			)
		)
	end
	return hat
end

-- id = { land, coat, second, skin, hair, iris, hat, tilt }
local WHO = {
	nib = {
		coat = 0x7A3FD0,
		second = 0x5B2AA8,
		skin = 0xF2A97C,
		hair = 0xE8702A,
		iris = 0x2FA8E0,
		hat = "thimble",
		tilt = 11,
	},
	tuck = {
		land = "plush",
		coat = 0x3FA9C9,
		second = 0x2A7FA0,
		skin = 0xE8B08E,
		hair = 0x8A5BC2,
		iris = 0x5FAE48,
		hat = "cosy",
		tilt = -8,
	},
	drip = {
		land = "jelly",
		coat = 0xE8566E,
		second = 0xB83A58,
		skin = 0xF6BE8C,
		hair = 0x2F8F86,
		iris = 0x9A5BE0,
		hat = "sieve",
		tilt = 9,
	},
}

local kit = {}

for id, who in WHO :: any do
	local name = if who.land then who.land .. "/folk_" .. id else "folk/" .. id
	kit[name] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, 1.95 },
			{ 0.5, 1.85 },
			{ 0.78, 1.4 },
			{ 1.14, 0.55 },
			{ 1.4, -0.12 },
			{ 1.26, -0.3 },
			{ 0, -0.2 },
		}, {
			sides = 14,
			smooth = 1,
			colour = who.coat,
			wave = function(a)
				return 1 + 0.035 * math.sin(a * 7)
			end,
		})
		body:Split(function(x, y, z)
			return if z > 0.1 then 0.42 - math.abs(x) - 0.14 * (1.8 - y) else -1
		end, CREAM)
		body:Split(function(_, y)
			return if y < 0.08 then 0.3 else -1
		end, MUSTARD)
		for index = 0, 1 do
			local y = 0.5 + index * 0.55
			body:Add(Shape.ball(Vector3.new(0.27, 0.27, 0.16), 1):Paint(MUSTARD), 0.02, y, body:Front(0, y))
		end
		-- A patch: his coat was somebody else's before.
		body:Add(
			Shape.box(Vector3.new(0.5, 0.46, 0.08), { colour = 0x4FC3C9 }):Turn(-20, 38, 12),
			0.8,
			0.42,
			0.74
		)
		-- A scarf, knotted at the side.
		body:Add(
			Shape.tube({ { -0.7, 0, 0 }, { 0, -0.1, 0.72 }, { 0.7, 0, 0 }, { 0, 0.08, -0.66 } }, 0.24, {
				sides = 6,
				smooth = 2,
				closed = true,
				colour = MUSTARD,
			}),
			0,
			1.72,
			0
		)
		for index, turn in { 14, -16 } do
			body:Add(
				Shape.slab(Shape.Outline.leaf(1.05 - index * 0.12, 0.42, 2), 0.14, { colour = MUSTARD })
					:Turn(0, 0, 180 + turn),
				-0.62,
				1.66,
				0.5
			)
		end
		return dress(make, body, 2.4, 0.075)
	end

	kit[name .. "_head"] = function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(2.3, 2.05, 2.1), 3):Paint(who.skin):Move(0, 0.95, 0)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.ball(Vector3.new(0.34, 0.62, 0.5), 1):Paint(who.skin):Turn(0, 0, -side * 16),
				side * 1.16,
				0.92,
				-0.05
			)
			-- Hair like two brushes under the hat.
			head:Add(
				Shape.puff({
					{ 0, 0, 0, 0.36 },
					{ side * 0.3, 0.12, 0.05, 0.27 },
					{ side * 0.18, -0.26, 0, 0.25 },
				}, { detail = 1 }):Paint(who.hair),
				side * 0.98,
				1.42,
				-0.18
			)
		end
		head:Add(Shape.ball(Vector3.new(0.62, 0.56, 0.6), 1):Paint(0xFF8A6E), 0, 0.84, 1.08)
		head:Add(Hats[who.hat](Shape):Turn(-7, 0, who.tilt), -0.1, 1.66, -0.08)
		return face(make, head, 2.2, 0.075, {
			y = 1.2,
			size = 0.7,
			apart = 0.6,
			sides = 10,
			iris = who.iris,
			angle = 0,
			lid = 0.06,
			brow = 8,
			hair = who.hair,
			thick = 0.16,
			cheeks = 0xFF8F86,
			skin = who.skin,
		})
	end

	kit[name .. "_arm"] = function(make)
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0.05, 0 }, { 0.08, -0.55, 0.05 }, { 0, -1.05, 0.2 } }, function(share)
			return 0.32 + share * 0.08 -- sleeves that are too wide at the end
		end, { sides = 8, smooth = 2, colour = who.coat })
		arm:Split(function(_, y)
			return -0.82 - y
		end, who.second)
		arm:Add(
			Shape.puff({
				{ 0, 0, 0, 0.33 },
				{ 0.22, -0.2, 0.08, 0.17 },
				{ 0, -0.3, 0.1, 0.18 },
				{ -0.21, -0.2, 0.08, 0.17 },
				{ 0.27, 0.08, 0.18, 0.15 },
			}, { detail = 1 }):Paint(CREAM),
			0,
			-1.32,
			0.26
		)
		return dress(make, arm, 1.5, 0.065)
	end

	kit[name .. "_foot"] = function(make)
		local Shape = make.Shape
		local foot = Shape.tube({ { 0, 0.5, 0 }, { 0, 0, 0 } }, 0.24, { sides = 6, colour = who.second })
		foot:Add(Shape.ball(Vector3.new(0.78, 0.56, 1.3), 2, 2.3):Paint(NIGHT), 0, -0.12, 0.26)
		foot:Add(Shape.box(Vector3.new(0.8, 0.12, 1.24), { colour = CREAM }), 0, -0.36, 0.26)
		return dress(make, foot, 1.4, 0.06)
	end
end

-- ─── What he carries ─────────────────────────────────────────────────────────────────

local CLOTH, SEAM = 0xD9B27A, 0xB98A4E

kit["folk/sack"] = function(make)
	local Shape = make.Shape
	local sack = Shape.lathe({
		{ 0, 4.1 },
		{ 0.42, 4.0 },
		{ 0.5, 3.75 },
		{ 1.5, 3.15 },
		{ 2.15, 1.9 },
		{ 2.0, 0.6 },
		{ 1.3, 0 },
		{ 0, -0.12 },
	}, {
		sides = 16,
		smooth = 1,
		colour = CLOTH,
		wave = function(a)
			return 1 + 0.05 * math.sin(a * 3 + 0.6) + 0.025 * math.sin(a * 8)
		end,
	})
	sack:Split(function(x, y)
		if y > 3.13 or y < 0.61 then
			return -1
		end
		return 0.13 - math.abs(x * 0.9 + 0.31 * math.sin(y * 1.3 + 0.37))
	end, SEAM)
	-- Two patches, and a mouth of cloth that stands out over the knot.
	for _, patch in { { -1.15, 1.7, 1.45, -34, 0x4FC3C9 }, { 1.35, 2.2, 1.1, 48, 0xFF7E9D } } do
		sack:Add(
			Shape.box(Vector3.new(0.95, 0.88, 0.1), { colour = patch[5] }):Turn(-8, patch[4], 9),
			patch[1],
			patch[2],
			patch[3]
		)
	end
	sack:Add(
		Shape.lathe({ { 0.36, 0 }, { 0.95, 0.75 }, { 0.8, 0.8 }, { 0.2, 0.15 }, { 0, 0.12 } }, {
			sides = 14,
			smooth = 1,
			colour = CLOTH,
			wave = function(a)
				return 1 + 0.16 * math.sin(a * 5)
			end,
		}),
		0,
		3.85,
		0
	)
	return dress(make, sack, 4, 0.1)
end

kit["folk/sack_ears"] = function(make)
	local Shape = make.Shape
	local ears = Shape.new()
	for _, side in { -1, 1 } do
		local ear = Shape.slab(Shape.Outline.leaf(1.5, 0.9, 3), 0.26, { colour = 0xFFFFFF })
		ear:Add(Shape.slab(Shape.Outline.leaf(1.0, 0.5, 3), 0.1, { colour = 0xFFB3C7 }), 0, 0.18, 0.13)
		ears:Add(ear:Turn(0, 0, -side * 17), side * 0.36, 0.3, 0.05)
	end
	return dress(make, ears, 2, 0.07)
end

local function loop(Shape: any, r: number, thick: number, colour: number, sides: number, round: number?): any
	local points = {}
	local count = round or 9
	for index = 1, count do
		local a = index / count * TAU
		points[index] = { math.cos(a) * r, 0, math.sin(a) * r }
	end
	return Shape.tube(points, thick, { sides = sides, smooth = 1, closed = true, colour = colour })
end

kit["folk/knot_1"] = function(make)
	local Shape = make.Shape
	local knot = loop(Shape, 0.56, 0.09, 0xFF5D8F, 5)
	for _, side in { -1, 1 } do
		knot:Add(
			Shape.tube({
				{ 0, 0, 0 },
				{ side * 0.7, 0.45, 0.12 },
				{ side * 0.85, -0.05, 0.1 },
				{ side * 0.1, -0.04, 0 },
			}, 0.08, { sides = 5, smooth = 2, colour = 0xFF5D8F }),
			0,
			0,
			0.62
		)
	end
	return dress(make, knot, 1.4, 0.05)
end

kit["folk/knot_2"] = function(make)
	local Shape = make.Shape
	local knot = Shape.new()
	for row = 0, 2 do
		knot:Add(loop(Shape, 0.6, 0.15, if row == 1 then 0xE2C08A else 0xC99B5B, 6), 0, row * 0.24 - 0.24, 0)
	end
	knot:Add(Shape.ball(Vector3.new(0.6, 0.55, 0.5), 2):Paint(0xC99B5B), 0, 0, 0.72)
	for _, side in { -1, 1 } do
		knot:Add(Shape.tube({ { 0, 0, 0.7 }, { side * 0.4, -0.5, 0.95 }, { side * 0.5, -1.1, 1.15 } }, 0.14, {
			sides = 6,
			smooth = 1,
			colour = 0xE2C08A,
		}))
	end
	return dress(make, knot, 1.8, 0.06)
end

kit["folk/knot_3"] = function(make)
	local Shape = make.Shape
	local chain = Shape.new()
	for index = 1, 9 do
		local a = index / 9 * TAU
		local link = loop(Shape, 0.27, 0.085, 0x9FB2CC, 4, 6):Scale(1.25, 1, 0.8)
		chain:Add(
			link:Turn(if index % 2 == 0 then 90 else 8, 0, 0):Turn(0, 90 - math.deg(a), 0),
			math.cos(a) * 0.72,
			0,
			math.sin(a) * 0.72
		)
	end
	chain:Add(Shape.ball(Vector3.new(0.85, 0.8, 0.4), 2, 3):Paint(0x6E86A8), 0, -0.32, 0.95)
	chain:Add(Shape.ball(Vector3.new(0.2, 0.3, 0.1), 1):Paint(NIGHT), 0, -0.34, 1.16)
	return dress(make, chain, 1.8, 0.055)
end

kit["folk/sack_flat"] = function(make)
	local Shape = make.Shape
	local cloth = Shape.lathe({ { 0.5, 0 }, { 0.62, -0.5 }, { 1.0, -1.3 }, { 0.9, -2.2 }, { 0, -2.35 } }, {
		sides = 10,
		smooth = 1,
		colour = CLOTH,
	}):Scale(1, 1, 0.22)
	cloth:Add(Shape.box(Vector3.new(0.5, 0.46, 0.08), { colour = 0x4FC3C9 }):Turn(0, 0, 10), -0.3, -1.4, 0.2)
	cloth:Add(Shape.box(Vector3.new(0.16, 0.55, 0.3), { colour = 0xF0C68A }), 0, 0.02, 0)
	return dress(make, cloth, 2, 0.065)
end

return kit
