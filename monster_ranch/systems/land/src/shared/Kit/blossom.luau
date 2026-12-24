-- The fields of blossoms, one in each open land (content/Skies BLOOMS): a cloud that is rolled through one becomes candy floss. A tall
-- flower who sleeps (24 high, a house), a young one (8, a horse) and a tuft of three (3, for the grass). Front +z, foot at 0.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local TAU = 2 * math.pi
local sin, cos = math.sin, math.cos

local function mix(Shape, a: number, b: number, t: number): number
	return Shape.Colour.mix(a, b, math.clamp(t, 0, 1))
end

-- A leaf that arches out of the ground: length, width, how far it bends over.
local function leaf(Shape, long: number, wide: number, turn: number, low: number, high: number): any
	local out = Shape.sheet(wide, long, {
		cells = { 2, 6 },
		colour = low,
		soft = 180,
		thick = long * 0.02 + 0.06,
		at = function(u, v)
			local half = wide / 2 * sin(math.clamp(0.12 + v * 0.88, 0, 1) * math.pi) ^ 0.7
			local s = (0.5 - u) * 2
			return s * half,
				long * (0.95 * v - 0.42 * v ^ 2.6),
				long * 0.62 * v ^ 1.5 + math.abs(s) * half * 0.35
		end,
	})
	out:Paint(function(_, y)
		return mix(Shape, low, high, y / long * 1.5)
	end)
	return out:Turn(0, turn, 0)
end

local function stalk(Shape, tall: number, thick: number, bend: number, low: number, high: number): any
	local out = Shape.tube(
		{
			{ 0, -0.3, 0 },
			{ bend * 0.5, tall * 0.35, 0 },
			{ bend * 0.4, tall * 0.7, 0 },
			{ 0, tall, 0 },
		},
		{ thick * 1.25, thick, thick * 0.85, thick * 0.8 },
		{ sides = 7, smooth = 2, colour = low, soft = 180 }
	)
	out:Paint(function(_, y)
		return mix(Shape, low, high, y / tall)
	end)
	return out
end

-- Asleep: two arcs with lashes, a small smile, warm cheeks. On a head of this size, round as a ball with that radius; its front at 0.
local function asleep(Shape, size: number, ball: number): any
	local face = Shape.new()
	local w = size * 0.026
	for _, side in { -1, 1 } do
		local x = side * size * 0.17
		local arc = {}
		for i = 0, 6 do
			local a = math.pi * (1 + i / 6)
			arc[i + 1] = { x + cos(a) * size * 0.085, sin(a) * size * 0.055, 0 }
		end
		face:Add(Ink.line(Shape, arc, w))
		for i = -1, 1 do
			local a = math.pi * 1.5 + i * 0.62
			local px, py = x + cos(a) * size * 0.085, sin(a) * size * 0.055
			face:Add(
				Ink.line(
					Shape,
					{ { px, py, 0 }, { px + cos(a) * size * 0.04, py + sin(a) * size * 0.045, 0 } },
					w * 0.8
				)
			)
		end
		face:Add(
			Ink.disc(Shape, size * 0.13, size * 0.075, 0xFF6F9E, 9),
			side * size * 0.29,
			-size * 0.1,
			-0.02 * size
		)
	end
	local smile = {}
	for i = 0, 6 do
		local a = math.pi * (1.18 + i / 6 * 0.64)
		smile[i + 1] = { cos(a) * size * 0.07, -size * 0.06 + sin(a) * size * 0.055, 0 }
	end
	face:Add(Ink.line(Shape, smile, w))
	return face:Warp(function(x, y, z) -- it lies on a ball
		return x, y, z - (x * x + y * y) / (2 * ball)
	end)
end

-- ─── Toon: candy floss on a stalk ─────────────────────────────────────────────────

local FLOSS, DEEP, PALE, LILAC = 0xFF7DB8, 0xE64F97, 0xFFD3E8, 0xC79BFF

-- One thick thread, wound up: narrow, wide, narrow, and a curl on top. Its widest winding has its front at (0, 0, 1.02 r).
local function floss(Shape, r: number, steps: number, sides: number): any
	local points, thick = {}, {}
	for i = 0, steps do
		local t = i / steps
		local a = t * 3.35 * TAU + 1.2
		local around = r * (0.2 + 0.46 * sin(math.min(1, t * 1.12) * math.pi) ^ 0.8) * (1 - 0.25 * t)
		points[i + 1] = { cos(a) * around, r * (-0.72 + 1.62 * t), sin(a) * around }
		thick[i + 1] = r * (0.36 * (1 - 0.72 * t ^ 2.2)) * math.min(1, 0.55 + t * 4)
	end
	points[steps + 2], thick[steps + 2] = { r * 0.2, r * 1.12, 0 }, r * 0.03
	local head = Shape.tube(points, thick, { sides = sides, smooth = 1, colour = FLOSS, soft = 180 })
	head:Add(Shape.ball(Vector3.new(r * 1.1, r * 1.35, r * 1.1), 2):Paint(FLOSS), 0, -r * 0.05, 0)
	head:Paint(function(x, y, z)
		local base = mix(Shape, LILAC, FLOSS, (y / r + 0.95) / 0.75)
		local far = math.sqrt(x * x + z * z) / r
		return if far > 0.72
			then mix(Shape, base, PALE, (far - 0.72) * 3)
			else mix(Shape, DEEP, base, far * 1.5)
	end)
	return head
end

-- ─── Plush: a pompom of wool on a cord ────────────────────────────────────────────

local WOOL = { 0xFFF6EA, 0xFF6F91, 0xFFC1D3, 0xFFF6EA, 0xF7476F }

local function pompom(Shape, r: number, threads: number): any
	local out = Shape.ball(r * 1.3, 2):Paint(0xE8557C)
	for i = 0, threads - 1 do -- tufts of wool, evenly over the ball as the seeds of a sunflower
		local y = 1 - (i + 0.5) / threads * 2
		local around = math.sqrt(1 - y * y)
		local a = i * 2.39996
		local x, z = cos(a) * around, sin(a) * around
		local long = r * (0.98 + 0.08 * sin(i * 5.1))
		local thread = Shape.lathe(
			{ { 0, 1 }, { 0.3, 0.86 }, { 0.36, 0.55 }, { 0.16, 0.1 } },
			{ sides = 5, soft = 180, colour = WOOL[i * 7 % #WOOL + 1] }
		):Scale(r * 0.62, long, r * 0.62)
		local tilt, turn = math.deg(math.acos(y)), math.deg(math.atan2(x, z))
		out:Add(thread:Turn(tilt, 0, 0):Turn(0, turn, 0))
	end
	return out
end

local function felt(make, shape: any): any
	shape:Shade({
		top = 0.1,
		bottom = 0.14,
		hollow = 0.4,
		contact = 0.12,
		edge = 0.05,
		fall = 0.05,
		warm = 0.4,
	})
	return { make.Craft.piece(shape, "Snow") }
end

-- ─── Jelly: a tulip of sugar glass, lit from inside ───────────────────────────────

local function tulip(Shape, r: number, petals: number, low: number, high: number, spread: number): any
	local out = Shape.new()
	for i = 1, petals do
		local petal = Shape.sheet(1, 1, {
			cells = { 4, 6 },
			colour = low,
			soft = 180,
			thick = 0.05 * r + 0.03,
			at = function(u, v)
				local s = (0.5 - u) * 2
				local half = 0.62 * r * sin(math.clamp(0.1 + v * 0.86, 0, 1) * math.pi) ^ 0.62
				local far = r * (0.12 + spread * (sin(v * 2.2) * 0.82 + 0.25 * v ^ 4)) - s * s * 0.2 * r
				return s * half, r * 1.4 * v, far
			end,
		})
		petal:Paint(function(_, y)
			return mix(Shape, low, high, y / r / 1.25)
		end)
		out:Add(petal:Turn(0, i / petals * 360, 0))
	end
	return out
end

local function sugar(Shape, r: number, count: number, lift: number): any
	local out = Shape.new()
	for i = 1, count do
		local a, y = i * 0.5698 % 1 * TAU, i * 0.7549 % 1
		local far = r * (0.32 + 0.62 * sin((0.15 + 0.75 * y) * 2.2))
		out:Add(
			Shape.box(Vector3.one * r * 0.1):Paint(0xFFFFFF):Turn(i * 40, i * 70, 0),
			cos(a) * far,
			lift + (0.12 + 0.85 * y) * r * 1.4,
			sin(a) * far
		)
	end
	return out
end

local function bed(make, one: (number) -> any): any -- three small ones and two blades
	local Shape = make.Shape
	local out = Shape.new()
	for i, at in { { 0.1, 0, 2.5, 1 }, { 1.15, -0.65, 1.7, 0.8 }, { -0.95, 0.85, 2, 0.88 } } do
		out:Add(
			Shape.tube(
				{ { at[1] * 0.5, -0.1, at[2] * 0.5 }, { at[1], at[3], at[2] } },
				0.13,
				{ sides = 3, colour = 0x3FAE4C }
			)
		)
		out:Add(one(i):Scale(at[4], at[4], at[4]), at[1], at[3], at[2])
	end
	return out
end

return {
	["toon/blossom"] = function(make)
		local Shape = make.Shape
		local out = stalk(Shape, 15, 0.95, 1.6, 0x1F8A3C, 0x7FD84C)
		for i, l in { { 8.5, 3.6, 30 }, { 7, 3.2, 165 }, { 6.2, 3, 285 } } do
			out:Add(leaf(Shape, l[1], l[2], l[3], 0x1F8A3C, 0xA6EA5C), 0, 0.1 * i, 0)
		end
		out:Add(floss(Shape, 6.4, 28, 6), 0, 18, 0)
		local pieces =
			make.Craft.toon(out, { unit = 10, line = 0.26, strokes = 0, shade = 0.2, shine = false })
		pieces[1].shape:Add(asleep(Shape, 9.5, 6.5), 0, 17.9, 6.35)
		return pieces
	end,
	["toon/blossom_young"] = function(make)
		local Shape = make.Shape
		local out = stalk(Shape, 5.4, 0.36, -0.7, 0x1F8A3C, 0x7FD84C)
		for i, l in { { 3.4, 1.5, 70 }, { 2.8, 1.4, 230 } } do
			out:Add(leaf(Shape, l[1], l[2], l[3], 0x1F8A3C, 0xA6EA5C), 0, 0.05 * i, 0)
		end
		out:Add(floss(Shape, 2.3, 22, 5), 0, 6.6, 0)
		return make.Craft.toon(out, { unit = 5, line = 0.14, strokes = 0, shade = 0.2, shine = false })
	end,
	["toon/blossom_tuft"] = function(make)
		local Shape = make.Shape
		local out = bed(make, function(i)
			return floss(Shape, 0.95, 9, 3):Turn(0, i * 100, 0)
		end)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	["plush/blossom"] = function(make)
		local Shape = make.Shape
		local out = stalk(Shape, 15, 0.9, -1.5, 0x4E9B72, 0x9BD6A0)
		for i, l in { { 8, 3.8, 20 }, { 7, 3.4, 150 }, { 6.4, 3.2, 265 } } do
			out:Add(leaf(Shape, l[1], l[2], l[3], 0x4E9B72, 0xB9E8B0), 0, 0.1 * i, 0)
		end
		out:Add(pompom(Shape, 5.6, 58), 0, 18, 0)
		out:Add(Shape.ball(Vector3.new(7.4, 6, 2.6), 3):Paint(0xFFF0E2), 0, 18, 4.3) -- a face of felt, sewn on
		for i = 0, 13 do
			local a = i / 14 * TAU
			out:Add(
				Shape.ball(Vector3.new(0.75, 0.3, 0.3), 1):Paint(0xE8557C):Turn(0, 0, math.deg(a) + 90),
				cos(a) * 3.2,
				18 + sin(a) * 2.55,
				5.02
			)
		end
		out:Add(asleep(Shape, 9, 9), 0, 18.1, 5.72)
		return felt(make, out)
	end,
	["plush/blossom_young"] = function(make)
		local Shape = make.Shape
		local out = stalk(Shape, 5.6, 0.36, 0.6, 0x4E9B72, 0x9BD6A0)
		for i, l in { { 3.4, 1.7, 50 }, { 2.8, 1.5, 215 } } do
			out:Add(leaf(Shape, l[1], l[2], l[3], 0x4E9B72, 0xB9E8B0), 0, 0.05 * i, 0)
		end
		out:Add(pompom(Shape, 2, 26), 0, 6.6, 0)
		return felt(make, out)
	end,
	["plush/blossom_tuft"] = function(make)
		local Shape = make.Shape
		return felt(
			make,
			bed(make, function(i)
				local ball = Shape.ball(Vector3.new(1.5, 1.35, 1.5), 1):Paint(WOOL[i + 1])
				for k = 0, 5 do
					local a = k * 2.4 + i
					ball:Add(
						Shape.ball(0.5, 1):Paint(WOOL[(k + i) % #WOOL + 1]),
						cos(a) * 0.62,
						0.5 - k * 0.17,
						sin(a) * 0.62
					)
				end
				return ball
			end)
		)
	end,

	["jelly/blossom"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local out = stalk(Shape, 14, 0.9, 1.4, 0x128F7C, 0x6FEBA4)
		for i, l in { { 9, 3.4, 40 }, { 7.6, 3, 180 }, { 6.4, 2.8, 290 } } do
			out:Add(leaf(Shape, l[1], l[2], l[3], 0x128F7C, 0x9DF7B4), 0, 0.1 * i, 0)
		end
		out:Add(Shape.ball(Vector3.new(7.2, 6.8, 6.2), 3):Paint(0xFFE3F2), 0, 20.9, 0) -- who sleeps in it
		out:Add(asleep(Shape, 7.6, 3.3), 0, 22, 2.96)
		local cup = tulip(Shape, 5.2, 6, 0xFF3F93, 0xFFC4E0, 1)
		return {
			Craft.piece(out, "SmoothPlastic"),
			Craft.piece(
				cup:Move(0, 13.7, 0),
				"Glass",
				{ transparency = 0.22, reflectance = 0.08, tile = false }
			),
			Craft.piece(sugar(Shape, 5.2, 34, 13.7), "SmoothPlastic", { tile = false }),
		}
	end,
	["jelly/blossom_young"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local out = stalk(Shape, 5, 0.34, -0.6, 0x128F7C, 0x6FEBA4)
		for i, l in { { 3.6, 1.4, 60 }, { 3, 1.3, 220 } } do
			out:Add(leaf(Shape, l[1], l[2], l[3], 0x128F7C, 0x9DF7B4), 0, 0.05 * i, 0)
		end
		out:Add(Shape.ball(Vector3.new(1.5, 1.9, 1.5), 2):Paint(0xFFE27A), 0, 6.2, 0)
		return {
			Craft.piece(out, "SmoothPlastic"),
			Craft.piece(
				tulip(Shape, 1.75, 5, 0xFF3F93, 0xFFC4E0, 0.95):Move(0, 4.8, 0),
				"Glass",
				{ transparency = 0.22, reflectance = 0.08, tile = false }
			),
		}
	end,
	["jelly/blossom_tuft"] = function(make)
		local Shape = make.Shape
		local out = bed(make, function(i)
			return Shape.lathe(
				{ { 0.35, 1.15 }, { 0.72, 0.85 }, { 0.66, 0.4 }, { 0.2, 0 } },
				{ sides = 6, colour = if i == 2 then 0xFFC4E0 else 0xFF5FA6, soft = 180 }
			)
		end)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
}
