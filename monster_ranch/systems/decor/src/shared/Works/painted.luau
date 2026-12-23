-- Decor of the Painted Forest: a picture book in thick wet paint. What each does: src/client/Acts/painted.luau.
-- Every body is laid in with few broad strokes in lighter and deeper tones of its own colour (paint); near white on a
-- coloured body looks like a scratch, so the last step of a ladder is only ever mixed in.
local Bits = require(script.Parent.Parent.Bits)

local RED, ORANGE, GOLD, GREEN, BLUE, VIOLET = 0xEE5570, 0xF7933F, 0xFFBC2E, 0x62C46F, 0x3F86EA, 0x9468DE
local ROSE, NIGHT, CREAM, WOOD, SNOW, INK = 0xF2689A, 0x3049AE, 0xFFF1D6, 0xCB8854, 0xFFFFFF, Bits.INK
local ROCK, STEEL, LINEN, CLOUD = 0x7F93D6, 0xCDD8EE, 0xFFEFC4, 0xD9E4FF
local ALL = { RED, ORANGE, GOLD, GREEN, BLUE, VIOLET }

-- What a painter has on the brush for a colour: shadow, middle, light, spark, and two that surprise.
local LADDER = {
	[RED] = { 0xB92A5C, 0xEE5570, 0xFF8B84, 0xFFC2A8, 0xF7933F, 0xC93A8C },
	[ORANGE] = { 0xD8592F, 0xF7933F, 0xFFB65E, 0xFFDFA0, 0xEE5570, 0xFBCB4B },
	[GOLD] = { 0xF08C22, 0xFFBC2E, 0xFFD048, 0xFFF0B0, 0xF7933F, 0xFFA98A },
	[GREEN] = { 0x23876A, 0x62C46F, 0x9ADE6E, 0xDDF59A, 0x2FA9A0, 0xFBDD62 },
	[BLUE] = { 0x2450B8, 0x3F86EA, 0x72B7FF, 0xC4E6FF, 0x6B62E0, 0x4FD0DC },
	[VIOLET] = { 0x5A3AB4, 0x9468DE, 0xBB95F7, 0xE8D3FF, 0xE070C8, 0x5F86F0 },
	[ROSE] = { 0xC2387C, 0xF2689A, 0xFF9DBB, 0xFFD3DC, 0xFF9A6E, 0xB565DC },
	[NIGHT] = { 0x1C2A78, 0x3049AE, 0x4C79DE, 0x9FCBFF, 0x5A3AB4, 0xFBCB4B },
	[CREAM] = { 0xF6D7B0, 0xFFF1D6, 0xFFFFFF, 0xFFFFFF, 0xB9D8FF, 0xFFC4D0 },
	[LINEN] = { 0xFFD79E, 0xFFEFC4, 0xFFF6DC, 0xFFFFFF, 0xC4E4FF, 0xFFB8C4 },
	[WOOD] = { 0x96573F, 0xCB8854, 0xEBB478, 0xFFDDA6, 0xDD7058, 0xF3BE5A },
	[ROCK] = { 0x4E5DB4, 0x7F93D6, 0x9BB1EA, 0xC4D6FA, 0x9C7BD8, 0x6FC7CF },
	[STEEL] = { 0xA3B1DA, 0xCDD8EE, 0xDFE8F8, 0xEEF3FC, 0xC2C2EE, 0xC4E0F2 },
	[CLOUD] = { 0x9DB2F2, 0xD9E4FF, 0xF4F7FF, 0xFFFFFF, 0xC9C4FA, 0xBFE6F8 },
	[SNOW] = { 0xA6A6A6, 0xDCDCDC, 0xFFFFFF, 0xFFFFFF, 0xB8B8B8, 0xF4F4F4 },
}

local function star(make)
	return { landmark = true, make = make }
end

--[[
	A thing in thick paint. face = function(body, out): what is drawn on it afterwards, clean.
	  strokes (22), size as a share of unit (0.26), seed, drips, flow(x, y, z, nx, ny, nz) -> direction
	  keep = { { x, y, z, r } }: no strokes there     where(x, y, z, nx, ny, nz) -> boolean
	  tone(x, y, z) -> a colour of the ladder instead of the body's own     late: a shape added without strokes
]]
local function paint(make, shape, face, options)
	local o = options or {}
	local Shape = make.Shape
	local mix, vary = Shape.Colour.mix, Shape.Colour.vary
	local ax, ay, az, bx, by, bz = shape:Bounds()
	local unit = o.unit or (bx - ax + by - ay + bz - az) / 3
	local seed = o.seed or 1
	local size = unit * (o.size or 0.26)
	local random = Shape.stream(seed * 11 + 2)
	shape:Lumps(unit * 0.008, unit * 0.3, seed)
	local canvas = shape:Clone()
	-- The first layer: light from above, the deep tone below, melted into each other.
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local ladder = LADDER[colour]
		if not ladder then
			return mix(colour, SNOW, 0.16 * math.clamp(ny, 0, 1))
		end
		local light = 0.55 * ny - 0.2 * nx + 0.12 * nz
		return if light > 0
			then mix(colour, ladder[3], math.min(1, light * 1.3))
			else mix(colour, ladder[1], math.min(1, -light * 1.2))
	end)
	shape:Shade({
		top = 0,
		bottom = 0.04,
		hollow = o.hollow or 0.25,
		contact = o.contact or 0.2,
		edge = 0,
		fall = 0.05,
		under = 0.3,
		warm = 0.5,
	})
	local wave = 1.5 / unit
	local flow = o.flow
		or function(x, y, z, nx, _, nz)
			local turn = math.noise(x * wave, y * wave + seed, z * wave) * 3 + 0.5
			return -nz * math.cos(turn), -math.sin(turn), nx * math.cos(turn)
		end
	local spots = canvas:Spots(o.strokes or 22, seed, {
		where = function(x, y, z, nx, ny, nz)
			for _, k in o.keep or {} do
				if (x - k[1]) ^ 2 + (y - k[2]) ^ 2 + (z - k[3]) ^ 2 < k[4] * k[4] then
					return false
				end
			end
			return o.where == nil or o.where(x, y, z, nx, ny, nz)
		end,
	})
	local layer = Shape.new()
	for i, at in spots do
		local own = if o.tone then o.tone(at[1], at[2], at[3]) or at[7] else at[7]
		local ladder = LADDER[own]
		local tone
		if not ladder then
			tone = vary(own, random() * 2 - 0.8, 0.2)
		elseif i % 9 == 4 then
			tone = mix(own, ladder[5], 0.4)
		else
			local level = 0.5 + 0.3 * at[5] - 0.14 * at[4] + 0.08 * at[6] + 0.5 * (random() - 0.5)
			tone = if level < 0.3
				then mix(own, ladder[1], 0.28)
				elseif level < 0.6 then mix(own, ladder[3], 0.4)
				elseif level < 0.86 then mix(own, ladder[3], 0.75)
				else mix(ladder[3], ladder[4], 0.12)
		end
		local dx, dy, dz = flow(at[1], at[2], at[3], at[4], at[5], at[6])
		local far = math.max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-6)
		dx, dy, dz = dx / far, dy / far, dz / far
		local long, wide = size * (1 + 0.5 * random()), size * (0.46 + 0.2 * random())
		layer:Add(
			canvas:Strip(
				{ at[1] - dx * long / 2, at[2] - dy * long / 2, at[3] - dz * long / 2 },
				{ dx, dy, dz },
				long,
				function(share)
					-- Round at both ends, like a daub of a wide brush.
					return wide * math.sqrt(math.max(0.08, 1 - (2 * share - 1) ^ 2 * 0.92))
				end,
				{
					cells = { 3, 4 },
					height = size * 0.05,
					lift = size * 0.03,
					ragged = 0.12,
					bristles = 0.05,
					colour = tone,
					turn = (random() - 0.5) * (o.curl or 0.9),
					seed = i + seed * 100,
				}
			)
		)
	end
	shape:Add(layer:Calm(0.4):Minor())
	for i, at in
		canvas:Spots(o.drips or 0, seed + 3, {
			where = o.drip or function(_, _, _, _, ny)
				return ny < -0.35
			end,
		})
	do
		shape:Add(
			make.Craft.Details.drip(unit * (0.1 + 0.12 * random()), unit * 0.02, at[7], i):Soft(180),
			at[1],
			at[2] + unit * 0.01,
			at[3]
		)
	end
	if o.late then
		shape:Add(o.late)
	end
	if face then
		face(canvas, shape)
	end
	return { make.Craft.piece(shape, "SmoothPlastic", { reflectance = o.wet or 0.03 }) }
end

-- Wet paint on the ground: a low dome with round arms, and drops that flew off. 60 triangles and 20 a drop.
local function spill(Shape, r, high, colour, seed, drops)
	local out = Shape.new()
	local ladder = LADDER[colour]
	local middle = out:Vertex(0, high, 0)
	local rows = { {}, {} }
	for i = 1, 24 do
		local a = i / 24 * 2 * math.pi
		local far = r * (0.86 + 0.1 * math.sin(a * 3 + seed) + 0.12 * math.sin(a * 5 + seed * 2.3))
		rows[1][i] = out:Vertex(math.cos(a) * far * 0.84, high * 0.8, math.sin(a) * far * 0.84)
		rows[2][i] = out:Vertex(math.cos(a) * far, 0, math.sin(a) * far)
	end
	for i = 1, 24 do
		local n = i % 24 + 1
		out:Triangle(middle, rows[1][n], rows[1][i], colour, 0, 0)
		out:Quad(rows[2][i], rows[1][i], rows[1][n], rows[2][n], ladder[2], 0, 0)
	end
	for i = 1, drops or 0 do
		local a = i * 2.4 + seed
		local size = r * (0.1 + 0.05 * (i % 3))
		out:Add(
			Shape.ball(Vector3.new(size * 2, high * 1.1, size * 2), 1):Paint(colour),
			math.cos(a) * r * (1.12 + 0.12 * (i % 3)),
			high * 0.2,
			math.sin(a) * r * (1.12 + 0.12 * (i % 3))
		)
	end
	return out:Soft(180)
end

-- One loaded stroke laid along points: streaks beside each other, light, middle and deep.
local function smear(Shape, points, wide, colour, up)
	local ladder = LADDER[colour]
	return Shape.tube(points, function(t)
		return wide * 0.5 * math.min(1, 0.35 + t * 3) * math.min(1, 0.2 + (1 - t) * 2.4)
	end, {
		sides = 6,
		smooth = 2,
		flat = 0.34,
		up = up or Vector3.yAxis,
		cap = "round",
		colour = colour,
		soft = 180,
	}):Paint(function(_, _, _, nx, _, _)
		return if nx > 0.35 then ladder[3] elseif nx < -0.45 then ladder[1] else colour
	end)
end

-- A big brush from the end of its handle to its tip: a band, a ferrule, hair that is wet with paint.
local function brush(Shape, from, to, r, handle, hair, sides)
	local function at(t)
		return {
			from[1] + (to[1] - from[1]) * t,
			from[2] + (to[2] - from[2]) * t,
			from[3] + (to[3] - from[3]) * t,
		}
	end
	local n = sides or 12
	local out = Shape.tube({ at(0), at(0.2), at(0.45), at(0.68) }, function(t)
		return r * (0.5 + 0.38 * math.sin(math.min(1, t * 1.25) * math.pi) + 0.12 * t)
	end, { sides = n, smooth = 1, cap = "round", colour = handle, soft = 180 })
	out:Add(Shape.tube({ at(0.655), at(0.7), at(0.735), at(0.78) }, function(t)
		return r * (0.78 + 0.1 * math.sin(t * math.pi * 3) ^ 2)
	end, { sides = n, smooth = 1, cap = "flat", colour = STEEL }))
	out:Add(Shape.tube({ at(0.77), at(0.84), at(0.92), at(1) }, function(t)
		return r * math.max(0.05, 0.76 + 0.42 * math.sin(math.min(1, t * 1.5) * 2.2) - 0.95 * t ^ 1.6)
	end, { sides = n, smooth = 1, cap = "point", colour = hair, soft = 180 }))
	return out
end

-- A star with a high middle, seen from the front. 10 triangles.
local function spark(Shape, size, colour, thick)
	local ladder = LADDER[colour]
	local out = Shape.new()
	local top = out:Vertex(0, 0, thick or size * 0.16)
	local ring = {}
	for i = 0, 9 do
		local a = i / 10 * 2 * math.pi
		local r = size * (if i % 2 == 0 then 0.5 else 0.26)
		ring[i + 1] = out:Vertex(math.sin(a) * r, math.cos(a) * r, 0)
	end
	for i = 1, 10 do
		out:Triangle(top, ring[i % 10 + 1], ring[i], if i % 2 == 0 then ladder[3] else colour, 0, 0)
	end
	return out:Minor()
end

-- A leaf in two tones, folded along its middle, seen from both sides; from the origin along +y. 24 triangles.
local function leaf(Shape, long, wide, colour, curl)
	local ladder = LADDER[colour]
	local out = Shape.new()
	local rows = {}
	for i = 0, 4 do
		local t = i / 4
		local w = wide * (0.03 + 0.47 * math.sin(math.min(1, t * 0.94 + 0.06) * math.pi) ^ 0.8)
		local bend = (curl or 0.2) * long * t * t
		rows[i + 1] = {
			out:Vertex(-w, t * long, bend),
			out:Vertex(0, t * long, bend + wide * 0.16 * math.sin(t * math.pi)),
			out:Vertex(w, t * long, bend),
		}
	end
	for i = 1, 4 do
		for k = 1, 2 do
			local a, b, c, d = rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k]
			local tone = if k == 1
				then (if colour == GOLD then 0xFFC636 else ladder[3])
				else (if colour == GOLD then 0xFFA925 else colour)
			out:Quad(a, b, c, d, tone, 1, 0)
			out:Quad(b, a, d, c, if k == 1 then ladder[2] else ladder[1], 1, 0)
		end
	end
	return out:Calm(0.5):Minor()
end

-- The print of a paw on the ground. 30 triangles.
local function paw(Shape, size, colour)
	local out = Bits.disc(Shape, size, size * 0.85, colour, 10)
	for i = -1, 1 do
		out:Add(
			Bits.disc(Shape, size * 0.36, size * 0.44, colour, 7),
			i * size * 0.42,
			size * (0.72 - 0.12 * i * i),
			0
		)
	end
	return out:Turn(-90, 0, 0)
end

-- Strokes that run around the upright middle of a thing and slowly inwards.
local function whirl(cx, cz, into)
	return function(x, _, z)
		local dx, dz = x - cx, z - cz
		return -dz - dx * (into or 0.25), 0, dx - dz * (into or 0.25)
	end
end

return {
	-- An easel that walks around you, thinks, and paints you.
	["painted/decor_easel"] = function(make)
		local Shape = make.Shape
		local easel = Shape.new()
		for _, side in { -1, 1 } do
			easel:Add(
				Shape.tube(
					{ { side * 2.45, 0.5, 0.7 }, { side * 1.6, 4, 0.05 }, { side * 0.45, 9.1, -0.6 } },
					function(t)
						return 0.42 - 0.12 * t
					end,
					{ sides = 8, smooth = 1, cap = "round", colour = WOOD, soft = 180 }
				)
			)
			-- Shoes that stood in the wrong pot.
			easel:Add(
				Shape.ball(Vector3.new(1.25, 0.95, 1.9), 3, 2.4)
					:Paint(if side < 0 then BLUE else RED)
					:Turn(0, side * 16, 0),
				side * 2.5,
				0.46,
				1
			)
		end
		easel:Add(
			Shape.tube(
				{ { 0, 0.2, -3 }, { 0, 5, -1.5 }, { 0, 8.8, -0.7 } },
				0.32,
				{ sides = 7, smooth = 1, cap = "round", colour = WOOD, soft = 180 }
			)
		)
		easel:Add(
			Shape.box(Vector3.new(5.6, 0.55, 1.25), { round = 0.22, steps = 1, colour = WOOD }),
			0,
			2.65,
			0.75
		)
		easel:Add(
			Shape.box(Vector3.new(1.5, 0.75, 1.1), { round = 0.2, steps = 1, colour = GOLD }),
			0,
			7.95,
			0.3
		)
		-- A beret, worn low on one side.
		easel:Add(
			Bits.pot(
				Shape,
				{ { 0, 1.15 }, { 0.8, 1.08 }, { 1.6, 0.76 }, { 1.86, 0.3 }, { 1.3, -0.02 }, { 0, 0 } },
				ROSE,
				18
			):Turn(6, 0, 15),
			0.25,
			8.75,
			-0.3
		)
		easel:Add(
			Shape.tube(
				{ { 0, 9.8, -0.2 }, { -0.1, 10.2, -0.2 }, { -0.35, 10.4, -0.2 } },
				0.13,
				{ sides = 6, smooth = 1, cap = "round", colour = ROSE, soft = 180 }
			)
		)
		-- One arm paints, the other holds the palette.
		easel:Add(
			Shape.tube(
				{ { 1.9, 5, -0.1 }, { 3.1, 4.3, 0.7 }, { 3.8, 5.3, 1.5 } },
				0.21,
				{ sides = 7, smooth = 2, cap = "round", colour = WOOD, soft = 180 }
			)
		)
		easel:Add(Shape.ball(0.8, 2):Paint(CREAM), 3.85, 5.45, 1.6)
		easel:Add(brush(Shape, { 4.4, 3.9, 1.5 }, { 3.35, 8, 2 }, 0.38, BLUE, GOLD, 8))
		easel:Add(
			Shape.tube(
				{ { -1.9, 5.2, -0.1 }, { -3, 4.6, 0.5 }, { -3.3, 4.3, 1.4 } },
				0.21,
				{ sides = 7, smooth = 2, cap = "round", colour = WOOD, soft = 180 }
			)
		)
		local late = Shape.slab(
			Shape.Outline.smooth({
				{ 1.25, 0 },
				{ 0.75, 0.75 },
				{ -0.4, 0.85 },
				{ -1.2, 0.2 },
				{ -0.8, -0.7 },
				{ 0.1, -0.35 },
				{ 0.8, -0.75 },
			}, 2),
			0.16,
			{ colour = 0xF0C088 }
		)
		for i, colour in ALL do
			local a = i * 0.72 + 0.3
			late:Add(Bits.disc(Shape, 0.4, 0.34, colour, 8), math.cos(a) * 0.72, math.sin(a) * 0.52, 0.11)
		end
		late:Turn(-38, -14, 10):Move(-3.4, 4.75, 1.75)
		late:Add(Shape.ball(0.8, 2):Paint(CREAM), -3.4, 4.35, 1.5)
		return paint(make, easel, nil, {
			unit = 6,
			strokes = 14,
			size = 0.2,
			drips = 2,
			late = late,
			where = function(_, y)
				return y < 8.4 and y > 1
			end,
			flow = function(_, _, _, nx, _, nz)
				return -nz * 0.3, -1, nx * 0.3
			end,
		})
	end,
	["painted/decor_canvas"] = function(make)
		-- Its foot at the origin, a little tilted by the easel. A portrait that paints itself and likes what it sees.
		local Shape = make.Shape
		local canvas = Shape.box(Vector3.new(4.8, 4.8, 0.4), { round = 0.1, steps = 1, colour = CREAM })
			:Move(0, 2.4, 0)
		-- What is on it: a sky, a sun in the corner, a meadow, and a pale round place for the face.
		canvas:Fine(0.85, function(_, _, z)
			return z > 0.15
		end)
		local function front(z, field)
			return if z > 0.12 then field else -1
		end
		canvas:Split(function(x, y, z)
			return front(z, math.min(2.2 - math.abs(x), 2.2 - math.abs(y - 2.4)))
		end, BLUE)
		canvas:Split(function(x, y, z)
			return front(z, math.min(1.05 + 0.2 * math.sin(x * 2) - y, y - 0.2, 2.2 - math.abs(x)))
		end, GREEN)
		canvas:Split(function(x, y, z)
			return front(z, math.min(0.95 - math.sqrt((x - 1.7) ^ 2 + (y - 4.1) ^ 2), 2.2 - x, 4.6 - y))
		end, GOLD)
		canvas:Split(function(x, y, z)
			return front(z, 1.72 - math.sqrt(x * x * 0.86 + (y - 2.62) ^ 2))
		end, LINEN)
		return paint(make, canvas, function(_, out)
			out:Add(
				Bits.face(
					Shape,
					2.35,
					{ mood = "tongue", brows = true, look = { -0.7, 0.6 }, iris = 0x3FA66A }
				),
				0,
				2.75,
				0.27
			)
		end, {
			unit = 4.8,
			strokes = 35,
			size = 0.24,
			drips = 3,
			wet = 0.02,
			keep = { { 0, 2.62, 0.2, 1.95 } },
			where = function(x, y, _, _, _, nz)
				return nz > 0.5 and math.abs(x) < 1.85 and y > 0.45 and y < 4.35
			end,

			flow = function(x, y)
				if y < 1.15 then
					return 1, 0.25 * math.cos(x * 2), 0
				end
				return -(y - 2.7), x, 0
			end,
		})
	end,

	-- Three puddles. Hop in, and see where you have been.
	["painted/decor_puddles"] = star(function(make)
		local Shape = make.Shape
		local list = { { -3, 0.8, 2.75, RED }, { 1.7, 2.5, 2.35, GOLD }, { 1.9, -2.3, 2.65, BLUE } }
		local p = Shape.new()
		for i, at in list do
			p:Add(spill(Shape, at[3], 0.36, at[4], i * 1.7, 4), at[1], 0, at[2])
		end
		-- Somebody has just landed in the blue one: a crown of paint stands in the air.
		Bits.around(7, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			local high = 0.9 + 0.45 * (i % 3)
			p:Add(Shape.tube({
				{ 1.9 + c * 1.95, 0.15, -2.3 + s * 1.95 },
				{ 1.9 + c * 2.2, high * 0.6, -2.3 + s * 2.2 },
				{ 1.9 + c * 2.62, high, -2.3 + s * 2.62 },
			}, function(t)
				return 0.36 * (1 - t) ^ 1.4 + 0.1 + 0.1 * math.max(0, t - 0.7) / 0.3
			end, { sides = 6, smooth = 2, cap = "round", colour = BLUE, soft = 180 }))
		end, 0.2)
		return paint(make, p, function(_, out)
			for i, at in list do
				local mood = ({ "smile", "laugh", "wow" })[i]
				out:Add(
					Bits.face(Shape, 2.1, {
						mood = mood,
						cheeks = ({ 0xFFB0A0, 0xFF9A5A, 0x9FD4FF })[i],
						iris = ({ 0x8A3FC0, 0x3B7BEA, 0x2450B8 })[i],
						look = { 0, 0.6 },
					}):Turn(-90, 0, 0),
					at[1],
					0.47,
					at[2]
				)
			end
			-- Prints that start red and get mixed up on the way.
			local tones = { RED, RED, 0xF58A5A, ORANGE, GOLD, GOLD, 0xB6CC5C, GREEN }
			for i, tone in tones do
				local a = 2.5 + i * 0.42
				out:Add(
					paw(Shape, 0.62, tone):Turn(0, -math.deg(a) - 14 + 28 * (i % 2), 0),
					math.cos(a) * (4.9 + 0.32 * (i % 2 * 2 - 1)) - 0.4,
					0.05,
					math.sin(a) * (4.9 + 0.32 * (i % 2 * 2 - 1))
				)
			end
		end, {
			unit = 7,
			strokes = 32,
			size = 0.17,
			wet = 0.1,
			where = function(_, y, _, _, ny)
				return ny > 0.8 and y < 0.5
			end,
			keep = { { -3, 0.4, 0.8, 1.15 }, { 1.7, 0.4, 2.5, 1.15 }, { 1.9, 0.4, -2.3, 1.15 } },
			flow = function(x, _, z)
				local best, near = list[1], math.huge
				for _, at in list do
					local far = (x - at[1]) ^ 2 + (z - at[2]) ^ 2
					if far < near then
						best, near = at, far
					end
				end
				return whirl(best[1], best[2])(x, 0, z)
			end,
		})
	end),

	-- Paint falls out of a rock that cannot stop laughing, all colours at once, and none of them mixes.
	["painted/decor_falls"] = star(function(make)
		local Shape = make.Shape
		local rock = Shape.bunch({
			{ -3.7, 3.7, -1, 2.4 },
			{ 3.7, 4, -1, 2.5 },
			{ -3.5, 1.2, -0.6, 2.6 },
			{ 3.6, 1.2, -0.6, 2.7 },
		}, { detail = 4, colour = ROCK })
		rock:Flat(0)
		rock:Add(
			Bits.open(
				Shape,
				{ { 4.35, 0.62 }, { 4.55, 1.05 }, { 4.95, 1 }, { 5.15, 0.5 }, { 5, 0 } },
				ROCK,
				30,
				1,
				{
					wave = function(a)
						return 1 + 0.03 * math.sin(a * 9)
					end,
				}
			)
				:Scale(1, 1, 0.62),
			0,
			0,
			2.4
		)
		-- Two cypresses, wound like flames.
		for _, side in { -1, 1 } do
			local high = if side < 0 then 3.4 else 2.6
			rock:Add(
				Bits.pot(Shape, {
					{ 0, 0 },
					{ 0.6, 0.15 },
					{ 0.82, high * 0.28 },
					{ 0.6, high * 0.62 },
					{ 0.22, high * 0.9 },
					{ 0, high },
				}, GREEN, 10, { smooth = 1 }):Bend(side * 14, 0),
				side * 5.1,
				if side < 0 then 4.6 else 5.2,
				-1
			)
		end
		-- A happy cloud lies on the rocks; the colours rain out from under it.
		rock:Add(Shape.puff({
			{ 0, 8, -0.5, 2.55 },
			{ -2.6, 6.95, -0.7, 1.85 },
			{ 2.7, 7.1, -0.7, 1.95 },
			{ -4.1, 6.3, -0.8, 1.2 },
			{ 4.2, 6.45, -0.8, 1.2 },
			{ -1.7, 5.95, 0.5, 1.3 },
			{ 0, 5.75, 0.8, 1.35 },
			{ 1.7, 5.95, 0.5, 1.3 },
		}, { detail = 7, blend = 0.22, centre = { 0, 6.9, -0.4 }, colour = CLOUD }))
		local late = Shape.new()
		-- Six ribbons, each with a light and a deep side, waving on their own.
		for i, colour in ALL do
			local ladder = LADDER[colour]
			local x = (i - 3.5) * 0.76
			local ribbon = Shape.sheet(0.78, 8, {
				cells = { 5, 12 },
				colour = colour,
				at = function(u, v)
					local drop = math.max(0, v - 0.16) / 0.84
					local wide = 0.95 * (1 + 0.5 * drop) * (1 + 0.08 * math.sin(i * 3 + v * 16))
					return x * (1 + 0.5 * drop) + (u - 0.5) * wide,
						6.6 - 5.8 * drop ^ 1.35,
						0.2
							+ 1.6 * math.min(1, v * 2.2)
							+ 0.7 * drop
							+ 0.24 * math.sin(u * math.pi)
							+ 0.14 * math.sin(i * 2 + v * 9)
				end,
			})
			if ribbon:Bounds() and ribbon.f[1] then
				local a, b, c = ribbon.f[1], ribbon.f[2], ribbon.f[3]
				local flip = (ribbon.x[b] - ribbon.x[a]) * (ribbon.y[c] - ribbon.y[a])
						- (ribbon.y[b] - ribbon.y[a]) * (ribbon.x[c] - ribbon.x[a])
					< 0
				if flip then
					ribbon:Flip()
				end
			end
			local f, c = ribbon.f, ribbon.c
			for t = 1, #f, 3 do
				local column = ((t - 1) // 6) // 12
				-- Streaks as long as a brush stroke: deep at the sides, light in the middle.
				local tone = (if i % 2 == 0
					then { ladder[1], ladder[2], ladder[4], ladder[3], ladder[2] }
					else { ladder[2], ladder[3], ladder[4], ladder[2], ladder[1] })[column + 1]
				c[t], c[t + 1], c[t + 2] = tone, tone, tone
			end
			late:Add(ribbon:Soft(180))
			-- Where it lands it foams in its own colour.
			for k = 0, 1 do
				late:Add(
					Shape.ball(1.05 - 0.2 * k, 1):Paint(if k == 1 then ladder[4] else ladder[3]):Soft(180),
					x * 1.52 + (k - 0.5) * 0.5,
					0.86,
					2.75 + 0.22 * math.sin(k * 3 + i)
				)
			end
		end
		-- The pool: six colours that follow each other around.
		local pool = Bits.open(Shape, {
			{ 0, 0.86 },
			{ 0.9, 0.85 },
			{ 1.8, 0.84 },
			{ 2.7, 0.83 },
			{ 3.6, 0.82 },
			{ 4.5, 0.8 },
		}, BLUE, 36, 0)
		local f = pool.f
		for t = 1, #f, 3 do
			local x = (pool.x[f[t]] + pool.x[f[t + 1]] + pool.x[f[t + 2]]) / 3
			local z = (pool.z[f[t]] + pool.z[f[t + 1]] + pool.z[f[t + 2]]) / 3
			local k = math.floor((math.atan2(z, x) / math.pi + 1) * 18) % 36
			local ladder = LADDER[ALL[k // 6 + 1]]
			local tone = ladder[({ 1, 2, 2, 3, 4, 2 })[k % 6 + 1]]
			pool.c[t], pool.c[t + 1], pool.c[t + 2] = tone, tone, tone
		end
		pool:Warp(function(x, y, z)
			local a = 0.42 * math.sqrt(x * x + z * z)
			return x * math.cos(a) - z * math.sin(a), y, x * math.sin(a) + z * math.cos(a)
		end)
		late:Add(pool:Scale(1, 1, 0.62):Soft(180), 0, 0, 2.4)
		-- A duck that went in yellow.
		local duck = Shape.ball(Vector3.new(1.15, 0.8, 1.35), 2):Paint(VIOLET)
		duck:Add(Shape.ball(0.85, 2):Paint(GOLD), 0, 0.72, 0.3)
		duck:Add(Shape.ball(Vector3.new(0.5, 0.18, 0.42), 1):Paint(ORANGE), 0, 0.66, 0.78)
		for _, side in { -1, 1 } do
			duck:Add(Bits.disc(Shape, 0.16, 0.24, INK, 8), side * 0.2, 0.84, 0.72)
		end
		late:Add(duck:Soft(180):Turn(0, -34, 0), 2.9, 1.02, 3.5)
		return paint(make, rock, function(body, out)
			Bits.on(
				body,
				Bits.face(Shape, 3.3, { iris = 0x8A5BE8, look = { 0, -0.3 }, lash = true, cheeks = 0xFFA3C4 }),
				0,
				7.95,
				out,
				0.09
			)
			for i, at in { { -4.4, 2.4, 0.9 }, { 4.8, 2.2, 0.8 }, { -5.3, 1, 0.7 } } do
				out:Add(Bits.tuft(Shape, at[3], 0x4FAE52, 5, i), at[1], 0, at[2] + 1)
			end
		end, {
			unit = 9,
			strokes = 48,
			size = 0.19,
			late = late,
			keep = { { 0, 7.9, 1.4, 2.5 }, { 0, 3, 1.5, 2.4 } },
			where = function(_, _, _, _, ny, nz)
				return nz > -0.25 or ny > 0.7
			end,
			-- Around each boulder, like wool on a ball.
			flow = function(x, y, _, nx, ny, nz)
				if y > 4.8 and math.abs(x) > 4.6 then
					return 0.3 * nz, 1, -0.3 * nx
				end
				return -nz - 0.4 * ny, 0.5 * nx, nx
			end,
		})
	end),

	-- Two brushes lean on each other; between them hangs a swing.
	["painted/decor_swing"] = star(function(make)
		local Shape = make.Shape
		local frame = brush(Shape, { -5, 0.2, 0 }, { 0.95, 12.5, 0.2 }, 0.92, BLUE, ROSE, 14)
		frame:Add(brush(Shape, { 5, 0.2, 0 }, { -0.95, 12.5, -0.2 }, 0.92, GREEN, GOLD, 14))
		frame
			:Add(spill(Shape, 1.7, 0.4, ROSE, 1, 4), -5, 0, 0)
			:Add(spill(Shape, 1.7, 0.4, GOLD, 3, 4), 5, 0, 0)
		local late = Shape.new()
		-- Rings painted round the handles, and a scarf that holds the two together.
		for _, side in { -1, 1 } do
			local dx, dy = -side * 5.95 / 13.7, 12.3 / 13.7
			for i, t in { 0.14, 0.2, 0.56 } do
				local r = 0.92
						* (0.5 + 0.38 * math.sin(math.min(1, t / 0.68 * 1.25) * math.pi) + 0.12 * t / 0.68)
					+ 0.09
				local x, y = side * 5 - side * 5.95 * t, 0.2 + 12.3 * t
				late:Add(
					Bits.post(
						Shape,
						{ x - dx * 0.16, y - dy * 0.16, 0 },
						{ x + dx * 0.16, y + dy * 0.16, 0 },
						r,
						if i == 2 then CREAM elseif side < 0 then GOLD else ROSE,
						14
					)
				)
			end
		end
		late:Add(
			Shape.tube(
				{ { -0.95, 10.2, 0 }, { 0, 10.55, 1.05 }, { 0.95, 10.2, 0 }, { 0, 9.95, -1.05 } },
				0.3,
				{
					closed = true,
					sides = 7,
					smooth = 3,
					colour = RED,
					soft = 180,
				}
			)
		)
		for _, side in { -1, 1 } do
			late:Add(leaf(Shape, 1.9, 1, RED, 0.15):Turn(0, 0, side * 152), side * 0.1, 10.4, 1.25)
		end
		late:Add(Shape.ball(0.62, 2):Paint(RED):Soft(180), 0, 10.45, 1.25)
		return paint(make, frame, function(body, out)
			-- One of them has done this before. The other looks down.
			Bits.on(
				body,
				Bits.face(Shape, 1.05, { mood = "laugh", cheeks = 0xFFA3C4 }):Turn(0, 0, -26),
				-2.95,
				4.45,
				out,
				0.05
			)
			Bits.on(
				body,
				Bits.face(
					Shape,
					1.05,
					{ mood = "wow", look = { -0.6, -0.9 }, cheeks = 0xFFC27A, iris = 0x2E8F6A }
				)
					:Turn(0, 0, 26),
				2.95,
				4.45,
				out,
				0.05
			)
			for _, at in { { -4.6, 1.9 }, { 4.2, 1.8 }, { 5.9, -1.6 } } do
				out:Add(Bits.flower(Shape, 0.9, if at[1] < 0 then GOLD else ROSE), at[1], 0.05, at[2])
			end
		end, {
			unit = 8,
			strokes = 41,
			size = 0.19,
			drips = 4,
			late = late,
			drip = function(_, y, _, _, ny)
				return y > 9 and ny < 0
			end,
			keep = { { -2.95, 4.45, 0.7, 0.85 }, { 2.95, 4.45, 0.7, 0.85 } },
			flow = function(x, y, _, nx, _, nz)
				if y < 0.7 then
					return -nz, 0, 1
				end
				local side = if x * (10.4 - y) < 0 then 1 else -1
				return side * 0.42 - 0.25 * nz, 0.9, 0.25 * nx
			end,
		})
	end),
	["painted/decor_swing_seat"] = function(make)
		-- Hangs from the origin; the seat is a palette.
		local Shape = make.Shape
		local seat = Shape.slab(
			Shape.Outline.smooth({
				{ 2.1, 0.1 },
				{ 1.4, 1.2 },
				{ -0.3, 1.35 },
				{ -1.8, 0.9 },
				{ -2.1, -0.3 },
				{ -1.2, -1.2 },
				{ 0.2, -0.95 },
				{ 1.3, -1.2 },
			}, 3),
			0.42,
			{ round = 0.14, steps = 1, colour = WOOD }
		)
			:Turn(-90, 0, 0)
			:Move(0, -6.6, 0)
		local late = Shape.new()
		for _, side in { -1, 1 } do
			late:Add(
				Shape.tube(
					{ { side * 0.45, 0, 0 }, { side * 1, -3.4, 0 }, { side * 1.5, -6.7, 0 } },
					0.12,
					{ sides = 6, smooth = 1, colour = CREAM, soft = 180 }
				)
			)
			late:Add(Shape.ball(0.5, 2):Paint(GOLD):Soft(180), side * 1.5, -6.95, 0)
			-- Leaves wind up the ropes.
			for i = 0, 3 do
				late:Add(
					leaf(Shape, 0.8, 0.5, GREEN, 0.3):Turn(20, i * 130 + side * 40, 0),
					side * (1.32 - 0.22 * i),
					-5.6 + 1.3 * i,
					0
				)
			end
			late:Add(Bits.flower(Shape, 0.8, ROSE):Turn(70, 0, 0), side * 1.18, -4.6, 0.2)
		end
		for i, colour in ALL do
			late:Add(
				Shape.ball(Vector3.new(0.52, 0.36, 0.48), 2):Paint(colour):Soft(180),
				-1.45 + (i - 1) * 0.58,
				-6.36,
				-0.72 - 0.16 * math.sin(i)
			)
		end
		return paint(make, seat, function(_, out)
			out:Add(Bits.face(Shape, 1, { mood = "cat", bead = true }), 0, -6.6, 1.22)
		end, {
			unit = 4,
			strokes = 16,
			size = 0.24,
			drips = 3,
			late = late,
			flow = function(_, _, z)
				return 1, 0, 0.3 * math.sin(z * 3)
			end,
		})
	end,

	-- A palette to hop on: every colour is a note, and leaves its colour on the paws.
	["painted/decor_palette"] = star(function(make)
		local Shape = make.Shape
		local outline = {}
		for i = 0, 41 do
			local a = i / 42 * 2 * math.pi
			local r = 5.4 + 0.5 * math.sin(a * 2) - 1.9 * math.exp(-((a - 5.2) ^ 2) * 5)
			outline[i + 1] = { math.cos(a) * r * 1.12, math.sin(a) * r * 0.86 }
		end
		local palette = Shape.slab(outline, 0.66, { round = 0.18, steps = 1, colour = WOOD })
			:Turn(-90, 0, 0)
			:Move(0, 0.36, 0)
		local late = Shape.new()
		-- The hole for the thumb, worn round.
		late:Add(Bits.disc(Shape, 1.75, 1.4, 0x5A2F38, 20):Turn(-90, 0, 0), -2.7, 0.71, 2)
		local ring = Bits.ring(20, 0.92, true)
		for _, p in ring do
			p[3] *= 0.8
		end
		late:Add(
			Shape.tube(ring, 0.16, { closed = true, sides = 6, smooth = 0, colour = 0xEBB478, soft = 180 }),
			-2.7,
			0.72,
			2
		)
		-- From every dab one stroke runs to the middle.
		local dabs =
			{ { -3.6, -1.8 }, { -1.4, -3.3 }, { 1.3, -3.4 }, { 3.6, -2 }, { 4.4, 0.4 }, { 3.2, 2.6 } }
		for i, at in dabs do
			local a = i * 0.95
			late:Add(smear(Shape, {
				{ at[1], 0.74, at[2] },
				{ at[1] * 0.68 + 0.25 * math.sin(i * 2), 0.78, at[2] * 0.68 + 0.2 },
				{ at[1] * 0.38 + 0.5 * math.cos(a), 0.74, at[2] * 0.4 - 0.2 },
			}, 0.95, ALL[i]))
		end
		return paint(make, palette, function(_, out)
			out:Add(
				Bits.face(Shape, 2.5, { mood = "smile", iris = 0x3FA66A, look = { 0, 0.5 }, lash = true })
					:Turn(-90, 0, 0),
				0.3,
				0.78,
				1.25
			)
			for i, tone in { RED, ORANGE, GOLD } do
				out:Add(
					paw(Shape, 0.6, tone):Turn(0, 200 + i * 22, 0),
					-4.6 + 0.35 * (i % 2),
					0.76,
					1.6 - 0.95 * i
				)
			end
		end, {
			unit = 8,
			strokes = 34,
			size = 0.2,
			drips = 3,
			late = late,
			seed = 5,
			keep = { { 0.3, 0.7, 1.4, 1.5 }, { -2.7, 0.7, 2, 1.7 } },
			-- The grain of the wood.
			flow = function(x, _, z)
				return 1, 0, 0.35 * math.sin(x * 0.7 + z)
			end,
		})
	end),
	["painted/decor_dab"] = function(make)
		-- One dab, just out of the tube, that sings; tinted.
		local Shape = make.Shape
		local dab = Bits.pot(
			Shape,
			{
				{ 0, 0 },
				{ 1.28, 0 },
				{ 1.36, 0.18 },
				{ 1.3, 0.45 },
				{ 1.08, 0.75 },
				{ 0.72, 0.98 },
				{ 0.36, 1.1 },
				{ 0.18, 1.3 },
				{ 0, 1.55 },
			},
			SNOW,
			20,
			{
				smooth = 0,
				wave = function(a)
					return 1 + 0.035 * math.sin(a * 5)
				end,
			}
		)
		dab:Warp(function(x, y, z)
			local a = y * 1.5
			local out = math.max(0, y - 1) * 0.5
			return x * math.cos(a) - z * math.sin(a) + out, y, x * math.sin(a) + z * math.cos(a)
		end)
		dab:Soft(180):Paint(function(x, y, z, _, ny)
			local fold = math.sin((math.atan2(z, x) - y * 1.5) * 5)
			return Shape.Colour.mix(0xC4C4C4, SNOW, math.clamp(0.55 + 0.4 * fold + 0.35 * ny, 0, 1))
		end)
		for i = 0, 2 do
			local a = i * 2.1 + 0.6
			dab:Add(
				Shape.ball(Vector3.new(0.34, 0.2, 0.34), 1):Paint(0xEDEDED):Soft(180),
				math.cos(a) * 1.58,
				0.06,
				math.sin(a) * 1.58
			)
		end
		Bits.on(
			dab,
			Bits.face(
				Shape,
				1.05,
				{ mood = "wow", bead = true, cheeks = false, iris = 0x555566, look = { 0, 0 } }
			),
			0,
			0.52,
			dab,
			0.1,
			true
		)
		return { make.Craft.piece(dab, "SmoothPlastic", { reflectance = 0.08 }) }
	end,

	-- A watering can with its cheeks full. What comes out is a rainbow.
	["painted/decor_can"] = star(function(make)
		local Shape = make.Shape
		local can = Bits.pot(Shape, {
			{ 0, 0 },
			{ 1.95, 0 },
			{ 2.2, 0.3 },
			{ 2.38, 1.1 },
			{ 2.3, 2 },
			{ 1.95, 2.8 },
			{ 1.72, 3.2 },
			{ 1.9, 3.45 },
			{ 1.72, 3.6 },
			{ 1.45, 3.3 },
			{ 1.5, 2.7 },
			{ 0, 2.6 },
		}, BLUE, 24, { smooth = 1 })
		can:Add(Shape.tube({ { 1.7, 0.9, 0 }, { 2.9, 1.7, 0 }, { 3.5, 3.1, 0 }, { 4, 4.2, 0 } }, function(t)
			return 0.66 - 0.32 * t
		end, { sides = 10, smooth = 2, colour = BLUE, soft = 180 }))
		-- The rose, and its holes in all colours.
		local rose = Bits.pot(
			Shape,
			{ { 0, 0.42 }, { 0.75, 0.36 }, { 1.05, 0.2 }, { 1, 0.02 }, { 0.42, -0.5 }, { 0, -0.5 } },
			GOLD,
			16
		)
		can:Add(rose:Turn(0, 0, -32), 4.2, 4.55, 0)
		can:Add(
			Shape.tube(
				{ { -1.75, 3, 0 }, { -2.7, 3.5, 0 }, { -3.5, 2.8, 0 }, { -3.2, 1.6, 0 }, { -2.2, 0.9, 0 } },
				0.31,
				{ sides = 8, smooth = 2, colour = ROSE, soft = 180 }
			)
		)
		local late = spill(Shape, 1.2, 0.16, RED, 2, 3):Move(4.1, 0, 1.4)
		late:Add(
			Shape.tube(
				Bits.ring(24, 2.3, true),
				0.17,
				{ closed = true, sides = 6, smooth = 0, colour = GOLD }
			),
			0,
			0.5,
			0
		)
		for i, colour in ALL do
			local a = i / 6 * 2 * math.pi
			late:Add(
				Bits.disc(Shape, 0.27, 0.27, colour, 8)
					:Turn(-90, 0, 0)
					:Move(math.cos(a) * 0.55, 0.45, math.sin(a) * 0.55)
					:Turn(0, 0, -32),
				4.2,
				4.55,
				0
			)
		end
		return paint(make, can, function(body, out)
			Bits.on(
				body,
				Bits.face(Shape, 2.2, { mood = "wow", iris = 0x4FBF8A, look = { 0.8, 0.6 }, cheeks = false }),
				0,
				2.05,
				out
			)
			for _, side in { -1, 1 } do
				-- Cheeks blown up with water.
				local z = body:Front(side * 1.28, 1.5) or 1.7
				out:Add(
					Shape.ball(Vector3.new(0.86, 0.72, 0.5), 2):Paint(0xFFA3C4):Soft(180),
					side * 1.28,
					1.5,
					z
				)
			end
			-- A daisy somebody painted on, and tufts that got a drop too much.
			for _, at in { { -1.75, 2.62, GOLD }, { 1.72, 2.62, ROSE } } do
				Bits.on(body, spark(Shape, 0.7, at[3], 0.08), at[1], at[2], out, 0.14)
			end
			out:Add(Bits.tuft(Shape, 1, GREEN, 6, 2), -2.5, 0, 1.5)
			out:Add(Bits.flower(Shape, 1, GOLD, ORANGE), 2.7, 0.05, 2.1)
		end, {
			strokes = 41,
			size = 0.24,
			drips = 2,
			late = late,
			keep = { { 0, 1.8, 2.3, 1.45 } },
			flow = function(_, _, _, nx, _, nz)
				return -nz, -0.35, nx
			end,
		})
	end),
	["painted/decor_rainbow"] = function(make)
		-- Springs from the origin towards +x and comes down there: six strokes of a brush that was not cleaned.
		local Shape = make.Shape
		local bow = Shape.new()
		for i, colour in ALL do
			local ladder = LADDER[colour]
			local r = 4.72 - i * 0.4
			local points = {}
			local short = 0.05 * ((i * 5) % 4)
			for k = 0, 12 do
				local a = math.pi - (k / 12 * (1 - short) + short * 0.3) * math.pi
				points[k + 1] = { 3.4 + math.cos(a) * r, math.sin(a) * r * 1.12, 0.06 * math.sin(i * 2 + k) }
			end
			local band = Shape.tube(points, function(t)
				return 0.25 * math.min(1, 0.4 + t * 6) * math.min(1, 0.2 + (1 - t) * 5)
			end, {
				sides = 6,
				smooth = 1,
				cap = "round",
				flat = 1.5,
				up = Vector3.zAxis,
				colour = colour,
				soft = 180,
			})
			band:Paint(function(x, y, _, _, _, _)
				local far = math.sqrt((x - 3.4) ^ 2 + (y / 1.12) ^ 2)
				return if far > r + 0.07 then ladder[3] elseif far < r - 0.1 then ladder[1] else colour
			end)
			bow:Add(band)
		end
		for i, at in { { 0.6, 4.6, 0.8 }, { 3.6, 5.6, 1 }, { 6.6, 4.4, 0.7 }, { 1.9, 1.6, 0.6 } } do
			bow:Add(
				spark(Shape, at[3], if i % 2 == 0 then GOLD else CREAM):Turn(0, 0, i * 25),
				at[1],
				at[2],
				0.28
			)
			bow:Add(
				spark(Shape, at[3], if i % 2 == 0 then GOLD else CREAM):Turn(0, 180, i * 25),
				at[1],
				at[2],
				-0.28
			)
		end
		return { make.Craft.piece(bow:Calm(0.35), "SmoothPlastic", { reflectance = 0.04 }) }
	end,

	-- A wall that wants to be thrown at.
	["painted/decor_wall"] = star(function(make)
		local Shape = make.Shape
		local wall = Shape.new()
		-- Five boards that do not quite line up.
		for i = 0, 4 do
			wall:Add(
				Shape.box(
					Vector3.new(9.1 + 0.16 * math.sin(i * 4), 1.28, 0.8),
					{ round = 0.16, steps = 1, colour = LINEN }
				):Turn(0, 0, 0.8 * math.sin(i * 7)),
				0.05 * math.sin(i * 3),
				1.4 + i * 1.31,
				0
			)
		end
		for _, side in { -1, 1 } do
			-- Posts that are pencils, points up.
			local tone = if side < 0 then GREEN else VIOLET
			wall:Add(Bits.post(Shape, { side * 4.75, 0, 0 }, { side * 4.75, 7.6, 0 }, 0.56, tone, 8))
			wall:Add(
				Bits.pot(Shape, { { 0, 0 }, { 0.56, 0 }, { 0.2, 0.95 }, { 0, 0.95 } }, 0xF3C78E, 8),
				side * 4.75,
				7.6,
				0
			)
			wall:Add(Bits.pot(Shape, { { 0, 0 }, { 0.24, 0 }, { 0, 0.6 } }, tone, 8), side * 4.75, 8.45, 0)
		end
		local late = Shape.new()
		for _, side in { -1, 1 } do
			-- Two pots that lost some on the way.
			local tone = if side < 0 then BLUE else ORANGE
			local pot = Bits.pot(Shape, {
				{ 0, 0 },
				{ 0.85, 0 },
				{ 0.92, 1.35 },
				{ 1.02, 1.45 },
				{ 0.9, 1.55 },
				{ 0, 1.42 },
			}, STEEL, 16)
			pot:Paint(function(x, y, z)
				local r = math.sqrt(x * x + z * z)
				return if y > 1.4 and r < 0.92 then LADDER[tone][3] else 0xE4EAF8
			end)
			for k = 0, 4 do
				local a = 0.5 + k * 0.52
				local long = 0.45 + 0.4 * (k * 7 % 3) / 2
				pot:Add(
					make.Craft.Details.drip(long, 0.13, tone, k):Soft(180),
					math.cos(a) * 0.98,
					1.5,
					math.sin(a) * 0.98
				)
			end
			pot:Add(spill(Shape, 1.35, 0.14, tone, side * 2, 2), 0, 0, 0.35)
			late:Add(pot, side * 3.3, 0, 1.7)
		end
		late:Add(brush(Shape, { 3.75, 3.4, 1.95 }, { 3.15, 0.6, 1.6 }, 0.24, RED, ORANGE, 7))
		return paint(make, wall, function(_, out)
			-- The target enjoys his job.
			for i, ring in { { 4.7, RED }, { 3.9, CREAM }, { 3.1, GOLD } } do
				out:Add(
					Bits.disc(Shape, ring[1], ring[1], ring[2], 32, LADDER[ring[2]][3]),
					0,
					4.1,
					0.45 + 0.03 * i
				)
			end
			out:Add(
				Bits.face(
					Shape,
					2.15,
					{ mood = "tongue", iris = 0xE0702E, cheeks = 0xFF8F7A, look = { 0, -0.2 } }
				),
				0,
				4.25,
				0.58
			)
			-- Everybody hits the wood beside him: small dots, and one brush that stuck.
			for i, at in
				{ { -2.7, 2.4, VIOLET }, { 3.3, 4.2, ROSE }, { -3.7, 3.9, GREEN }, { 2.2, 6.4, BLUE } }
			do
				out:Add(Bits.disc(Shape, 0.55, 0.5, at[3], 10), at[1], at[2], 0.5)
				out:Add(Bits.disc(Shape, 0.2, 0.55, at[3], 8), at[1] + 0.03 * i, at[2] - 0.42, 0.5)
			end
			out:Add(brush(Shape, { -1.7, 7, 2.4 }, { -1.95, 6.1, 0.4 }, 0.2, BLUE, RED, 7))
		end, {
			unit = 8,
			hollow = 0.05,
			contact = 0.03,
			strokes = 61,
			size = 0.18,
			drips = 3,
			late = late,
			seed = 4,
			keep = { { 0, 4.1, 0.4, 2.7 } },
			where = function(x, _, _, _, _, nz)
				return nz > 0.4 and math.abs(x) < 3.7
			end,
			tone = function(x, y)
				if math.abs(x) > 4.3 then
					return nil
				end
				local at = math.noise(x * 0.5, y * 0.5, 3)
				return if at > 0.24 then GOLD elseif at < -0.3 then ROSE else LINEN
			end,
			flow = function(x)
				if math.abs(x) > 4.3 then
					return 0, 1, 0.1
				end
				return 1, 0.12 * math.sin(x), 0
			end,
		})
	end),
	["painted/decor_splat"] = function(make)
		-- A splat, flat, facing +z; tinted. Round arms, a long one that ran down.
		local Shape = make.Shape
		local out = Shape.new()
		local middle = out:Vertex(0, 0, 0.17)
		local rows = { {}, {}, {} }
		local count = 40
		for i = 1, count do
			local a = i / count * 2 * math.pi
			local arm = math.max(0, math.sin(a * 5 + 0.6 * math.sin(a * 2))) ^ 1.6
			local r = 0.62 + (0.36 + 0.2 * math.sin(a * 3 + 1)) * arm
			local c, s = math.cos(a), math.sin(a)
			rows[1][i] = out:Vertex(c * r * 0.6, s * r * 0.6, 0.15)
			rows[2][i] = out:Vertex(c * r * 0.92, s * r * 0.92, 0.1)
			rows[3][i] = out:Vertex(c * r, s * r, 0)
		end
		for i = 1, count do
			local n = i % count + 1
			out:Triangle(middle, rows[1][i], rows[1][n], SNOW, 0, 0)
			out:Quad(rows[1][i], rows[2][i], rows[2][n], rows[1][n], SNOW, 0, 0)
			out:Quad(rows[2][i], rows[3][i], rows[3][n], rows[2][n], 0xD8D8D8, 0, 0)
		end
		out:Add(Shape.tube({ { -0.15, -0.35, 0.03 }, { -0.17, -1, 0.05 }, { -0.16, -1.5, 0.05 } }, function(t)
			return 0.13 - 0.05 * math.sin(t * math.pi) + 0.03 * t
		end, { sides = 6, smooth = 1, cap = "round", colour = 0xF2F2F2 }))
		for i, at in
			{ { 1.12, 0.75, 0.2 }, { -1.15, 0.5, 0.26 }, { 0.75, -1.05, 0.17 }, { -0.7, 1.12, 0.15 } }
		do
			out:Add(
				Shape.ball(Vector3.new(at[3], at[3], 0.14), 1):Paint(SNOW),
				at[1],
				at[2],
				0.03 + 0.002 * i
			)
		end
		out:Add(Bits.disc(Shape, 0.14, 0.34, SNOW, 7):Turn(0, 0, -40), -0.28, 0.3, 0.19)
		return { make.Craft.piece(out:Soft(180), "SmoothPlastic", { reflectance = 0.08 }) }
	end,

	-- A piece of the night that turns, and lifts whatever steps into it. A village sleeps under it.
	["painted/decor_swirl"] = star(function(make)
		local Shape = make.Shape
		local hill = Bits.pot(
			Shape,
			{ { 0, 0.95 }, { 1.6, 0.9 }, { 3, 0.72 }, { 4, 0.42 }, { 4.5, 0 }, { 0, 0 } },
			NIGHT,
			32,
			{
				smooth = 1,
				wave = function(a)
					return 1 + 0.04 * math.sin(a * 5 + 1)
				end,
			}
		)
		-- A cypress, dark and alive.
		hill:Add(
			Bits.pot(
				Shape,
				{ { 0, 0 }, { 0.5, 0.1 }, { 0.68, 0.9 }, { 0.5, 1.9 }, { 0.2, 2.8 }, { 0, 3.3 } },
				GREEN,
				10,
				{ smooth = 1 }
			):Bend(10, 0),
			-3.3,
			0.4,
			1.5
		)
		-- In the middle of the village the watchtower: the winds are wound around it, on its top the moon lies down to sleep.
		hill:Add(Bits.open(Shape, {
			{ 1, 0.7 },
			{ 0.78, 1.6 },
			{ 0.62, 3.4 },
			{ 0.56, 5 },
			{ 0.62, 5.5 },
			{ 1, 5.95, true },
			{ 1.05, 6.3, true },
			{ 0.85, 6.35 },
			{ 0, 6.2 },
		}, VIOLET, 14, 0))
		local late = Shape.new()
		for i, y in { 1.75, 3.1, 4.4 } do
			for turn = 0, 1 do
				local a = i * 0.9 + turn * math.pi
				local r = ({ 0.81, 0.69, 0.63 })[i]
				late:Add(
					Bits.disc(Shape, 0.36, 0.52, 0xFFE27A, 10):Turn(-5, 90 - math.deg(a), 0),
					math.cos(a) * r,
					y,
					math.sin(a) * r
				)
			end
		end
		-- Houses with one light on; one of them has a tower.
		for i, a in { 0.55, 1.05, 2.1, 3.6, 5.3 } do
			local house = Shape.box(
				Vector3.new(0.85, 0.75, 0.75),
				{ colour = ({ CREAM, 0xF7C9A8, 0xC9D8FF })[i % 3 + 1] }
			):Move(0, 0.37, 0)
			house:Add(
				Shape.slab(
					{ { -0.62, 0 }, { 0.62, 0 }, { 0, 0.62 } },
					0.95,
					{ colour = if i % 2 == 0 then RED else ORANGE }
				),
				0,
				0.72,
				0
			)
			if i == 2 then
				house:Add(Shape.box(Vector3.new(0.4, 1.7, 0.4), { colour = CREAM }), 0.55, 0.85, 0)
				house:Add(
					Bits.pot(Shape, { { 0, 0 }, { 0.34, 0 }, { 0, 0.9 } }, BLUE, 4):Turn(0, 45, 0),
					0.55,
					1.7,
					0
				)
			end
			house:Add(Bits.disc(Shape, 0.26, 0.34, 0xFFE27A, 8), -0.16, 0.38, 0.39)
			house:Add(Bits.disc(Shape, 0.2, 0.44, 0x7A4A5C, 8), 0.2, 0.22, 0.39)
			late:Add(house:Turn(0, 90 - math.deg(a), 0), math.cos(a) * 3.5, 0.5, math.sin(a) * 3.5)
		end
		return paint(make, hill, function(_, out)
			for i = 0, 7 do
				local a = i * 0.83 + 0.2
				local r = 2.2 + 0.5 * (i % 3)
				out:Add(
					spark(Shape, 0.55 + 0.16 * (i % 3), GOLD):Turn(-82, i * 40, 0),
					math.cos(a) * r,
					1.02 - 0.06 * r,
					math.sin(a) * r
				)
			end
			out:Add(Bits.tuft(Shape, 0.8, 0x3E8F62, 5, 1), 4.2, 0, 1.8)
		end, {
			unit = 8,
			strokes = 65,
			size = 0.17,
			late = late,
			-- The tower stays clean: its strokes would stick out at the windows.
			where = function(x, y, z)
				return y < 1.05 or x * x + z * z > 1.8
			end,
			curl = 0.7,
			flow = function(x, y, z, _, ny)
				if x < -2.4 and y > 1.1 then
					return 0.4 * z, 1, 0
				end
				return whirl(0, 0, 0.12)(x, y, z + (if ny > 2 then 1 else 0))
			end,
		})
	end),
	["painted/decor_swirl_arm"] = function(make)
		-- Turns around y at the origin: winds of the starry night, each three strokes wide, stars caught in them, the moon on top.
		local Shape = make.Shape
		local sky = Shape.new()
		for k, tones in
			{
				{ 0x72B7FF, 0x3F86EA, 0xC4E6FF },
				{ 0xFFE27A, 0xFBCB4B, 0xF7933F },
				{ 0x6B8FF0, 0x4C5FD8, 0xBB95F7 },
			}
		do
			-- Up from the grass between the houses, once around the tower, to its top. No end of it hangs in the air.
			local function wind(t, out)
				local a = k * 2.1 + t * 5
				local r = 3.75 - 3.15 * t ^ 0.8 + 0.3 * math.sin(t * math.pi) + (out or 0)
				return math.cos(a) * r, -0.42 + 5.5 * t ^ 1.15, math.sin(a) * r, a
			end
			for lane = -1, 1 do
				local points = {}
				for i = 0, 13 do
					local t = i / 13
					local x, y, z = wind(t)
					points[i + 1] = {
						x,
						y + lane * 0.4 * math.sin(math.min(1, 0.16 + t * 2) * math.pi / 2) * (1 - 0.45 * t),
						z,
					}
				end
				sky:Add(Shape.tube(points, function(t)
					return 0.3 * math.min(1, 0.45 + 2.6 * t) * (1 - 0.45 * t)
				end, { sides = 5, smooth = 1, cap = "flat", colour = tones[lane + 2], soft = 180 }))
			end
			for i, t in { 0.3, 0.6 } do
				local x, y, z, a = wind(t, 0.3)
				sky:Add(
					spark(Shape, 1.2 - 0.22 * i, if k == 2 then CREAM else GOLD):Turn(0, 90 - math.deg(a), 0),
					x,
					y,
					z
				)
			end
		end
		-- The moon sleeps through all of it, on the tower, in a nightcap, a face to each side.
		local moon = Shape.ball(2.3, 4):Paint(0xFFE9A6)
		local nap = Shape.new()
		-- Shut eyes without lashes: from afar those are a tangle.
		for _, side in { -1, 1 } do
			Bits.on(moon, Bits.arc(Shape, 0.62, -0.26, 0.065), side * 0.42, 0.14, nap, 0.09, true)
			Bits.on(moon, Bits.disc(Shape, 0.36, 0.24, 0xFF9F86, 10), side * 0.7, -0.24, nap, 0.05, true)
		end
		Bits.on(moon, Bits.arc(Shape, 0.5, -0.2, 0.06), 0, -0.36, nap, 0.09, true)
		Bits.on(moon, Bits.disc(Shape, 0.34, 0.3, 0xF2CE74, 8), -0.72, 0.52, nap, 0.03)
		Bits.on(moon, Bits.disc(Shape, 0.22, 0.2, 0xF2CE74, 7), 0.5, -0.72, nap, 0.03)
		nap:Add(nap:Clone():Turn(0, 180, 0))
		moon:Add(nap)
		moon:Add(
			Shape.tube({ { 0.1, 0.72, 0 }, { 0.35, 1.5, 0 }, { 1.05, 1.75, 0 }, { 1.4, 1.2, 0 } }, function(t)
				return 0.86 * (1 - t) ^ 0.9 + 0.06
			end, { sides = 7, smooth = 1, cap = "flat", colour = BLUE, soft = 180 })
		)
		moon:Add(Shape.ball(0.42, 1):Soft(180):Paint(SNOW), 1.42, 1.1, 0)
		sky:Add(moon:Turn(0, 0, 6), 0, 6.4, 0)
		return {
			make.Craft.piece(sky:Calm(0.25), "SmoothPlastic", { transparency = 0.04, reflectance = 0.03 }),
		}
	end,

	-- A golden frame. Stand behind it and you are a masterpiece.
	["painted/decor_frame"] = star(function(make)
		local Shape = make.Shape
		local frame = Shape.new()
		-- The mouldings: a thick outer one, a fine inner one.
		local function ring(w, h, y, r, z, colour, sides)
			local line = Shape.Outline.rect(w, h, 0.7, 3)
			local points = {}
			for i, p in line do
				-- Long sides in short pieces, or no stroke finds its place on them.
				local q = line[i % #line + 1]
				local far = math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2)
				local parts = if sides > 6 and far > 2 then 6 else 1
				for k = 0, parts - 1 do
					table.insert(
						points,
						{ p[1] + (q[1] - p[1]) * k / parts, y + p[2] + (q[2] - p[2]) * k / parts, z }
					)
				end
			end
			return Shape.tube(
				points,
				r,
				{ closed = true, sides = sides, smooth = 0, colour = colour, soft = 100 }
			)
		end
		frame:Add(ring(7.9, 7.9, 4.75, 0.66, 0, GOLD, 8))
		local late = ring(6.7, 6.7, 4.75, 0.17, 0.3, RED, 6)
		late:Add(ring(8.9, 8.9, 4.75, 0.2, 0.05, 0xF7B23C, 6))
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				-- A shell of paint on each corner, and two curls that run from it.
				local cx, cy = sx * 3.85, 4.75 + sy * 3.85
				frame:Add(Shape.ball(Vector3.new(1.75, 1.75, 1.35), 3):Paint(GOLD), cx, cy, 0.05)
				late:Add(
					spark(Shape, 1.15, if sx * sy > 0 then ROSE else BLUE, 0.2):Turn(0, 0, 20),
					cx,
					cy,
					0.7
				)
				for way = 0, 1 do
					local curl = {}
					for i = 0, 9 do
						local t = i / 9
						local a = t * 5.2
						local r = 0.62 * (1 - 0.72 * t)
						curl[i + 1] =
							{ 2.05 - 1.2 * (1 - t) ^ 2 - math.cos(a) * r + 0.3, math.sin(a) * r + 0.12, 0.62 }
					end
					local arm = Shape.tube(curl, function(t)
						return 0.24 - 0.1 * t
					end, { sides = 6, smooth = 1, cap = "round", colour = 0xFFD75A, soft = 180 })
					if way == 1 then
						arm:Turn(0, 0, 90):Scale(-1, 1, 1)
					end
					late:Add(arm:Scale(-sx, -sy, 1), cx, cy, 0)
				end
			end
		end
		frame:Add(Shape.ball(Vector3.new(3, 2.3, 1.4), 4):Paint(GOLD), 0, 9.05, 0.1)
		-- Feathers of paint behind the head, a plate with a star below.
		for i = -2, 2 do
			late:Add(
				leaf(Shape, 1.75 - 0.18 * math.abs(i), 0.85, ({ BLUE, ROSE, RED, ROSE, BLUE })[i + 3], -0.05):Turn(
					0,
					0,
					-i * 30
				),
				i * 0.55,
				9.35 - 0.1 * i * i,
				-0.1
			)
		end
		late:Add(
			Shape.slab(
				Shape.Outline.rect(2.5, 0.8, 0.25, 3),
				0.3,
				{ round = 0.08, steps = 1, colour = CREAM }
			),
			0,
			0.85,
			0.7
		)
		for i = -1, 1 do
			late:Add(spark(Shape, 0.52, if i == 0 then RED else GOLD, 0.06), i * 0.66, 0.85, 0.87)
		end
		return paint(make, frame, function(body, out)
			Bits.on(
				body,
				Bits.face(
					Shape,
					1.75,
					{ mood = "smirk", brows = true, look = { 0, -0.7 }, iris = 0x8A5BE8, cheeks = 0xFF9A6E }
				),
				0,
				9,
				out,
				0.06
			)
		end, {
			unit = 8,
			strokes = 46,
			size = 0.17,
			drips = 4,
			late = late,
			drip = function(x, y, _, _, ny)
				return ny < -0.5 and y > 7 and math.abs(x) < 3
			end,
			keep = { { 0, 9, 0.8, 1.2 } },
			flow = function(x, y, _, nx, ny, nz)
				if math.abs(y - 4.75) > math.abs(x) then
					return 1, 0.4 * nz, -0.4 * ny
				end
				return 0.4 * nz, 1, -0.4 * nx
			end,
		})
	end),

	-- A tube of paint. Sit on it, and it does what tubes do. It knows.
	["painted/decor_tube"] = star(function(make)
		local Shape = make.Shape
		-- Stands on its nozzle, tail up.
		local tube = Shape.sheet(1, 1, {
			cells = { 28, 9 },
			colour = STEEL,
			at = function(u, v)
				local a = u * 2 * math.pi
				local flat = v ^ 1.8
				local dent = 1
					- 0.09 * math.exp(-((v - 0.42) * 7) ^ 2)
					- 0.05 * math.exp(-((v - 0.75) * 9) ^ 2)
				return math.cos(a) * (1.95 + 0.55 * flat) * dent,
					1.8 + v * 5.5,
					math.sin(a) * 1.95 * (1 - 0.93 * flat) * dent
			end,
		})
		if tube:Volume() < 0 then
			tube:Flip()
		end
		-- The label: rose, with a cream band on each side.
		local f = tube.f
		for t = 1, #f, 3 do
			local y = (tube.y[f[t]] + tube.y[f[t + 1]] + tube.y[f[t + 2]]) / 3
			local tone = if y > 2.4 and y < 6.05 then ROSE else STEEL
			tube.c[t], tube.c[t + 1], tube.c[t + 2] = tone, tone, tone
		end
		tube:Add(
			Bits.pot(
				Shape,
				{ { 0, 1.95 }, { 1.94, 1.84 }, { 1.7, 1.5 }, { 0.95, 1.1 }, { 0.95, 0.45 }, { 0, 0.45 } },
				STEEL,
				24,
				{ smooth = 0 }
			)
		)
		-- The tail, folded over twice.
		tube:Add(
			Shape.box(Vector3.new(5.2, 0.75, 0.75), { round = 0.24, steps = 1, colour = STEEL }),
			0,
			7.35,
			0.05
		)
		local late = Shape.new()
		for i, colour in { ROSE, GOLD, BLUE } do
			late:Add(Bits.disc(Shape, 0.52, 0.52, colour, 12), -0.75 + (i - 1) * 0.75, 7.35, 0.45)
		end
		-- Arms up, hands wide open: hooray, a rocket!
		for _, side in { -1, 1 } do
			late:Add(Shape.tube({
				{ side * 1.75, 3.1, 0.3 },
				{ side * 2.75, 3.3, 0.75 },
				{ side * 3.15, 4.3, 0.95 },
				{ side * 3, 5.1, 0.95 },
			}, 0.23, { sides = 7, smooth = 2, cap = "round", colour = STEEL, soft = 180 }))
			local hand = Shape.ball(Vector3.new(0.92, 0.95, 0.5), 2):Paint(CREAM)
			for i = -1, 1 do
				hand:Add(
					Shape.ball(Vector3.new(0.32, 0.72, 0.34), 1):Paint(CREAM):Turn(0, 0, -i * 24),
					i * 0.32,
					0.58 - 0.08 * i * i,
					0
				)
			end
			hand:Add(
				Shape.ball(Vector3.new(0.32, 0.62, 0.34), 1):Paint(CREAM):Turn(0, 0, side * 66),
				-side * 0.55,
				0.06,
				0
			)
			hand:Add(Bits.disc(Shape, 0.4, 0.42, 0xFFB9A8, 10), 0, -0.02, 0.27)
			late:Add(hand:Soft(180):Turn(0, 0, side * -10), side * 2.98, 5.45, 0.95)
		end
		return paint(make, tube, function(body, out)
			Bits.on(
				body,
				Bits.face(Shape, 2.35, {
					mood = "laugh",
					open = true,
					brows = true,
					look = { 0, 0.5 },
					cheeks = 0xFFB3C8,
					iris = 0x4C79DE,
				}),
				0,
				4.5,
				out
			)
		end, {
			strokes = 43,
			unit = 6,
			size = 0.21,
			drips = 3,
			late = late,
			keep = { { 0, 4.6, 1.8, 1.7 }, { 0, 3.8, 2, 1.3 } },
			where = function(_, y)
				return y < 6.5 -- above it is folded flat
			end,
			flow = function(_, _, _, nx, _, nz)
				return -nz, -0.25, nx
			end,
		})
	end),
	["painted/decor_tube_foot"] = function(make)
		-- What came out so far.
		local Shape = make.Shape
		local foot = spill(Shape, 3.3, 0.5, ROSE, 3, 6)
		foot:Add(
			Bits.pot(
				Shape,
				{ { 0, 1.05 }, { 0.9, 0.95 }, { 1.55, 0.6 }, { 2, 0.25 } },
				ROSE,
				20,
				{ open = true }
			)
		)
		return paint(make, foot, function(_, out)
			out:Add(Bits.flower(Shape, 0.9, GOLD), -2.5, 0.05, 2.6)
			out:Add(Bits.tuft(Shape, 0.8, GREEN, 5, 2), 3.1, 0, 1.6)
		end, { strokes = 31, size = 0.24, unit = 4.4, wet = 0.08, flow = whirl(0, 0, 0.1) })
	end,

	-- A chameleon who wants to look like you.
	["painted/decor_chameleon"] = function(make)
		-- White where he takes the colour of others.
		local Shape = make.Shape
		local body = Shape.puff({
			{ 0, 2.45, -1, 1.55 },
			{ 0, 2.35, -2.5, 1 },
			{ 0, 3.1, 1.45, 1.42 },
			{ 0, 2.75, 2.6, 0.95 },
			{ 0, 4.25, 0.7, 0.75 },
		}, { detail = 6, blend = 0.35 })
		body:Paint(SNOW)
		-- The tail: a spiral like a sweet.
		local tail = {}
		for i = 0, 15 do
			local t = i / 15
			local a = -0.5 + t * 9.2
			local r = 1.45 * (1 - 0.8 * t)
			tail[i + 1] = { 0.25 * t, 3 - math.cos(a) * r - 0.1, -3.7 - math.sin(a) * r }
		end
		body:Add(Shape.tube(tail, function(t)
			return 0.6 - 0.36 * t
		end, { sides = 8, smooth = 1, cap = "round", colour = SNOW, soft = 180 }))
		for _, side in { -1, 1 } do
			for _, z in { -1.7, 1 } do
				body:Add(Shape.tube({
					{ side * 0.95, 2.4, z },
					{ side * 1.8, 1.9, z + 0.2 },
					{ side * 1.5, 0.95, z + 0.35 },
					{ side * 0.75, 0.5, z + 0.35 },
				}, function(t)
					return 0.42 - 0.08 * t
				end, { sides = 7, smooth = 1, cap = "round", colour = SNOW, soft = 180 }))
				for toe = -1, 1, 2 do
					body:Add(
						Shape.ball(Vector3.new(0.9, 0.4, 0.4), 1)
							:Paint(SNOW)
							:Soft(180)
							:Turn(0, toe * 20 * side, side * 28),
						side * 0.55,
						0.62,
						z + 0.35 + toe * 0.24
					)
				end
			end
		end
		-- A crest of brush tips along the back.
		for i = 0, 6 do
			local z = 1.1 - i * 0.62
			local top = body:Top(0, z) or 4
			body:Add(
				Bits.pot(
					Shape,
					{ { 0, 0.75 - 0.06 * i }, { 0.2, 0.3 }, { 0.26, -0.15 } },
					SNOW,
					6,
					{ smooth = 0, open = true }
				):Turn(-24, 0, 0),
				0,
				top,
				z
			)
		end
		return paint(make, body, function(canvas, out)
			-- Rings on the sides, like somebody tried a brush there.
			for _, side in { -1, 1 } do
				for i, at in { { -1.9, 2.6, 0.75 }, { -0.7, 3.1, 1 }, { 0.3, 2.3, 0.7 } } do
					local spot = Bits.disc(Shape, at[3], at[3], 0x9C9C9C, 14)
					spot:Add(Bits.disc(Shape, at[3] * 0.6, at[3] * 0.6, SNOW, 12), 0, 0, 0.03)
					local turned = canvas:Clone():Turn(0, -side * 90, 0)
					local into = Shape.new()
					Bits.on(turned, spot, -side * at[1] * -1, at[2], into, 0.12)
					out:Add(into:Turn(0, side * 90, 0))
					if i == 3 then
						break
					end
				end
			end
		end, {
			unit = 7,
			strokes = 21,
			size = 0.2,
			flow = function(_, _, _, nx, ny, nz)
				return 0.3 * ny, 0.3 * nz - 0.2 * nx, 1 - 0.6 * math.abs(nz)
			end,
			keep = { { 0, 2.9, 3, 1.1 }, { 1.3, 3.6, 2, 0.8 }, { -1.3, 3.6, 2, 0.8 } },
		})
	end,
	["painted/decor_chameleon_face"] = function(make)
		-- The parts that keep their colour: turrets of eyes, a grin, a tongue with its catch, the branch.
		local Shape = make.Shape
		local branch = Shape.tube({
			{ 0.4, 0.3, -4.3 },
			{ 0.15, 0.2, -2 },
			{ -0.1, 0.3, 0.5 },
			{ 0.1, 0.2, 2.6 },
			{ -0.4, 0.5, 4.5 },
		}, function(t)
			return 0.5 - 0.12 * t
		end, { sides = 9, smooth = 2, cap = "round", colour = WOOD, soft = 180 })
		branch:Add(Shape.tube({ { 0.1, 0.25, 2.4 }, { 0.9, 0.7, 3 }, { 1.2, 1.5, 3.2 } }, function(t)
			return 0.26 - 0.1 * t
		end, { sides = 6, smooth = 1, cap = "round", colour = WOOD, soft = 180 }))
		local late = Shape.new()
		for i, at in
			{
				{ 1.2, 1.4, 3.2, 20, 30 },
				{ 1.1, 1.1, 3.1, 100, 60 },
				{ -0.4, 0.6, 4.4, -60, 40 },
				{ 0.4, 0.5, -4.1, 200, 50 },
				{ 0.3, 0.5, -3.8, 120, 65 },
			}
		do
			late:Add(
				leaf(Shape, 1.35 - 0.1 * (i % 2), 0.8, GREEN, 0.25):Turn(at[5], at[4], 0),
				at[1],
				at[2],
				at[3]
			)
		end
		late:Add(Bits.flower(Shape, 0.95, ROSE), 1.2, 1.6, 3.2)
		-- One eye looks at you. The other keeps watch.
		for _, side in { -1, 1 } do
			local turret = Bits.pot(
				Shape,
				{ { 0, 0.76 }, { 0.54, 0.73 }, { 0.7, 0.48 }, { 0.88, 0.12 }, { 0.95, -0.2 } },
				GOLD,
				16,
				{ smooth = 0, open = true }
			)
			local f = turret.f
			for t = 1, #f, 3 do
				local y = (turret.y[f[t]] + turret.y[f[t + 1]] + turret.y[f[t + 2]]) / 3
				local tone = if y > 0.5 then 0xFFE27A elseif y > 0.25 then GOLD else ORANGE
				turret.c[t], turret.c[t + 1], turret.c[t + 2] = tone, tone, tone
			end
			turret:Soft(180):Turn(90, 0, 0)
			turret:Add(
				Bits.eye(
					Shape,
					0.82,
					{ look = if side < 0 then { 0.2, 0.1 } else { 0.9, 0.7 }, iris = 0xD0439A }
				),
				0,
				0,
				0.76
			)
			late:Add(turret:Turn(0, side * (if side < 0 then 44 else 62), 0), side * 1.12, 3.75, 1.95)
		end
		late:Add(
			Bits.line(Shape, {
				{ -1.2, 0.45, -0.75 },
				{ -0.7, 0.08, -0.12 },
				{ 0, -0.06, 0.12 },
				{ 0.7, 0.08, -0.12 },
				{ 1.2, 0.45, -0.75 },
			}, 0.13),
			0,
			2.62,
			3.36
		)
		-- His tongue has caught a drop of paint, and will not let go.
		late:Add(
			Shape.tube(
				{ { 0.1, 2.5, 3.3 }, { 0.25, 1.9, 4 }, { 0.55, 1.7, 4.6 }, { 0.75, 2.15, 4.95 } },
				0.13,
				{ sides = 6, smooth = 2, cap = "round", colour = 0xFF7F96, soft = 180 }
			)
		)
		late:Add(Shape.ball(Vector3.new(0.6, 0.6, 0.6), 2):Paint(BLUE):Soft(180), 0.8, 2.4, 5)
		late:Add(Bits.disc(Shape, 0.1, 0.16, INK, 7), 0.7, 2.46, 5.31)
		late:Add(Bits.disc(Shape, 0.1, 0.16, INK, 7), 0.92, 2.46, 5.3)
		return paint(make, branch, nil, {
			strokes = 19,
			unit = 5,
			size = 0.22,
			late = late,
			flow = function(_, _, _, nx, ny)
				return 0.2 * ny, -0.2 * nx, 1
			end,
		})
	end,

	-- Three sunflowers who know one song.
	["painted/decor_sunpot"] = star(function(make)
		local Shape = make.Shape
		-- The vase from the famous picture: gold above, blue below, a line between.
		local vase = Bits.pot(Shape, {
			{ 0, 0 },
			{ 2.2, 0 },
			{ 2.5, 0.25 },
			{ 3.05, 1 },
			{ 3.2, 1.7 },
			{ 2.95, 2.35 },
			{ 2.45, 2.8 },
			{ 2.6, 3.1 },
			{ 2.3, 3.15 },
			{ 2.1, 2.7 },
			{ 0, 2.6 },
		}, BLUE, 28, { smooth = 1 })
		vase:Split(function(_, y)
			return y - 2.05
		end, GOLD)
		local late =
			Shape.tube(Bits.ring(28, 3.16, true), 0.1, { closed = true, sides = 5, smooth = 0, colour = RED })
				:Move(0, 2.05, 0)
		for i, at in { { -2.1, 5.6 }, { 0.2, 8 }, { 2.4, 4.8 } } do
			local x, y = at[1], at[2]
			late:Add(
				Shape.tube(
					{ { x * 0.25, 2.5, 0 }, { x * 0.6, 2.6 + (y - 2.6) * 0.45, -0.15 }, { x, y, 0.05 } },
					0.24,
					{ sides = 7, smooth = 2, colour = GREEN, soft = 180 }
				):Paint(function(_, _, _, nx, ny, _, colour)
					return Shape.Colour.mix(
						colour,
						LADDER[GREEN][if nx - ny < 0 then 3 else 1],
						0.7 * math.abs(nx - 0.3 * ny)
					)
				end)
			)
			for k = 0, 1 do
				local t = 0.32 + 0.2 * k
				late:Add(
					leaf(Shape, 1.9 - 0.25 * k, 1.05, GREEN, 0.35):Turn(
						24,
						0,
						if (k + i) % 2 == 0 then 72 else -72
					),
					x * (0.3 + 0.7 * t),
					2.6 + (y - 2.6) * t,
					0.1
				)
			end
		end
		return paint(make, vase, function(body, out)
			Bits.on(body, Bits.face(Shape, 2.4, { mood = "sleep", cheeks = 0xFF9A6E }), 0, 1.2, out)
			-- One petal fell. Nobody saw it.
			out:Add(leaf(Shape, 1.2, 0.7, GOLD, 0.2):Turn(-86, 30, 0), 2.6, 0.12, 3)
			out:Add(leaf(Shape, 1.1, 0.6, ORANGE, 0.2):Turn(-86, 100, 0), 3.3, 0.12, 2.2)
			out:Add(Bits.tuft(Shape, 0.9, GREEN, 6, 3), -2.9, 0, 1.6)
		end, {
			unit = 6.4,
			strokes = 53,
			size = 0.2,
			drips = 2,
			late = late,
			keep = { { 0, 1.5, 3, 1.35 } },
			where = function(x, y, z)
				return math.abs(y - 2.05) > 0.2 and (y < 2.7 or x * x + z * z > 4.2)
			end,
			flow = function(_, y, _, nx, _, nz)
				return -nz, 0.2 * math.sin(y * 3), nx
			end,
		})
	end),
	["painted/decor_sunflower"] = function(make)
		-- The head, looking along +z.
		local Shape = make.Shape
		local head = Shape.new()
		for ring = 0, 1 do
			Bits.around(13, function(a, i)
				local long = 1.75 - 0.2 * ring + 0.14 * math.sin(i * 5)
				head:Add(
					leaf(Shape, long, 0.92, if (i + ring) % 3 == 0 then ORANGE else GOLD, 0.12 - 0.3 * ring):Turn(
						-8 + 14 * ring,
						0,
						math.deg(a) - 90
					),
					math.cos(a) * 0.98,
					math.sin(a) * 0.98,
					-0.05 - 0.2 * ring
				)
			end, ring * math.pi / 13)
		end
		-- The disc: rings of seeds, two browns, around a warm middle.
		local heart = Bits.pot(Shape, {
			{ 0, 0.56 },
			{ 0.55, 0.54 },
			{ 0.9, 0.44 },
			{ 1.14, 0.22 },
			{ 1.22, -0.05 },
			{ 0.9, -0.3 },
			{ 0, -0.34 },
		}, 0xB56A3A, 24, { smooth = 0 })
		local f = heart.f
		for t = 1, #f, 3 do
			local x = (heart.x[f[t]] + heart.x[f[t + 1]] + heart.x[f[t + 2]]) / 3
			local z = (heart.z[f[t]] + heart.z[f[t + 1]] + heart.z[f[t + 2]]) / 3
			local r, k = math.sqrt(x * x + z * z), math.floor((math.atan2(z, x) / math.pi + 1) * 12)
			local tone = if r < 0.86
				then 0xD98A4C
				elseif (k + (if r > 1.03 then 1 else 0)) % 2 == 0 then 0x8A4630
				else 0xC4743C
			heart.c[t], heart.c[t + 1], heart.c[t + 2] = tone, tone, tone
		end
		head:Add(heart:Turn(90, 0, 0))
		Bits.on(head, Bits.face(Shape, 1.5, { mood = "laugh", cheeks = 0xFF9A7A }), 0, 0.06, head, 0.05)
		-- A bee has fallen asleep on it? No: a drop of paint that would like to be one.
		local bee = Shape.ball(Vector3.new(0.5, 0.36, 0.36), 2):Paint(GOLD)
		for i = 1, #bee.f, 3 do
			local x = (bee.x[bee.f[i]] + bee.x[bee.f[i + 1]] + bee.x[bee.f[i + 2]]) / 3
			if math.abs(x) < 0.09 then
				bee.c[i], bee.c[i + 1], bee.c[i + 2] = INK, INK, INK
			end
		end
		head:Add(bee:Soft(180):Turn(0, 0, 24), 0.95, 1.15, 0.42)
		return { make.Craft.piece(head, "SmoothPlastic", { reflectance = 0.02 }) }
	end,
}
