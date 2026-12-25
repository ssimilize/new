--[[
	Brows: a row has points and widths of one stroke, or draw(b, c, put, side). Points in studs from the middle of the eye,
	u away from the nose, 0.42 = the usual height; put brings a point to its place in the look.
	lean = how much of a frown there is in its form alone, in degrees (below 0: the inner end hangs): Face takes it out of friendly looks.
]]
local Brush = require(script.Parent.Parent.Brush)
local Shape = require(script.Parent.Parent.Parent.Shape)
local Shapes = require(script.Parent.Shapes)

type Any = any
local mix = Shape.Colour.mix

-- A closed form with corners between its parts.
local function form(parts: { Any }): any
	return function(b: Any, c: Any, put: any)
		local out = {}
		for i, part in parts do
			local line = {}
			for k, p in part do
				line[k] = put(p)
			end
			out[i] = line
		end
		b:Fill(Shapes.wound(Shapes.curve(out, 6)), c.brow)
	end
end

return {
	soft = {
		name = "Soft",
		tier = 1,
		first = true, -- what a new hero has
		points = { { -0.15, 0.4 }, { 0.02, 0.455 }, { 0.2, 0.395 } },
		widths = { 0.042, 0.05, 0.012 },
	},
	thin = {
		name = "Thin",
		tier = 1,
		points = { { -0.15, 0.4 }, { 0.03, 0.465 }, { 0.22, 0.39 } },
		widths = { 0.016, 0.026, 0.008 },
	},
	bold = {
		name = "Bold",
		tier = 1,
		lean = -3,
		points = { { -0.17, 0.4 }, { -0.02, 0.45 }, { 0.12, 0.45 }, { 0.23, 0.385 } },
		widths = { 0.084, 0.098, 0.084, 0.03 },
	},
	straight = {
		name = "Straight",
		tier = 1,
		points = { { -0.16, 0.415 }, { 0.02, 0.425 }, { 0.2, 0.415 } },
		widths = { 0.044, 0.046, 0.03 },
	},
	arched = {
		name = "Arched",
		tier = 1,
		lean = -9,
		points = { { -0.16, 0.38 }, { -0.02, 0.44 }, { 0.11, 0.492 }, { 0.23, 0.4 } },
		widths = { 0.046, 0.054, 0.04, 0.008 },
	},
	worried = {
		name = "Worried",
		tier = 1,
		points = { { -0.15, 0.47 }, { 0.0, 0.445 }, { 0.17, 0.355 } },
		widths = { 0.05, 0.044, 0.012 },
	},
	fierce = {
		name = "Fierce",
		tier = 1,
		lean = -18,
		draw = form({
			{ { -0.19, 0.32 }, { 0.0, 0.415 }, { 0.24, 0.5 } },
			{ { 0.24, 0.5 }, { 0.1, 0.49 }, { -0.17, 0.4 } },
			{ { -0.17, 0.4 }, { -0.19, 0.32 } },
		}),
	},
	dots = {
		name = "Two Dots",
		tier = 2,
		draw = function(b: Any, c: Any, put: any)
			local p = put({ -0.04, 0.44 })
			b:Fill(Brush.oval(p[1], p[2], 0.056, 0.05), c.brow)
		end,
	},
	bolts = {
		name = "Lightning",
		tier = 2,
		lean = -11,
		draw = function(b: Any, c: Any, put: any)
			local path = {}
			for _, p in
				{
					{ -0.19, 0.4 },
					{ 0.0, 0.475 },
					{ -0.005, 0.425 },
					{ 0.24, 0.49 },
					{ 0.055, 0.365 },
					{ 0.055, 0.415 },
				}
			do
				local q = put(p)
				table.insert(path, q[1])
				table.insert(path, q[2])
			end
			b:Fill(Shapes.wound(path), c.brow)
		end,
	},
	clouds = {
		name = "Fluffy Clouds",
		tier = 2,
		draw = function(b: Any, c: Any, put: any)
			local puffs = {}
			for _, p in
				{
					{ -0.15, 0.405, 0.05 },
					{ -0.075, 0.44, 0.066 },
					{ 0.02, 0.455, 0.07 },
					{ 0.115, 0.435, 0.06 },
					{ 0.185, 0.405, 0.044 },
				}
			do
				local q = put(p)
				table.insert(puffs, Shapes.wound(Brush.oval(q[1], q[2], p[3], p[3] * 0.92)))
			end
			b:Fill(puffs, c.brow)
			local p, q, r = put({ -0.11, 0.45 }), put({ -0.075, 0.476 }), put({ -0.035, 0.46 })
			b:Stroke({ p, q, r }, { 0.004, 0.016, 0.004 }, mix(c.brow, 0xFFFFFF, 0.35))
		end,
	},
	curls = {
		name = "Curly",
		tier = 3,
		draw = function(b: Any, c: Any, put: any)
			-- From the outer end in, then up into a snail beside the nose.
			local points, widths =
				{ put({ 0.23, 0.385 }), put({ 0.12, 0.42 }), put({ 0.0, 0.405 }) }, { 0.01, 0.034, 0.044 }
			for i = 0, 7 do
				local a = math.rad(-70 - i * 62)
				local r = 0.088 - i * 0.008
				table.insert(points, put({ -0.09 + math.cos(a) * r, 0.485 + math.sin(a) * r }))
				table.insert(widths, 0.042 - i * 0.003)
			end
			b:Stroke(points, widths, c.brow)
		end,
	},
	feathers = {
		name = "Feathers",
		tier = 3,
		lean = -8,
		draw = form({
			{ { -0.18, 0.385 }, { -0.05, 0.4 }, { 0.09, 0.375 } },
			{ { 0.09, 0.375 }, { 0.12, 0.4 } },
			{ { 0.12, 0.4 }, { 0.2, 0.39 } },
			{ { 0.2, 0.39 }, { 0.2, 0.435 } },
			{ { 0.2, 0.435 }, { 0.29, 0.46 } },
			{ { 0.29, 0.46 }, { 0.12, 0.515 }, { -0.08, 0.485 }, { -0.18, 0.385 } },
		}),
	},
	flames = {
		name = "Little Flames",
		tier = 4,
		lean = -10,
		draw = function(b: Any, c: Any, put: any)
			local parts = {
				{ { -0.18, 0.395 }, { 0.0, 0.375 }, { 0.17, 0.4 }, { 0.27, 0.53 } },
				{ { 0.27, 0.53 }, { 0.2, 0.485 }, { 0.15, 0.475 } },
				{ { 0.15, 0.475 }, { 0.155, 0.53 }, { 0.12, 0.6 } },
				{ { 0.12, 0.6 }, { 0.09, 0.52 }, { 0.03, 0.47 } },
				{ { 0.03, 0.47 }, { 0.02, 0.51 }, { -0.02, 0.545 } },
				{ { -0.02, 0.545 }, { -0.045, 0.47 }, { -0.18, 0.395 } },
			}
			form(parts)(b, { brow = c.brow }, put)
			local p, q, r = put({ -0.06, 0.42 }), put({ 0.06, 0.41 }), put({ 0.17, 0.44 })
			b:Stroke({ p, q, r }, { 0.004, 0.03, 0.004 }, mix(c.brow, 0xFF9A3C, 0.75))
		end,
	},
	stars = {
		name = "Shooting Stars",
		tier = 4,
		lean = -9,
		draw = function(b: Any, c: Any, put: any, side: number)
			b:Stroke(
				{ put({ -0.17, 0.385 }), put({ -0.02, 0.45 }), put({ 0.14, 0.455 }) },
				{ 0.012, 0.036, 0.05 },
				c.brow
			)
			local p = put({ 0.21, 0.44 })
			b:Fill(Shapes.star(p[1], p[2], 0.088, 12 * side), c.lash)
			b:Fill(Shapes.star(p[1], p[2], 0.062, 12 * side), 0xFFD23C)
		end,
	},
}
