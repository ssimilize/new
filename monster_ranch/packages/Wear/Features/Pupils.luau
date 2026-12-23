--[[
	Pupils: what stands in the middle of the eye. A row: name, tier, set?, draw(b, p). p = { u, v, ru, rv (the iris),
	pu, pv (the plain pupil of this eye), dark, lit, eye, eye2, inside (mask of the iris), side }.
	small = true: the big lights of the eye step aside, so that the sign can be read.
]]
local Brush = require(script.Parent.Parent.Brush)
local Shapes = require(script.Parent.Shapes)

type Any = any
local oval = Brush.oval

-- A dark sign with a thin bright edge: it reads on every iris.
local function sign(shape: any, big: number?, up: number?): any
	return function(b: Any, p: Any)
		local r = math.min(p.ru, p.rv * 0.86) * (big or 0.68)
		local path = shape(p.u, p.v + (up or 0) * r, r)
		local within = { inside = p.inside }
		if type(path[1]) == "number" then
			b:Fill(Brush.ring(path, 0.03), p.lit, { inside = p.inside, alpha = 0.85 })
		end
		b:Fill(path, p.dark, within)
	end
end

-- A bright sign on a dark round pupil.
local function lamp(shape: any, big: number?, colour: any?): any
	return function(b: Any, p: Any)
		local r = math.min(p.ru, p.rv * 0.86) * (big or 0.62)
		b:Fill(oval(p.u, p.v, r * 1.18, r * 1.26), p.dark, { inside = p.inside })
		b:Fill(shape(p.u, p.v, r), if colour then colour(p) else p.lit, { inside = p.inside })
	end
end

return {
	round = {
		name = "Round",
		tier = 1,
		draw = function(b: Any, p: Any)
			b:Fill(oval(p.u, p.v + 0.012, p.pu, p.pv), p.dark, { inside = p.inside })
		end,
	},
	wide = {
		name = "Big and Curious",
		tier = 1,
		draw = function(b: Any, p: Any)
			b:Fill(oval(p.u, p.v + 0.006, p.ru * 0.66, p.rv * 0.66), p.dark, { inside = p.inside })
		end,
	},
	slit = {
		name = "Cat Slit",
		tier = 1,
		draw = function(b: Any, p: Any)
			local r = p.rv * 0.84
			b:Fill(
				Shapes.put(
					Shapes.curve({
						{ { 0, 1 }, { 0.26, 0.4 }, { 0.3, -0.1 }, { 0.2, -0.6 }, { 0, -1 } },
						{ { 0, -1 }, { -0.2, -0.6 }, { -0.3, -0.1 }, { -0.26, 0.4 }, { 0, 1 } },
					}),
					p.u,
					p.v,
					r
				),
				p.dark,
				{ inside = p.inside }
			)
		end,
	},
	shard = {
		name = "Shard",
		tier = 2,
		draw = function(b: Any, p: Any)
			b:Fill(
				Shapes.put({ 0, 1, 0.3, 0.1, 0, -1, -0.3, 0.1 }, p.u, p.v - 0.01, p.rv * 0.62),
				p.dark,
				{ inside = p.inside }
			)
			b:Fill(
				Shapes.put({ 0, 1, -0.3, 0.1, 0, 0 }, p.u, p.v - 0.01, p.rv * 0.62),
				p.eye,
				{ inside = p.inside, alpha = 0.55 }
			)
		end,
	},
	bar = {
		name = "Little Goat",
		tier = 2,
		small = true,
		draw = function(b: Any, p: Any)
			b:Fill(oval(p.u, p.v, p.ru * 0.7, p.rv * 0.27, 0, 3.4), p.dark, { inside = p.inside })
		end,
	},
	star = { name = "Star", tier = 2, small = true, draw = sign(Shapes.star, 0.8) },
	heart = { name = "Heart", tier = 2, small = true, draw = sign(Shapes.heart, 0.72) },
	glint = { name = "Glint", tier = 2, small = true, draw = lamp(Shapes.glint, 0.74) },
	ring = {
		name = "Ripples",
		tier = 2,
		small = true,
		draw = function(b: Any, p: Any)
			local within = { inside = p.inside }
			b:Fill(Shapes.ring(p.u, p.v, p.ru * 0.7, p.rv * 0.7, 0.024), p.dark, within)
			b:Fill(Shapes.ring(p.u, p.v, p.ru * 0.42, p.rv * 0.42, 0.022), p.dark, within)
			b:Fill(oval(p.u, p.v, p.ru * 0.16, p.rv * 0.16), p.dark, within)
		end,
	},
	diamond = { name = "Diamond", tier = 2, small = true, draw = sign(Shapes.diamond, 0.82) },
	drop = { name = "Rain Drop", tier = 2, small = true, draw = sign(Shapes.drop, 0.76) },
	flower = {
		name = "Flower",
		tier = 3,
		small = true,
		draw = function(b: Any, p: Any)
			local r = math.min(p.ru, p.rv * 0.86) * 0.78
			b:Fill(Shapes.flower(p.u, p.v, r * 1.14), p.dark, { inside = p.inside })
			b:Fill(Shapes.flower(p.u, p.v, r * 0.9), 0xFFFFFF, { inside = p.inside })
			b:Fill(oval(p.u, p.v, r * 0.26, r * 0.26), 0xFFC93C, { inside = p.inside })
		end,
	},
	moon = {
		name = "Crescent",
		tier = 3,
		small = true,
		draw = lamp(function(u, v, r)
			return Shapes.moon(u - r * 0.06, v, r * 0.86, 24)
		end, 0.66),
	},
	bolt = { name = "Bolt", tier = 3, small = true, draw = sign(Shapes.bolt, 0.84) },
	paw = { name = "Paw", tier = 3, small = true, draw = sign(Shapes.paw, 0.74) },
	snow = {
		name = "Snowflake",
		tier = 3,
		small = true,
		draw = lamp(function(u, v, r)
			return Shapes.snow(u, v, r * 0.96, 0.19)
		end, 0.68),
	},
	flame = {
		name = "Flame",
		tier = 4,
		small = true,
		draw = function(b: Any, p: Any)
			local r = math.min(p.ru, p.rv * 0.86) * 0.8
			local within = { inside = p.inside }
			b:Fill(Shapes.flame(p.u, p.v, r * 1.12), p.dark, within)
			b:Fill(
				Shapes.flame(p.u, p.v - r * 0.1, r * 0.84),
				{ colours = { 0xFF5A2A, 0xFF9A2E, 0xFFE27A }, from = p.v + r * 0.7, to = p.v - r * 0.7 },
				within
			)
			b:Fill(Shapes.drop(p.u, p.v - r * 0.44, r * 0.36), 0xFFFBE0, within)
		end,
	},
	spiral = {
		name = "Spiral",
		tier = 4,
		small = true,
		draw = function(b: Any, p: Any)
			b:Fill(
				Shapes.spiral(p.u, p.v, p.ru * 0.78, p.rv * 0.78, 2.3, 0.026),
				p.dark,
				{ inside = p.inside }
			)
		end,
	},
	clock = {
		name = "Clock",
		tier = 4,
		small = true,
		draw = function(b: Any, p: Any)
			local r = math.min(p.ru, p.rv * 0.86) * 0.86
			local within = { inside = p.inside }
			b:Fill(oval(p.u, p.v, r, r), p.dark, within)
			b:Fill(oval(p.u, p.v, r * 0.84, r * 0.84), 0xFFF6DC, within)
			for i = 0, 3 do
				local s, k = math.sin(i * math.pi / 2), math.cos(i * math.pi / 2)
				b:Stroke(
					{ { p.u + s * r * 0.58, p.v + k * r * 0.58 }, { p.u + s * r * 0.74, p.v + k * r * 0.74 } },
					0.016,
					p.dark,
					within
				)
			end
			b:Stroke({ { p.u, p.v }, { p.u, p.v + r * 0.56 } }, 0.02, p.dark, within)
			b:Stroke({ { p.u, p.v }, { p.u + r * 0.4, p.v - r * 0.2 } }, 0.024, p.dark, within)
		end,
	},
	gear = { name = "Clockwork", tier = 4, small = true, draw = sign(Shapes.gear, 0.8) },
	pixel = {
		name = "Pixel Heart",
		tier = 4,
		small = true,
		draw = lamp(Shapes.pixel, 0.66, function()
			return 0xFF5D8A
		end),
	},
}
