-- The inside of the quilt of Plush Hills (system plush, Lining): padded walls with the warm light of outside between the pads, a pocket with
-- its mouth open, the knot that shuts the way, and lint. All stand on 0 and look at +z; walls meet edge to edge every 60 studs.
local RED, DEEP, WARM = 0xC23A4A, 0x7E1D30, 0xFF9A5C
local CREAM, SKY, BUTTER, CORAL, INK = 0xFFF0D6, 0x7CC8EE, 0xFFD66B, 0xFF7F6E, 0x4A2238
local GLOW = 0xFFB066
local TAU = 2 * math.pi
local sin, cos, abs = math.sin, math.cos, math.abs

local WIDE, HIGH = 60, 44
local ACROSS, UP = 4, 3 -- pads
local PAD_X, PAD_Y = WIDE / ACROSS, HIGH / UP

local function cloth(make, shape: any): any
	shape:Shade({
		top = 0.1,
		bottom = 0.1,
		hollow = 0.45,
		contact = 0.12,
		edge = 0.05,
		fall = 0.05,
		warm = 0.4,
	})
	return { make.Craft.piece(shape, "Snow") }
end

local function light(make, shape: any): any
	return { make.Craft.piece(shape, "Neon", { light = true }) }
end

-- One fat stitch from a to b.
local function stitch(Shape, a: { number }, b: { number }, rise: number, thick: number, colour: number): any
	local x, y, z = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 + rise
	return Shape.tube(
		{ a, { x, y, z }, b },
		{ thick * 0.55, thick, thick * 0.55 },
		{ sides = 5, smooth = 1, colour = colour, soft = 180 }
	)
end

local function button(Shape, size: number, colour: number): any
	local out = Shape.lathe(
		{ { 0, 0.14 }, { 0.3, 0.16 }, { 0.4, 0.24 }, { 0.5, 0.14 }, { 0.48, 0 } },
		{ sides = 14, smooth = 1, colour = colour, open = true }
	):Scale(size)
	for i = 0, 3 do
		local a = (i + 0.5) / 4 * TAU
		out:Add(
			Shape.lathe({ { 0, 0.03 }, { 0.06, 0 } }, { sides = 6, colour = INK, open = true }):Scale(size),
			cos(a) * size * 0.14,
			size * 0.15,
			sin(a) * size * 0.14
		)
	end
	return out:Turn(90, 0, 0)
end

return {
	["plush/lining_wall"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function depth(x: number, y: number): number
				local px, py = abs(sin((x + WIDE / 2) / PAD_X * math.pi)), abs(sin(y / PAD_Y * math.pi))
				return 5.2 * (px * py) ^ 0.42
			end
			local wall = Shape.sheet(WIDE, HIGH, {
				cells = { ACROSS * 7, UP * 7 },
				colour = RED,
				soft = 180,
				at = function(u, v)
					local x, y = (0.5 - u) * WIDE, v * HIGH
					return x, y, depth(x, y)
				end,
			})
			wall:Paint(function(x, y, z)
				-- Deep red on the belly of a pad, and warm where the light creeps in between two; no two pads are quite the same red.
				local n = math.floor((x + WIDE / 2) / PAD_X) * 7 + math.floor(y / PAD_Y) * 3
				local base = Shape.Colour.mix(RED, DEEP, 0.12 + 0.3 * ((n * 0.37) % 1))
				return Shape.Colour.mix(WARM, base, math.clamp((z - 0.4) / 2.6, 0, 1))
			end)
			local seams = Shape.new()
			local function lace(ax: number, ay: number, bx: number, by: number, count: number)
				local dx, dy = (bx - ax) / count, (by - ay) / count
				local long = math.sqrt(dx * dx + dy * dy)
				local nx, ny = -dy / long * 1.9, dx / long * 1.9
				for i = 0, count - 1 do -- over the gap, a little askew, as if by hand
					local x, y = ax + dx * (i + 0.5), ay + dy * (i + 0.5)
					local tilt = 0.35 * sin(i * 2.3 + ax)
					local a = { x - nx, y - ny - tilt, 0 }
					local b = { x + nx, y + ny + tilt, 0 }
					a[3], b[3] = depth(a[1], a[2]) + 0.1, depth(b[1], b[2]) + 0.1
					wall:Add(stitch(Shape, a, b, 0.7, 0.72, CREAM))
				end
				seams:Add(
					Shape.tube({ { ax, ay, 0.25 }, { bx, by, 0.25 } }, 0.42, { sides = 4, colour = GLOW })
				)
			end
			for i = 0, ACROSS - 1 do -- the seam at the right edge belongs to the next wall
				local x = -WIDE / 2 + i * PAD_X
				for k = 0, UP - 1 do
					lace(x, k * PAD_Y + 1.6, x, (k + 1) * PAD_Y - 1.6, 3)
				end
			end
			for k = 1, UP - 1 do
				for i = 0, ACROSS - 1 do
					local x = -WIDE / 2 + i * PAD_X
					lace(x + 1.6, k * PAD_Y, x + PAD_X - 1.6, k * PAD_Y, 3)
				end
				for i = 1, ACROSS - 1 do
					wall:Add(
						button(Shape, 3, if (i + k) % 2 == 0 then BUTTER else CORAL),
						-WIDE / 2 + i * PAD_X,
						k * PAD_Y,
						0.5
					)
				end
			end
			return make.Craft.pieces(cloth(make, wall), light(make, seams))
		end,
	},
	-- 12 wide, 10 high. What lies in it looks out over the edge at (0, 6, 1.6).
	["plush/pocket"] = function(make)
		local Shape = make.Shape
		local MOUTH = 7
		-- its outline: straight above, round below
		local function half(v: number): number
			return 5.5 * (1 - 0.62 * (1 - math.min(1, v / 0.42)) ^ 2.4)
		end
		local pouch = Shape.sheet(12, MOUTH, {
			cells = { 12, 7 },
			colour = SKY,
			soft = 180,
			thick = 0.35,
			at = function(u, v)
				local s = (0.5 - u) * 2
				local belly = (1 - abs(s) ^ 3.2) * (1 - (1 - math.min(1, v / 0.75)) ^ 2.6)
				local sag = 0.9 * (1 - s * s) * v ^ 3 -- the mouth hangs open
				return s * half(v),
					0.3 + v * (MOUTH - 0.3) - sag,
					0.45 + 2.7 * belly + 0.5 * (1 - s * s) * v ^ 4
			end,
		})
		pouch:Split(function(x, y) -- a cuff at the mouth and a ribbon below
			local edge = MOUTH - 0.9 * (1 - (x / 5.5) ^ 2) - 1.05
			return math.max(y - edge, 0.42 - abs(y - 2 - 0.35 * sin(x * 1.9)))
		end, CREAM)
		local back = Shape.sheet(11, MOUTH + 1.6, {
			cells = { 8, 5 },
			colour = INK,
			at = function(u, v)
				return (0.5 - u) * 2 * half(v) * 0.97, 0.4 + v * (MOUTH + 1.4), 0.12
			end,
		})
		pouch:Add(back)
		-- The flap, lifted like the roof of a shop.
		local flap = Shape.sheet(11, 5, {
			cells = { 10, 5 },
			colour = BUTTER,
			soft = 180,
			thick = 0.35,
			at = function(u, v)
				local s = (u - 0.5) * 2
				local long = 5.4 * (1 - 0.5 * abs(s) ^ 2.2)
				return s * 5.6 * (1 - 0.2 * v * v),
					8.3 + 3.1 * v - 1.1 * v * v - 0.9 * s * s * v,
					0.15 + long * v
			end,
		})
		flap:Split(function(x, _, z) -- the buttonhole, and a hem
			local s = abs(x) / 5.6
			return math.max(
				0.24 - math.max(abs(z - 3.6) - 0.1, abs(x) - 0.75),
				z - 5.4 * (1 - 0.5 * s ^ 2.2) + 0.5
			)
		end, CORAL)
		pouch:Add(flap)
		pouch:Add(button(Shape, 2.1, CORAL), 0, 4.3, 3.2)
		for i = 0, 15 do -- sewn on by hand
			local t = i / 15
			local side = if t < 0.5 then -1 else 1
			local v = abs(t - 0.5) * 2
			local v2 = math.max(0, v - 0.09)
			local x, y = side * half(v), 0.3 + v * (MOUTH - 0.3)
			local x2, y2 = side * half(v2), 0.3 + v2 * (MOUTH - 0.3)
			if v > 0.1 then
				pouch:Add(stitch(Shape, { x * 0.97, y, 0.75 }, { x2 * 0.97, y2, 0.75 }, 0.25, 0.2, CREAM))
			end
		end
		for i = -1, 1 do
			pouch:Add(
				stitch(
					Shape,
					{ i * 1.35 - 0.42, 0.55, 0.75 },
					{ i * 1.35 + 0.42, 0.55, 0.75 },
					0.25,
					0.2,
					CREAM
				)
			)
		end
		for i = 0, 7 do
			local x = -4.7 + i * 1.34
			pouch:Add(stitch(Shape, { x - 0.4, 8.75, 0.55 }, { x + 0.4, 8.75, 0.55 }, 0.25, 0.2, CORAL))
		end
		return cloth(make, pouch)
	end,
	-- 14 across: a thread as thick as an arm, tied by somebody who meant it. Three strands around each other.
	["plush/lining_knot"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function path(t: number): (number, number, number)
				local r = 2.05 + cos(3 * t)
				return cos(2 * t) * r * 1.78, 7 + sin(2 * t) * r * 1.78, sin(3 * t) * 2.1
			end
			local knot = Shape.new()
			local STEPS, THICK = 72, 1.32
			for strand = 0, 2 do
				local points = {}
				for i = 0, STEPS - 1 do
					local t = i / STEPS * TAU
					local x, y, z = path(t)
					local x2, y2, z2 = path(t + 0.02)
					local along = Vector3.new(x2 - x, y2 - y, z2 - z).Unit
					local out = (Vector3.zAxis - along * along.Z).Unit
					local side = along:Cross(out)
					local a = t * 9 + strand / 3 * TAU
					local at = Vector3.new(x, y, z) + (out * cos(a) + side * sin(a)) * THICK * 0.55
					points[i + 1] = { at.X, at.Y, at.Z }
				end
				knot:Add(Shape.tube(points, THICK * 0.62, {
					closed = true,
					sides = 6,
					smooth = 1,
					colour = ({ 0xF0384F, 0xD62A44, 0xFF5A66 })[strand + 1],
					soft = 180,
				}))
			end
			-- Three ends stick out where one pulls (Config.Cords knot_1..3), frayed.
			for i = 0, 2 do
				local a = (i - 1) * 1.05 - math.pi / 2 + 0.2
				local x, y = cos(a), sin(a)
				for k = -1, 1 do
					knot:Add(Shape.tube({
						{ x * 3.4, 7 + y * 3.4, 1.6 },
						{ x * 5.6 + k * 0.3, math.max(0.5, 7 + y * 5.6), 3.2 },
						{ x * 6.4 + k * 0.9, math.max(0.4, 7 + y * 6.6 + abs(k) * 0.4), 4.6 + k * 0.5 },
					}, { 0.62, 0.5, 0.22 }, {
						sides = 5,
						smooth = 1,
						colour = ({ 0xFF5A66, 0xF0384F, 0xFF8A86 })[k + 2],
						soft = 180,
					}))
				end
			end
			return cloth(make, knot)
		end,
	},
	-- 16 wide, 4 high: what gathers in every pocket. Soft, grey no, all the colours of what was ever washed.
	["plush/lint_drift"] = function(make)
		local Shape = make.Shape
		local heap = Shape.puff({
			{ 0, 0.4, 0, 3.6 },
			{ -4.4, 0, 0.8, 2.7 },
			{ 4.2, 0, -0.6, 2.9 },
			{ 1.6, 0, 3.4, 2.3 },
			{ -1.8, 0.2, -3.2, 2.4 },
			{ 5.9, -0.2, 1.2, 2 },
			{ -5.9, -0.2, -0.6, 2 },
		}, { detail = 8, blend = 0.55 })
		local loose = {}
		heap:Lumps(0.4, 1.1, 4)
		heap:Warp(function(x, y, z)
			return x, if y < 0 then y * 0.08 else y, z
		end)
		heap:Paint(function(x, y, z)
			local n = math.noise(x * 0.42, y * 0.5 + 3, z * 0.42)
			local m = math.noise(x * 0.9 + 9, y, z * 0.9)
			local base = Shape.Colour.mix(
				0xFFF3E6,
				if n > 0 then 0xFFC2CF else 0xBFD9F5,
				math.clamp(abs(n) * 1.9, 0, 0.75)
			)
			return Shape.Colour.mix(base, 0xD9C6F2, math.clamp(m * 1.4 - 0.2, 0, 0.6))
		end)
		for i, colour in { 0xF0384F, 0x4FA9E0, 0xFFC23C, 0x4FC98F } do -- threads that somebody misses
			local a = i * 1.57 + 0.6
			local points = {}
			for k = 0, 11 do
				local b = k * 0.8 + i
				local far = 0.55 + k * 0.05
				local x, z = cos(a) * 3.6 + cos(b) * far + (k - 5) * 0.16, sin(a) * 2.2 + sin(b) * far
				points[k + 1] = { x, (heap:Top(x, z) or 2) + 0.16 + 0.25 * (1 + sin(b * 1.7)) * 0.5, z }
			end
			loose[i] = Shape.tube(points, 0.17, { sides = 5, smooth = 2, colour = colour, soft = 180 })
		end
		for _, thread in loose do
			heap:Add(thread)
		end
		return cloth(make, heap)
	end,
}
