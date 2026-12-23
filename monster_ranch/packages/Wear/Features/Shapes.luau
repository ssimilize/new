--!native
--!optimize 2
--[[
	Shapes: the small signs of the painted faces (pupils, marks, make-up), each a path for Brush:Fill.

		Shapes.<name>(u, v, r, turn?, lean?) -> path or list of paths      r = its half height in studs, turn in degrees
		Shapes.curve(parts, steps?) -> path            parts = lists of points; smooth inside a part, a corner between two
		Shapes.put(path, u, v, r, turn?, wide?)        a path around (0, 0) to its place
		Shapes.wound(path) -> path                     always the same way round, so that parts that overlap do not cancel
]]
local Brush = require(script.Parent.Parent.Brush)

type Any = any
type Path = { number }

local Shapes = {}
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi

function Shapes.wound(path: Path): Path
	local n, area = #path // 2, 0
	for i = 1, n do
		local j = i % n + 1
		area += path[i * 2 - 1] * path[j * 2] - path[j * 2 - 1] * path[i * 2]
	end
	if area >= 0 then
		return path
	end
	local out = table.create(n * 2)
	for i = n, 1, -1 do
		table.insert(out, path[i * 2 - 1])
		table.insert(out, path[i * 2])
	end
	return out
end

function Shapes.curve(parts: { Any }, steps: number?): Path
	local out = {}
	for _, part in parts do
		local line = Brush.smooth(part, false, steps or 6)
		table.move(line, 1, #line - 2, #out + 1, out)
	end
	return out
end

function Shapes.put(path: Path, u: number, v: number, r: number, turn: number?, wide: number?): Path
	local s, k, w = sin(rad(turn or 0)), cos(rad(turn or 0)), wide or 1
	local out = table.create(#path)
	for i = 1, #path, 2 do
		local x, y = path[i] * w, path[i + 1]
		out[i] = u + (x * k - y * s) * r
		out[i + 1] = v + (x * s + y * k) * r
	end
	return Shapes.wound(out)
end

local function mirrored(half: { Any }): { Any }
	-- half: parts of the right side from the top to the bottom.
	local out = table.clone(half)
	for i = #half, 1, -1 do
		local part = {}
		for k = #half[i], 1, -1 do
			table.insert(part, { -half[i][k][1], half[i][k][2] })
		end
		table.insert(out, part)
	end
	return out
end

local function sign(path: Path): any
	return function(u: number, v: number, r: number, turn: number?, wide: number?): Path
		return Shapes.put(path, u, v, r, turn, wide)
	end
end

Shapes.heart = sign(Shapes.curve(mirrored({
	{ { 0, 0.5 }, { 0.2, 0.84 }, { 0.6, 0.92 }, { 0.96, 0.56 }, { 0.9, 0.05 }, { 0.5, -0.5 }, { 0, -0.95 } },
})))
Shapes.drop = sign(Shapes.curve(mirrored({
	{ { 0, 1.05 }, { 0.2, 0.56 }, { 0.52, 0.04 }, { 0.62, -0.4 }, { 0.38, -0.84 }, { 0, -0.97 } },
})))
Shapes.leaf = sign(Shapes.curve(mirrored({
	{ { 0, 1.05 }, { 0.36, 0.62 }, { 0.54, 0.1 }, { 0.42, -0.45 }, { 0, -0.9 } },
})))
Shapes.flame = sign(Shapes.curve({
	{
		{ 0.12, 1.12 },
		{ 0.2, 0.66 },
		{ 0.56, 0.24 },
		{ 0.7, -0.26 },
		{ 0.44, -0.82 },
		{ 0, -1 },
		{ -0.46, -0.84 },
		{ -0.7, -0.3 },
		{ -0.5, 0.42 },
	},
	{ { -0.5, 0.42 }, { -0.38, 0.14 }, { -0.2, 0.1 } },
	{ { -0.2, 0.1 }, { -0.16, 0.62 }, { 0.12, 1.12 } },
}))
Shapes.bolt = sign({ 0.22, 1, -0.56, -0.12, -0.06, -0.12, -0.26, -1, 0.58, 0.24, 0.06, 0.24, 0.52, 1 })
Shapes.diamond = sign({ 0, 1, -0.64, 0, 0, -1, 0.64, 0 })
Shapes.plus = sign({
	-0.3,
	1,
	-0.3,
	0.3,
	-1,
	0.3,
	-1,
	-0.3,
	-0.3,
	-0.3,
	-0.3,
	-1,
	0.3,
	-1,
	0.3,
	-0.3,
	1,
	-0.3,
	1,
	0.3,
	0.3,
	0.3,
	0.3,
	1,
})
-- A heart made of squares.
Shapes.pixel = sign({
	-0.2,
	0.55,
	-0.2,
	0.9,
	-0.7,
	0.9,
	-0.7,
	0.55,
	-1,
	0.55,
	-1,
	0,
	-0.7,
	0,
	-0.7,
	-0.35,
	-0.4,
	-0.35,
	-0.4,
	-0.65,
	-0.15,
	-0.65,
	-0.15,
	-0.95,
	0.15,
	-0.95,
	0.15,
	-0.65,
	0.4,
	-0.65,
	0.4,
	-0.35,
	0.7,
	-0.35,
	0.7,
	0,
	1,
	0,
	1,
	0.55,
	0.7,
	0.55,
	0.7,
	0.9,
	0.2,
	0.9,
	0.2,
	0.55,
})

function Shapes.star(u: number, v: number, r: number, turn: number?): Path
	-- Five points, a little fat: a sticker, not a needle.
	return Shapes.wound(Brush.star(u, v, r * 1.08, 0.5, 5, turn))
end

function Shapes.glint(u: number, v: number, r: number, turn: number?): Path
	-- Four points with hollow sides.
	local parts = {}
	for i = 0, 3 do
		local a, b, m = i * pi / 2, (i + 1) * pi / 2, (i + 0.5) * pi / 2
		parts[i + 1] = { { cos(a), sin(a) }, { cos(m) * 0.25, sin(m) * 0.25 }, { cos(b), sin(b) } }
	end
	return Shapes.put(Shapes.curve(parts, 5), u, v, r, turn)
end

function Shapes.sun(u: number, v: number, r: number, turn: number?): { Path }
	return {
		Shapes.wound(Brush.star(u, v, r, 0.62, 10, turn)),
		Shapes.wound(Brush.oval(u, v, r * 0.66, r * 0.66)),
	}
end

function Shapes.moon(u: number, v: number, r: number, turn: number?): Path
	local path = {}
	for i = 0, 20 do
		local a = rad(52 + 256 * i / 20)
		table.insert(path, cos(a))
		table.insert(path, sin(a))
	end
	-- Back on the inside: a smaller circle through the same two tips.
	local tx, ty = cos(rad(52)), sin(rad(52))
	local mx = 0.42
	local far = math.sqrt((tx - mx) ^ 2 + ty * ty)
	local from = math.deg(math.atan2(ty, tx - mx))
	for i = 1, 15 do
		local a = rad(-from - (360 - 2 * from) * i / 16)
		table.insert(path, mx + cos(a) * far)
		table.insert(path, sin(a) * far)
	end
	return Shapes.put(path, u, v, r, turn)
end

function Shapes.flower(u: number, v: number, r: number, turn: number?, petals: number?): Path
	local many, path = petals or 5, {}
	for i = 0, 59 do
		local a = i / 60 * 2 * pi
		local far = 0.5 + 0.5 * math.abs(cos(a * many / 2)) ^ 0.7
		table.insert(path, sin(a) * far)
		table.insert(path, cos(a) * far)
	end
	return Shapes.put(path, u, v, r, turn)
end

function Shapes.clover(u: number, v: number, r: number, turn: number?): { Path }
	local out = {}
	for i = 0, 3 do
		local a = 45 + i * 90 + (turn or 0)
		local s, k = sin(rad(a)), cos(rad(a))
		table.insert(out, Shapes.heart(u - s * r * 0.5, v + k * r * 0.5, r * 0.54, a))
	end
	return out
end

function Shapes.snow(u: number, v: number, r: number, thick: number?): { Path }
	local out, w = {}, (thick or 0.2) * r
	for i = 0, 5 do
		local a = rad(i * 60 + 90)
		local s, k = sin(a), cos(a)
		table.insert(out, Shapes.wound(Brush.ribbon({ { u, v }, { u + k * r, v + s * r } }, { w, w }, 2)))
		for side = -1, 1, 2 do
			local b = a + side * rad(48)
			local p, q = u + k * r * 0.52, v + s * r * 0.52
			table.insert(
				out,
				Shapes.wound(
					Brush.ribbon(
						{ { p, q }, { p + cos(b) * r * 0.36, q + sin(b) * r * 0.36 } },
						{ w * 0.9, w * 0.8 },
						2
					)
				)
			)
		end
	end
	return out
end

function Shapes.paw(u: number, v: number, r: number, turn: number?): { Path }
	local s, k = sin(rad(turn or 0)), cos(rad(turn or 0))
	local out = {}
	for _, p in
		{
			{ 0, -0.36, 0.56, 0.46, 0 },
			{ -0.74, 0.16, 0.2, 0.3, 24 },
			{ -0.28, 0.58, 0.22, 0.34, 8 },
			{ 0.28, 0.58, 0.22, 0.34, -8 },
			{ 0.74, 0.16, 0.2, 0.3, -24 },
		}
	do
		table.insert(
			out,
			Shapes.wound(
				Brush.oval(
					u + (p[1] * k - p[2] * s) * r,
					v + (p[1] * s + p[2] * k) * r,
					p[3] * r,
					p[4] * r,
					p[5] + (turn or 0)
				)
			)
		)
	end
	return out
end

function Shapes.ring(u: number, v: number, ru: number, rv: number, wide: number): { Path }
	return Brush.ring(Brush.oval(u, v, ru, rv), wide)
end

function Shapes.gear(u: number, v: number, r: number, turn: number?): { Path }
	local path, many = {}, 8
	for i = 0, many - 1 do
		for _, p in { { -0.3, 0.72 }, { -0.2, 1 }, { 0.2, 1 }, { 0.3, 0.72 } } do
			local a = (i + p[1]) / many * 2 * pi + rad(turn or 0)
			table.insert(path, u + cos(a) * p[2] * r)
			table.insert(path, v + sin(a) * p[2] * r)
		end
	end
	-- The hole runs the other way round.
	local hole, back = Brush.oval(u, v, r * 0.34, r * 0.34), {}
	for i = #hole // 2, 1, -1 do
		table.insert(back, hole[i * 2 - 1])
		table.insert(back, hole[i * 2])
	end
	return { Shapes.wound(path), back }
end

function Shapes.spiral(u: number, v: number, ru: number, rv: number, turns: number, wide: number): Path
	local points, widths = {}, {}
	for i = 0, 26 do
		local t = i / 26
		local a = t * turns * 2 * pi
		points[i + 1] = { u + cos(a) * ru * t, v + sin(a) * rv * t }
		widths[i + 1] = wide * (0.7 + 0.5 * t)
	end
	return Brush.ribbon(points, widths, 4)
end

return Shapes
