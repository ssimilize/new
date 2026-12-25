-- Her belly beside the zip in Plush Hills, two halves: quilted, highest at the zip and falling away from it to the ground, so that the teeth
-- stand on top and one finds them from the feet and from the hem. 130 long along x; "in" goes to -z, "out" to +z; ground at 0, scale 0.75.

local HALF, WIDE = 65, 94 -- studs along the zip to each side; from the zip to where the cloth goes into the ground
local HIGH, CREST = 21, 13 -- how high it is, and how far from the zip
local SEAM = 2 -- half of a seam, 3 studs wide in the world
-- Two cloths, printed along the grid, so that no edge costs a triangle: a mattress with blue stripes, and a check in pink.
local FIRST, STRIPE = 0xFFEBD6, 0x9CCBEA
local SECOND, CHECK = 0xFFD3DA, 0xF7AFC2
local ROSE, THREAD, LINING = 0xF29DB6, 0xFFFBF2, 0xE8628A
local TAPE, GOLD, BRIGHT = 0x3A3178, 0xFFC83D, 0xFFE37A
local EVERY = 9.4 -- studs from tooth to tooth

-- Lines that end at both sides of each seam: a quilt square has its own pillow.
local function lines(from: number, to: number, seams: { number }, steps: number): { number }
	local list, at = { from }, from
	for i = 1, #seams + 1 do
		local stop = if seams[i] then seams[i] - SEAM else to
		for k = 1, steps do
			table.insert(list, at + (stop - at) * k / steps)
		end
		if seams[i] then
			at = seams[i] + SEAM
			table.insert(list, seams[i])
			table.insert(list, at)
		end
	end
	return list
end

local ACROSS = { 0 } -- the seams along z, and the one along x
local ALONG = { 16, 56 }

local function near(value: number, seams: { number }): number
	local least = math.huge
	for _, seam in seams do
		least = math.min(least, math.abs(value - seam))
	end
	return least
end

local function height(x: number, z: number): number
	local round = math.max(0, 1 - (math.abs(x) / HALF) ^ 5) ^ 0.55
	local body
	if z < CREST then
		body = 0.8 + 0.2 * math.sin(z / CREST * math.pi / 2)
	else
		local u = (z - CREST) / (WIDE - CREST)
		body = math.cos(u * math.pi / 2) ^ 0.85
	end
	local dip = math.min(near(x, ACROSS), near(z, ALONG))
	local puff = 1 - math.exp(-(dip / 7) ^ 1.4)
	return -2 + (HIGH + 2) * body * round * (0.86 + 0.14 * puff)
end

local function half(make, side: number, badge: (any) -> any): any
	local Shape = make.Shape
	local out = Shape.new()
	local xs, zs = lines(-HALF, HALF, ACROSS, 7), lines(0, WIDE, ALONG, 4)
	local rows = {}
	for i, x in xs do
		rows[i] = {}
		for k, z in zs do
			rows[i][k] = out:Vertex(x, height(x, z), z * side)
		end
	end
	local function quad(a, b, c, d, colour)
		if side > 0 then
			out:Quad(a, d, c, b, colour, -1, 0)
		else
			out:Quad(a, b, c, d, colour, -1, 0)
		end
	end
	for i = 1, #xs - 1 do
		for k = 1, #zs - 1 do
			local x, z = (xs[i] + xs[i + 1]) / 2, (zs[k] + zs[k + 1]) / 2
			local seam = near(x, ACROSS) < SEAM or math.abs(z - ALONG[2]) < SEAM
			local square = (if x > 0 then 1 else 0)
				+ (if z > ALONG[2] then 1 else 0)
				+ (if side > 0 then 1 else 0)
			local colour = if z < ALONG[1]
				then TAPE
				elseif seam or math.abs(z - ALONG[1]) < SEAM then ROSE
				elseif square % 2 == 0 then (if i % 2 == 0 then FIRST else STRIPE)
				else (if (i + k) % 2 == 0 then SECOND else CHECK)
			quad(rows[i][k], rows[i + 1][k], rows[i + 1][k + 1], rows[i][k + 1], colour)
		end
	end
	-- Down into the slit: what she is lined with.
	for i = 1, #xs - 1 do
		local a, b = out:Vertex(xs[i], -4, 0), out:Vertex(xs[i + 1], -4, 0)
		if side > 0 then
			out:Quad(rows[i][1], rows[i + 1][1], b, a, LINING, -1, 0)
		else
			out:Quad(rows[i][1], a, b, rows[i + 1][1], LINING, -1, 0)
		end
	end
	out:Soft(60)
	out:Shade({ top = 0.1, bottom = 0.05, hollow = 0.4, contact = 0.16, edge = 0.04, fall = 0.05, warm = 0.4 })

	local sewn = Shape.new()
	-- A stitch lies along the cloth between two points of it.
	local function stitch(x0: number, z0: number, x1: number, z1: number)
		local y0, y1 = height(x0, z0), height(x1, z1)
		if math.min(y0, y1) < 0.6 then
			return
		end
		local flat = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
		sewn:Add(
			Shape.box(Vector3.new(1.5, 1.1, math.sqrt(flat ^ 2 + (y1 - y0) ^ 2)), { colour = THREAD })
				:Turn(
					-math.deg(math.atan2(y1 - y0, flat)),
					math.deg(math.atan2(x1 - x0, (z1 - z0) * side)),
					0
				)
				:Minor(),
			(x0 + x1) / 2,
			(y0 + y1) / 2 + 0.35,
			(z0 + z1) / 2 * side
		)
	end
	for z = ALONG[1] + 5, WIDE - 4, 8.4 do
		stitch(0, z, 0, z + 4.6)
	end
	for x = -HALF + 5, HALF - 8, 8.4 do
		stitch(x, ALONG[2], x + 4.6, ALONG[2])
		stitch(x, ALONG[1], x + 4.6, ALONG[1])
	end
	-- The teeth bite over the edge, half a step apart from those of the other side.
	local shift = if side > 0 then EVERY / 2 else 0
	for i = -6, 6 do
		local x = i * EVERY + shift - 2.4
		local y = height(x, 3)
		if y > 6 then
			local tooth = Shape.box(Vector3.new(5.6, 8, 13), { round = 1, steps = 1, colour = GOLD })
			tooth:Paint(function(_, ty)
				return if ty > 3 then BRIGHT else GOLD
			end)
			sewn:Add(tooth:Turn(-8 * side, 0, 0), x, y + 1.6, 4 * side)
		end
	end
	local spot = badge(Shape)
	local z = (ALONG[1] + ALONG[2]) / 2
	local slope = math.deg(math.atan2(height(33, z - 6) - height(33, z + 6), 12))
	sewn:Add(spot:Turn(-90 + slope * side, 0, 0), 33 * side, height(33, z) + 0.6, z * side)
	return make.Craft.pieces(
		{ make.Craft.piece(out, "Snow", { grain = 2.4 }) },
		{ make.Craft.piece(sewn, "SmoothPlastic") }
	)
end

return {
	["plush/belly_in"] = {
		landmark = true,
		make = function(make)
			return half(make, -1, function(Shape)
				return Shape.slab(Shape.Outline.heart(25, 20), 2, { puff = 2, rings = 1, colour = 0xE8476F })
			end)
		end,
	},
	["plush/belly_out"] = {
		landmark = true,
		make = function(make)
			return half(make, 1, function(Shape)
				local out =
					Shape.slab(Shape.Outline.circle(12, 18), 2, { puff = 1.6, rings = 1, colour = 0x58C7E8 })
				for _, at in { { 3.6, 3.6 }, { -3.6, 3.6 }, { 3.6, -3.6 }, { -3.6, -3.6 } } do
					out:Add(Shape.ball(Vector3.new(3, 3, 2), 1):Paint(0x2B5C8A), at[1], at[2], 2.6)
				end
				return out
			end)
		end,
	},
}
