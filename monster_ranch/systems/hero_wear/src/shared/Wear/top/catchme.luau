--!native
--[[
	Catch-Me Suit: a small hero's jersey, sewn by herself: an orange collar, a stripe down each sleeve, and on the chest a star that
	is already on its way. Measured on the sheet (tools/cells.py comet grid).
]]
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Sleeve = require(script.Parent.Parent.Parent.Build.Sleeve)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)

local INK = 0.036
local SLEEVE = {
	{ -0.88, 0.185, 0.205, 0.205 },
	{ -0.82, 0.2, 0.225, 0.225 },
	{ -0.5, 0.205, 0.235, 0.23 },
	{ -0.2, 0.2, 0.235, 0.225 },
	{ 0.0, 0.185, 0.215, 0.205 },
	{ 0.1, 0.14, 0.165, 0.16 },
	{ 0.17, 0.06, 0.07, 0.07 },
}
-- Read off the sheet, x to her right.
local STAR = { 0.175, 2.4, 0.205, 0.095, 8 } -- middle, outer and inner radius, turned by degrees
local TAIL = {
	{ 0.11, 2.525 },
	{ -0.14, 2.7 },
	{ -0.42, 2.84 },
	{ -0.7, 2.9 },
	{ -0.7, 2.42 },
	{ -0.43, 2.41 },
	{ -0.18, 2.42 },
	{ 0.036, 2.35 },
}
local LIGHT = {
	{ 0.1, 2.52 },
	{ -0.18, 2.655 },
	{ -0.436, 2.735 },
	{ -0.7, 2.76 },
	{ -0.7, 2.57 },
	{ -0.45, 2.57 },
	{ -0.21, 2.535 },
	{ -0.03, 2.44 },
}

return {
	id = "catchme",
	slot = "top",
	name = "Catch-Me Suit",
	set = "comet",
	tier = 3,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field, Cut, Loft, Colour = w.Field, w.Cut, w.Loft, w.Colour
		local c = w.colours
		local blue, orange, cream = c.main, c.second, c.metal
		-- Dark cloth keeps its colour in the shade, as on the sheet.
		local function dim(colour: number): number
			return w.Colour.mix(colour, w.Cut.shade(colour, 1), 0.5)
		end
		local rows = {
			{ 1.84, 0.4, 0.34, 0.34 },
			{ 1.88, 0.48, 0.42, 0.41 },
			{ 2.05, 0.505, 0.445, 0.43 },
			{ 2.3, 0.525, 0.46, 0.445 },
			{ 2.55, 0.51, 0.435, 0.43 },
			{ 2.75, 0.48, 0.385, 0.39 },
			{ 2.88, 0.44, 0.33, 0.35 },
			{ 2.965, 0.36, 0.27, 0.3 },
			{ 3.0, 0.27, 0.22, 0.26 },
		}
		local body = Loft.make(rows, {
			sides = if w.far then 12 else 24,
			bottom = false,
			top = false,
			crisp = 100,
			colour = blue,
		})
		local points = {}
		for n = 0, 9 do
			local a = math.rad(STAR[5] + 90 + n * 36)
			local r = if n % 2 == 0 then STAR[3] else STAR[4]
			points[n + 1] = { STAR[1] + math.cos(a) * r, STAR[2] + math.sin(a) * r }
		end
		local star, tail, light = Cut.poly(points), Cut.poly(TAIL), Cut.poly(LIGHT)
		local function front(rule: any): any
			return function(x: number, y: number, z: number): number
				return if z > -0.05 then -0.3 else rule(x, y)
			end
		end
		Cut.split(body, front(tail), orange)
		Cut.split(body, front(light), Colour.mix(cream, c.accent, 0.35))
		Cut.split(
			body,
			front(function(x, y)
				-- The upper edge of the tail burns yellow.
				return math.min(tail(x, y), -light(x, y), y - 2.545 + 0.35 * x)
			end),
			c.accent
		)
		Lay.on(w, body, front(star), Colour.mix(cream, 0xFFFFFF, 0.35), 0.024)
		Sleeve.line(w, body, SLEEVE)
		w:Put(body, {
			name = "suit",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = dim,
				drawn = function(x: number, y: number, z: number): number
					return math.max(
						2.12 + 0.2 * x * x - y,
						-x - 0.42,
						y - 2.8,
						if z > 0 then -0.1 else x - 0.47
					)
				end,
			},
		})
		w:Cover(
			Field.grow(Field.column({ rows[2], rows[4], rows[5], rows[6], rows[7], rows[8] }, 0.02), 0.09)
		)

		-- ── The collar: narrow at the bottom, open above ──
		w:Put(
			Loft.make({
				{ 2.86, 0.2, 0.24, 0.27, 0, 0.0 },
				{ 2.895, 0.245, 0.325, 0.34, 0, 0.0 },
				{ 3.0, 0.33, 0.35, 0.35, 0, 0.0 },
				{ 3.13, 0.375, 0.345, 0.36, 0, 0.0 },
				{ 3.165, 0.36, 0.32, 0.345, 0, 0.0 },
				{ 3.15, 0.28, 0.25, 0.28, 0, 0.0 },
				{ 3.05, 0.26, 0.23, 0.26, 0, 0.0 },
			}, {
				sides = if w.far then 10 else 20,
				bottom = false,
				top = false,
				crisp = 100,
				colour = orange,
			}),
			{
				name = "collar",
				bind = Torso.bind(w),
				line = INK,
				far = true,
				tones = {
					tint = dim,
					drawn = function(x: number, y: number, z: number): number
						return math.max(y - 3.09 + 0.25 * x * x, -x - 0.25, if z > 0 then 3 - y else -0.1)
					end,
				},
			}
		)

		-- ── The sleeves ──
		local sleeve =
			Loft.make(SLEEVE, { sides = if w.far then 8 else 16, bottom = false, crisp = 100, colour = blue })
		Cut.split(sleeve, function(x, y, z)
			return if x < 0 and y < 0.05 then -0.2 else 0.135 - math.abs(z + 0.015)
		end, orange)
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = dim,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return math.max(-x - 0.12, -0.74 - y, z - 0.13)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -0.95, 0 }, 0.26, 0.26),
					w.Figure.bind("rightshoulder")
				)
			)
		)
	end,
}
