--[[
	Marks: what is painted on the skin, below the eyes and their lashes. A row: name, tier, set?, draw(b, c, look), points in
	studs from the middle of the head, u to the right as one looks at her. The free cheek is around (0.56, -0.55).
]]
local Brush = require(script.Parent.Parent.Brush)
local Shape = require(script.Parent.Parent.Parent.Shape)
local Shapes = require(script.Parent.Shapes)

type Any = any
local mix = Shape.Colour.mix
local oval, smooth = Brush.oval, Brush.smooth
local CU, CV = 0.57, -0.56

-- A sign on the cheek with a dark rim: it reads on every skin.
local function sticker(shape: any, colour: any, r: number, turn: number?, side: number?): any
	return function(b: Any, c: Any)
		local u, v = CU * (side or 1), CV
		b:Fill(
			shape(u, v, r + 0.016, turn),
			mix(type(colour) == "number" and colour or colour.colours[2], c.lash, 0.72)
		)
		local paint = if type(colour) == "number"
			then { colours = { mix(colour, 0xFFFFFF, 0.28), colour, colour }, from = v + r, to = v - r }
			else { colours = colour.colours, from = v + r, to = v - r }
		b:Fill(shape(u, v, r - 0.004, turn), paint)
	end
end

local function claw(b: Any, points: { Any }, wide: number, colour: number)
	b:Stroke(points, { 0.004, wide, wide * 0.9, 0.004 }, colour)
end

return {
	freckles = {
		name = "Freckles",
		tier = 1,
		draw = function(b, c)
			local colour = mix(c.skin, 0x5A1E12, 0.42)
			for _, p in
				{
					{ 0, -0.43, 0.017 },
					{ 0.075, -0.462, 0.014 },
					{ 0.05, -0.402, 0.012 },
					{ 0.15, -0.43, 0.016 },
					{ 0.2, -0.482, 0.013 },
					{ 0.125, -0.49, 0.011 },
					{ 0.265, -0.452, 0.013 },
					{ 0.31, -0.5, 0.014 },
				}
			do
				for s = -1, 1, 2 do
					if p[1] > 0 or s > 0 then
						b:Fill(oval(p[1] * s, p[2] + (if s > 0 then 0 else 0.008), p[3], p[3]), colour)
					end
				end
			end
		end,
	},
	spot = {
		name = "Beauty Spot",
		tier = 1,
		draw = function(b, c)
			b:Fill(oval(0.4, -0.55, 0.022, 0.022), mix(c.skin, 0x2A0C10, 0.8))
		end,
	},
	rosy = {
		name = "Rosy Circles",
		tier = 1,
		draw = function(b, c)
			for s = -1, 1, 2 do
				b:Fill(oval(0.6 * s, -0.54, 0.125, 0.125), mix(0xFF6F86, c.skin, 0.12))
				b:Fill(oval(0.6 * s - 0.045, -0.5, 0.026, 0.017, 30), 0xFFFFFF, { alpha = 0.6 })
			end
		end,
	},
	tincheeks = {
		name = "Tin Toy Cheeks",
		tier = 1,
		draw = function(b, c)
			for s = -1, 1, 2 do
				b:Fill(oval(0.56 * s, -0.56, 0.125, 0.125), mix(0xE8242C, c.lash, 0.5))
				b:Fill(oval(0.56 * s, -0.56, 0.108, 0.108), 0xEE2B32)
				b:Fill(oval(0.56 * s - 0.04, -0.52, 0.026, 0.017, 30), 0xFFFFFF, { alpha = 0.7 })
			end
		end,
	},
	plaster = {
		name = "Plaster",
		tier = 1,
		draw = function(b, c)
			local u, v = 0, -0.405
			b:Fill(oval(u, v, 0.172, 0.068, -5, 3.6), mix(0xE8B27A, c.lash, 0.62))
			local inside = b:Fill(
				oval(u, v, 0.157, 0.053, -5, 3.6),
				{ colours = { 0xFFDDB0, 0xF7C88F, 0xEDB377 }, from = v + 0.05, to = v - 0.05 }
			)
			b:Fill(oval(u, v, 0.05, 0.053, -5, 5), 0xFFEFD2, { inside = inside })
			for x = -1, 1, 2 do
				for y = -1, 1, 2 do
					b:Fill(oval(u + x * 0.018, v + y * 0.018, 0.007, 0.007), 0xD09A5C)
					b:Fill(oval(u + x * 0.09 + 0.004 * y, v + y * 0.018 - x * 0.007, 0.007, 0.007), 0xD09A5C)
				end
			end
		end,
	},
	star = { name = "Cheek Star", tier = 1, draw = sticker(Shapes.star, 0xFFD534, 0.105, 10, -1) },
	heart = { name = "Cheek Heart", tier = 1, draw = sticker(Shapes.heart, 0xFF5277, 0.105, -8) },
	scratches = {
		name = "Three Scratches",
		tier = 1,
		draw = function(b, c)
			for i = -1, 1 do
				local v = -0.54 + i * 0.066
				claw(b, {
					{ 0.42 + math.abs(i) * 0.02, v + 0.012 },
					{ 0.52, v },
					{ 0.62, v - 0.012 },
					{ 0.72, v - 0.034 },
				}, 0.03, mix(c.skin, 0xFFF3E2, 0.82))
			end
		end,
	},
	stripes = {
		name = "Team Stripes",
		tier = 1,
		draw = function(b, c)
			for i = 0, 1 do
				local v = -0.5 - i * 0.092
				b:Stroke(
					{ { 0.42, v - 0.018 }, { 0.58, v }, { 0.74, v + 0.034 } },
					{ 0.05, 0.054, 0.046 },
					c.glow
				)
				b:Stroke(
					{ { 0.43, v - 0.006 }, { 0.58, v + 0.012 }, { 0.73, v + 0.044 } },
					{ 0.004, 0.012, 0.004 },
					0xFFFFFF,
					{ alpha = 0.6 }
				)
			end
		end,
	},
	paint = {
		name = "Wild Stripes",
		tier = 2,
		draw = function(b)
			for s = -1, 1, 2 do
				for i = 0, 2 do
					local v = -0.475 - i * 0.092
					claw(b, {
						{ (0.36 + 0.035 * i) * s, v - 0.05 },
						{ 0.5 * s, v - 0.03 },
						{ 0.65 * s, v - 0.004 },
						{ 0.82 * s, v + 0.05 },
					}, 0.048, 0xE02B2B)
				end
			end
		end,
	},
	tear = {
		name = "Painted Tear",
		tier = 2,
		draw = function(b, c)
			b:Fill(Shapes.drop(0.46, -0.6, 0.125, 0), mix(0x2A78D8, c.lash, 0.5))
			b:Fill(
				Shapes.drop(0.46, -0.602, 0.104, 0),
				{ colours = { 0xBFEFFF, 0x5CC3FF, 0x2F8DF0 }, from = -0.5, to = -0.7 }
			)
			b:Fill(oval(0.438, -0.63, 0.014, 0.024, -12), 0xFFFFFF)
		end,
	},
	paw = { name = "Paw Print", tier = 2, draw = sticker(Shapes.paw, 0x6B3A2A, 0.105, -14) },
	fox = {
		name = "Fox Cheeks",
		tier = 2,
		draw = function(b, c)
			-- Two strokes of a brush on every cheek, sharp at the outer end.
			local red = mix(0xE8382A, c.skin or 0xE8382A, 0.08)
			for s = -1, 1, 2 do
				for i = 0, 1 do
					local v = -0.5 - i * 0.11
					b:Stroke({
						{ 0.44 * s, v - 0.03 },
						{ 0.58 * s, v - 0.006 },
						{ (0.76 - 0.03 * i) * s, v + 0.036 },
					}, { 0.03, 0.058, 0.004 }, red)
				end
			end
		end,
	},
	daisy = {
		name = "Daisy",
		tier = 2,
		draw = function(b, c)
			b:Fill(Shapes.flower(CU, CV, 0.138, 8, 6), mix(0xB9A9C8, c.lash, 0.55))
			b:Fill(
				Shapes.flower(CU, CV, 0.118, 8, 6),
				{ colours = { 0xFFFFFF, 0xFFFFFF, 0xEDE6FF }, from = CV + 0.1, to = CV - 0.12 }
			)
			b:Fill(oval(CU, CV, 0.042, 0.042), 0xE89A1C)
			b:Fill(oval(CU - 0.004, CV + 0.004, 0.034, 0.034), 0xFFCB3C)
		end,
	},
	leaf = {
		name = "Green Leaf",
		tier = 2,
		draw = function(b, c)
			local put = sticker(Shapes.leaf, 0x4CBB3F, 0.12, -52)
			put(b, c)
			b:Stroke(
				{ { CU - 0.105, CV - 0.086 }, { CU - 0.02, CV - 0.016 }, { CU + 0.06, CV + 0.046 } },
				{ 0.02, 0.014, 0.004 },
				0x1F6E2C
			)
		end,
	},
	moon = {
		name = "Moon on the Brow",
		tier = 2,
		draw = function(b, c)
			b:Fill(Shapes.moon(0.012, 0.42, 0.116, 28), mix(0xE8A81C, c.lash, 0.62))
			b:Fill(
				Shapes.moon(0.008, 0.42, 0.094, 28),
				{ colours = { 0xFFF3B0, 0xFFDB4D, 0xF5B52A }, from = 0.52, to = 0.33 }
			)
		end,
	},
	note = {
		name = "Little Tune",
		tier = 2,
		draw = function(b, c)
			local function at(grow: number, paint: any)
				local w = grow
				b:Fill(oval(0.485, -0.62, 0.04 + w, 0.03 + w, 18), paint)
				b:Fill(oval(0.625, -0.585, 0.04 + w, 0.03 + w, 18), paint)
				b:Stroke({ { 0.516, -0.612 }, { 0.516, -0.46 } }, 0.02 + w * 2, paint)
				b:Stroke({ { 0.656, -0.577 }, { 0.656, -0.425 } }, 0.02 + w * 2, paint)
				b:Stroke({ { 0.516, -0.47 }, { 0.656, -0.435 } }, 0.044 + w * 2, paint)
			end
			at(0.016, mix(0xFFB52A, c.lash, 0.66))
			at(0, 0xFFD23C)
		end,
	},
	scar = {
		name = "Sewn Scar",
		tier = 2,
		draw = function(b, c)
			local light = mix(c.skin, 0xFFE9DA, 0.72)
			local a, z = { 0.44, -0.69 }, { 0.73, -0.42 }
			b:Stroke({ a, { 0.57, -0.545 }, z }, { 0.008, 0.024, 0.008 }, light)
			for i = 0, 3 do
				local t = 0.16 + i * 0.225
				local u, v = a[1] + (z[1] - a[1]) * t, a[2] + (z[2] - a[2]) * t
				b:Stroke({ { u - 0.034, v + 0.036 }, { u + 0.034, v - 0.036 } }, 0.018, light)
			end
		end,
	},
	bolt = {
		name = "Lightning",
		tier = 3,
		draw = function(b, c)
			-- From the brow through the eye to the cheek.
			local function path(grow: number): any
				local out = {}
				for _, p in
					{
						{ -0.3, 0.56 },
						{ -0.68, 0.1 },
						{ -0.5, 0.12 },
						{ -0.62, -0.32 },
						{ -0.5, -0.36 },
						{ -0.5, -0.74 },
						{ -0.24, -0.26 },
						{ -0.36, -0.24 },
						{ -0.2, 0.2 },
						{ -0.4, 0.17 },
					}
				do
					local u, v = p[1] + 0.43, p[2] + 0.06
					local far = math.max(math.sqrt(u * u + v * v), 0.01)
					table.insert(out, p[1] + u / far * grow)
					table.insert(out, p[2] + v / far * grow)
				end
				return Shapes.wound(out)
			end
			b:Fill(path(0.022), mix(0xE8A81C, c.lash, 0.6))
			b:Fill(path(0), { colours = { 0xFFF29A, 0xFFDD33, 0xFFB820 }, from = 0.5, to = -0.7 })
		end,
	},
	sun = {
		name = "Sun Eye",
		tier = 3,
		draw = function(b, c)
			local u, v = -0.45, -0.14
			for pass = 1, 2 do
				local more = if pass == 1 then 0.018 else 0
				local rim = mix(0xE8921C, c.lash, 0.5)
				for i = 0, 11 do
					local a = math.rad(i * 30 + 15)
					local s, k = math.sin(a), math.cos(a)
					local far, half = (if i % 2 == 0 then 0.56 else 0.47) + more * 1.8, 0.062 + more
					b:Fill(
						Shapes.wound({
							u + k * 0.34 - s * half,
							v + s * 0.36 + k * half,
							u + k * far,
							v + s * far * 1.05,
							u + k * 0.34 + s * half,
							v + s * 0.36 - k * half,
						}),
						if pass == 1 then rim elseif i % 2 == 0 then 0xFFC22A else 0xFFE06A
					)
				end
				b:Fill(Shapes.ring(u, v, 0.335, 0.36, 0.05 + more * 2), if pass == 1 then rim else 0xFFCF3C)
			end
		end,
	},
	scales = {
		name = "Sea Scales",
		tier = 3,
		draw = function(b, c)
			-- From below up: every row lies over the one under it.
			local rim = mix(0x14708C, c.lash, 0.25)
			for s = -1, 1, 2 do
				for r = 3, 0, -1 do
					for i = 0, 4 - r do
						local u = (0.42 + i * 0.092 + r * 0.046) * s
						local v = -0.47 - r * 0.062
						b:Fill(oval(u, v, 0.05, 0.062), rim)
						b:Fill(
							oval(u, v + 0.008, 0.04, 0.054),
							{ colours = { 0x35B8C8, 0x5FE0DC, 0xC8FFF2 }, from = v + 0.03, to = v - 0.055 }
						)
					end
				end
			end
		end,
	},
	snow = {
		name = "Snowflake",
		tier = 3,
		draw = function(b, c)
			b:Fill(Shapes.snow(CU, CV, 0.15, 0.32), mix(0x4C86D8, c.lash, 0.4))
			b:Fill(Shapes.snow(CU, CV, 0.138, 0.16), 0xF2FBFF)
		end,
	},
	flames = {
		name = "Cheek Flames",
		tier = 3,
		draw = function(b, c)
			for s = -1, 1, 2 do
				for _, p in { { 0.64, -0.55, 0.15 }, { 0.49, -0.6, 0.11 }, { 0.76, -0.56, 0.1 } } do
					local wide = -s
					b:Fill(Shapes.flame(p[1] * s, p[2], p[3] + 0.014, 0, wide), mix(0xD8301A, c.lash, 0.5))
				end
				for _, p in { { 0.64, -0.55, 0.15 }, { 0.49, -0.6, 0.11 }, { 0.76, -0.56, 0.1 } } do
					b:Fill(
						Shapes.flame(p[1] * s, p[2], p[3], 0, -s),
						{ colours = { 0xF23A1E, 0xFF8A24, 0xFFD84A }, from = p[2] + p[3], to = p[2] - p[3] }
					)
					b:Fill(Shapes.drop(p[1] * s, p[2] - p[3] * 0.46, p[3] * 0.4), 0xFFF3A8)
				end
			end
		end,
	},
	wave = {
		name = "Great Wave",
		tier = 3,
		draw = function(b, c)
			local function body(grow: number): any
				return Shapes.wound(Shapes.curve({
					{
						{ 0.16, -0.78 - grow },
						{ 0.38, -0.72 + grow },
						{ 0.5, -0.56 + grow },
						{ 0.63, -0.42 + grow },
						{ 0.78 + grow, -0.44 + grow },
						{ 0.8 + grow, -0.55 },
					},
					{
						{ 0.8 + grow, -0.55 },
						{ 0.72, -0.51 - grow },
						{ 0.655, -0.55 - grow },
						{ 0.66, -0.63 },
						{ 0.75, -0.7 },
						{ 0.84, -0.71 },
					},
					{
						{ 0.84, -0.71 },
						{ 0.72, -0.84 - grow },
						{ 0.42, -0.9 - grow },
						{ 0.16, -0.78 - grow },
					},
				}, 7))
			end
			b:Fill(body(0.018), mix(0x1A4FB0, c.lash, 0.45))
			local inside =
				b:Fill(body(0), { colours = { 0x6FD8FF, 0x2F9BF0, 0x1D62D0 }, from = -0.42, to = -0.86 })
			b:Stroke(
				{ { 0.26, -0.79 }, { 0.46, -0.71 }, { 0.57, -0.57 }, { 0.66, -0.49 } },
				{ 0.006, 0.03, 0.03, 0.01 },
				0xBDF1FF,
				{ inside = inside }
			)
			b:Stroke(
				{ { 0.42, -0.84 }, { 0.58, -0.76 }, { 0.64, -0.66 } },
				{ 0.006, 0.026, 0.006 },
				0x8FE2FF,
				{ inside = inside }
			)
			b:Stroke(
				{ { 0.56, -0.46 }, { 0.66, -0.41 }, { 0.78, -0.445 }, { 0.8, -0.54 } },
				{ 0.012, 0.042, 0.046, 0.03 },
				0xFFFFFF
			)
		end,
	},
	gem = {
		name = "Ruby",
		tier = 3,
		draw = function(b, c)
			local u, v = 0.45, -0.6
			b:Fill(Shapes.diamond(u, v, 0.14), mix(0xB01030, c.lash, 0.5))
			b:Fill(Shapes.diamond(u, v, 0.118), 0xF03050)
			b:Fill(Shapes.wound({ u, v + 0.118, u - 0.075, v, u, v }), 0xFF8AA0)
			b:Fill(Shapes.wound({ u, v - 0.118, u + 0.075, v, u, v }), 0xB8163C)
			b:Fill(Shapes.glint(u - 0.028, v + 0.04, 0.034), 0xFFFFFF)
		end,
	},
	sparkles = {
		name = "Gold Dust",
		tier = 3,
		draw = function(b, c)
			for s = -1, 1, 2 do
				for _, p in
					{
						{ 0.52, -0.5, 0.066 },
						{ 0.68, -0.57, 0.082 },
						{ 0.5, -0.645, 0.046 },
						{ 0.78, -0.45, 0.04 },
					}
				do
					b:Fill(Shapes.glint(p[1] * s, p[2], p[3] + 0.018), mix(0xE09A1C, c.skin, 0.3))
					b:Fill(Shapes.glint(p[1] * s, p[2], p[3]), 0xFFEFA0)
				end
				for _, p in { { 0.6, -0.48 }, { 0.6, -0.66 }, { 0.44, -0.57 }, { 0.76, -0.65 } } do
					b:Fill(oval(p[1] * s, p[2], 0.012, 0.012), 0xFFD64A)
				end
			end
		end,
	},
	honey = {
		name = "Honey Drip",
		tier = 3,
		draw = function(b, c)
			local function form(grow: number): any
				local g = grow
				return Shapes.wound(smooth({
					{ 0.35 - g, -0.47 },
					{ 0.56, -0.43 + g },
					{ 0.79 + g, -0.46 },
					{ 0.79 + g, -0.55 },
					{ 0.75, -0.605 - g },
					{ 0.71, -0.56 - g },
					{ 0.675 + g * 0.5, -0.545 - g },
					{ 0.655 + g, -0.64 },
					{ 0.605, -0.79 - g },
					{ 0.555 - g, -0.68 },
					{ 0.53 - g * 0.5, -0.55 - g },
					{ 0.495, -0.555 - g },
					{ 0.455, -0.645 - g },
					{ 0.41 - g, -0.6 },
					{ 0.385 - g, -0.53 },
				}, true, 6))
			end
			b:Fill(form(0.018), mix(0xC2700C, c.lash, 0.5))
			b:Fill(form(0), { colours = { 0xFFE07A, 0xFFB52A, 0xF0901A }, from = -0.44, to = -0.79 })
			b:Stroke(
				{ { 0.45, -0.478 }, { 0.54, -0.462 }, { 0.62, -0.464 } },
				{ 0.006, 0.02, 0.006 },
				0xFFF9DC
			)
			b:Fill(oval(0.59, -0.725, 0.011, 0.028), 0xFFF9DC)
		end,
	},
	rainbow = {
		name = "Rainbow",
		tier = 3,
		draw = function(b, c)
			local u, v = 0.6, -0.68
			for i, colour in
				{ mix(0x6A3AA8, c.lash, 0.5), 0xF04A4A, 0xFF9A2E, 0xFFE04A, 0x54CF5A, 0x4AA3FF, 0x9A6AF0 }
			do
				local r = if i == 1 then 0.225 else 0.232 - i * 0.026
				local arc, from = {}, if i == 1 then -5 else 0
				for k = 0, 16 do
					local a = math.rad(from + (180 - 2 * from) * k / 16)
					table.insert(arc, u + math.cos(a) * r)
					table.insert(arc, v + math.sin(a) * r)
				end
				for k = 16, 0, -1 do
					local a = math.rad(from + (180 - 2 * from) * k / 16)
					table.insert(arc, u + math.cos(a) * (if i == 1 then 0.034 else r - 0.027))
					table.insert(arc, v + math.sin(a) * (if i == 1 then 0.034 else r - 0.027))
				end
				b:Fill(Shapes.wound(arc), colour)
			end
			for s = -1, 1, 2 do
				for _, p in { { 0, 0.05 }, { -0.045, 0.036 }, { 0.045, 0.036 } } do
					b:Fill(
						oval(u + 0.128 * s + p[1], v - 0.006 + (if p[1] == 0 then 0.014 else 0), p[2], p[2]),
						0xFFFFFF
					)
				end
			end
		end,
	},
	butterfly = {
		name = "Butterfly",
		tier = 4,
		draw = function(b, c)
			-- One wing around her eye, its body beside the nose.
			local function wings(grow: number): any
				local out = {}
				for _, one in
					{
						{
							{ -0.2, -0.13 },
							{ -0.36, 0.16 + grow },
							{ -0.62, 0.37 + grow },
							{ -0.82 - grow, 0.33 + grow },
							{ -0.84 - grow, 0.08 },
							{ -0.7 - grow, -0.14 - grow },
						},
						{
							{ -0.2, -0.16 },
							{ -0.5, -0.12 + grow },
							{ -0.74 - grow, -0.24 },
							{ -0.74 - grow, -0.5 - grow },
							{ -0.54, -0.63 - grow },
							{ -0.36 + grow, -0.48 - grow },
						},
					}
				do
					table.insert(out, Shapes.wound(smooth(one, true, 7)))
				end
				return out
			end
			b:Fill(wings(0.024), mix(0x3A1E7A, c.lash, 0.4))
			local inside =
				b:Fill(wings(-0.012), { colours = { 0xE59CFF, 0xA66BF0, 0x5C8CFF }, from = 0.36, to = -0.6 })
			local vein = mix(0x3A1E7A, c.lash, 0.25)
			for _, p in { { -0.6, 0.34 }, { -0.78, 0.2 }, { -0.8, 0.0 }, { -0.7, -0.4 }, { -0.52, -0.58 } } do
				b:Stroke(
					{ { -0.24, -0.14 }, { (p[1] - 0.24) * 0.5, (p[2] - 0.14) * 0.5 + 0.02 }, p },
					{ 0.01, 0.018, 0.012 },
					vein,
					{ inside = inside }
				)
			end
			for _, p in
				{
					{ -0.74, 0.27, 0.03 },
					{ -0.78, 0.13, 0.022 },
					{ -0.62, 0.3, 0.02 },
					{ -0.66, -0.47, 0.026 },
					{ -0.55, -0.55, 0.018 },
				}
			do
				b:Fill(oval(p[1], p[2], p[3], p[3]), 0xFFFFFF, { inside = inside })
			end
			b:Stroke({ { -0.17, 0.02 }, { -0.185, -0.14 }, { -0.2, -0.32 } }, { 0.024, 0.05, 0.012 }, vein)
			b:Stroke({ { -0.17, 0.0 }, { -0.14, 0.18 }, { -0.21, 0.3 } }, { 0.016, 0.014, 0.022 }, vein)
		end,
	},
	third = {
		name = "Sleeping Third Eye",
		tier = 4,
		draw = function(b, c, look)
			local gold = 0xFFD24A
			b:Glow(
				0,
				0.4,
				0.24,
				0.17,
				if look.power then c.glow else 0xFFE28A,
				if look.power then 0.9 else 0.45
			)
			if look.power then
				-- Awake with her.
				b:Fill(oval(0, 0.4, 0.13, 0.075), c.lash)
				local white = b:Fill(oval(0, 0.4, 0.112, 0.058), 0xFFFFFF)
				b:Fill(oval(0, 0.4, 0.05, 0.056), c.glow, { inside = white })
				b:Fill(oval(0, 0.4, 0.02, 0.026), c.lash, { inside = white })
			else
				b:Stroke(
					{ { -0.125, 0.425 }, { -0.06, 0.375 }, { 0, 0.362 }, { 0.06, 0.375 }, { 0.125, 0.425 } },
					{ 0.01, 0.026, 0.03, 0.026, 0.01 },
					c.lash
				)
				for i = -1, 1 do
					b:Stroke({ { i * 0.056, 0.368 }, { i * 0.076, 0.32 } }, { 0.02, 0.004 }, c.lash)
				end
			end
			for i = -2, 2 do
				local a = math.rad(90 - i * 26)
				b:Stroke({
					{ math.cos(a) * 0.13, 0.4 + math.sin(a) * 0.09 },
					{ math.cos(a) * 0.19, 0.4 + math.sin(a) * 0.15 },
				}, { 0.026, 0.01 }, gold)
			end
		end,
	},
	golden = {
		name = "Mended with Gold",
		tier = 4,
		draw = function(b, c)
			for pass = 1, 2 do
				local paint = if pass == 1 then mix(0x9A5A10, c.skin, 0.25) else 0xFFD660
				local more = if pass == 1 then 0.022 else 0
				for _, l in
					{
						{
							{ -0.86, 0.28 },
							{ -0.64, 0.36 },
							{ -0.5, 0.29 },
							{ -0.33, 0.35 },
							{ -0.2, 0.22 },
							{ -0.12, 0.02 },
							{ -0.17, -0.2 },
							{ -0.1, -0.36 },
						},
						{ { -0.5, 0.29 }, { -0.46, 0.48 }, { -0.56, 0.68 } },
						{ { -0.33, 0.35 }, { -0.2, 0.52 }, { -0.22, 0.68 } },
						{
							{ -0.86, -0.52 },
							{ -0.66, -0.56 },
							{ -0.52, -0.5 },
							{ -0.4, -0.62 },
							{ -0.42, -0.84 },
						},
						{ { -0.52, -0.5 }, { -0.44, -0.42 } },
					}
				do
					for i = 1, #l - 1 do
						local t = (i - 1) / (#l - 1)
						b:Stroke(
							{ l[i], l[i + 1] },
							{ 0.03 - 0.012 * t + more, 0.024 - 0.012 * t + more },
							paint
						)
					end
				end
			end
		end,
	},
	circuit = {
		name = "Circuit",
		tier = 4,
		draw = function(b, c)
			for pass = 1, 2 do
				local paint = if pass == 1 then mix(c.glow, 0x10204A, 0.72) else mix(c.glow, 0xFFFFFF, 0.25)
				local more = if pass == 1 then 0.024 else 0
				for s = -1, 1, 2 do
					for _, l in
						{
							{ { 0.86, -0.44 }, { 0.72, -0.44 }, { 0.64, -0.52 }, { 0.46, -0.52 } },
							{ { 0.86, -0.54 }, { 0.76, -0.54 }, { 0.66, -0.64 }, { 0.56, -0.64 } },
							{ { 0.7, -0.6 }, { 0.7, -0.76 } },
						}
					do
						for i = 1, #l - 1 do
							b:Stroke(
								{ { l[i][1] * s, l[i][2] }, { l[i + 1][1] * s, l[i + 1][2] } },
								0.022 + more,
								paint
							)
						end
						local last = l[#l]
						b:Fill(oval(last[1] * s, last[2], 0.03 + more * 0.5, 0.03 + more * 0.5), paint)
					end
				end
			end
		end,
	},
}
