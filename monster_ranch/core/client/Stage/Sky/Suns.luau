--[[
	Suns: every world has its own sun, and every one of them has a face. Drawn with a Pen in the craft of the world.

	Size: degrees across the body. Layers from behind to the front; each is a picture of its own, so that it can move:
	  Size    how large its picture is, measured in bodies (1 = the picture's edge touches the body's edge)
	  Pixels  of the picture at full quality
	  Spin    degrees a second        Pulse  share it grows on the beat      Clear  transparency
	  Blink   true: closes now and then       At = { x, y }  from the middle, in halves of the body
	  Tilt    degrees                         Sway   degrees it swings to and fro
	  Fever   true: only there in a Fever     Draw(pen, look)     Open(pen, look)  its picture while the sun laughs
]]

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local cos, sin, rad = math.cos, math.sin, math.rad

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- Two round eyes with a light in them.
local function eyes(ink: Color3, size: number, apart: number)
	return function(pen)
		for side = -1, 1, 2 do
			pen:Dot(side * apart, 0, size, ink)
			pen:Dot(side * apart - size * 0.3, size * 0.36, size * 0.34, WHITE)
			pen:Dot(side * apart + size * 0.34, -size * 0.3, size * 0.16, WHITE)
		end
	end
end

local function smile(ink: Color3, width: number)
	return function(pen)
		pen:Arc(0, 0.5, 0.72, 215, 325, width, ink)
	end
end

local function laugh(ink: Color3, tongue: Color3)
	return function(pen)
		for i = 0, 18 do
			local t = i / 18
			pen:Box(0, 0.36 - t * 0.78, 1.3 * math.sqrt(math.max(1 - (t * 0.98) ^ 2.4, 0)), 0.06, ink)
		end
		pen:Dot(0, -0.16, 0.24, tongue)
	end
end

-- What every sun without glasses of its own puts on when the sky turns gold.
local SHADES = {
	Name = "Shades",
	Size = 1.12,
	Pixels = 256,
	At = { 0, 0.16 },
	Fever = true,
	Draw = function(pen)
		for _, pass in { { 0.045, WHITE }, { 0, rgb(0x17122E) } } do
			local more, colour = pass[1], pass[2]
			for side = -1, 1, 2 do
				pen:Line({ side * 0.56, 0.03, side * 0.22, 0.03 }, 0.36 + more * 2, colour)
				pen:Line({ side * 0.44, -0.08, side * 0.32, -0.08 }, 0.34 + more * 2, colour)
				pen:Line({ side * 0.6, 0.14, side * 0.88, 0.2 }, 0.08 + more, colour)
			end
			pen:Line({ -0.6, 0.17, 0.6, 0.17 }, 0.1 + more, colour)
		end
		for side = -1, 1, 2 do
			pen:Line({ side * 0.4 - 0.16, -0.06, side * 0.4 + 0.02, 0.13 }, 0.06, rgb(0x8FB6FF))
			pen:Line({ side * 0.4 - 0.02, -0.1, side * 0.4 + 0.12, 0.05 }, 0.03, rgb(0x8FB6FF))
		end
	end,
}

local function face(ink: Color3, tongue: Color3, more: any?): { any }
	local o = more or {}
	return {
		{
			Name = "Eyes",
			Size = 0.62,
			Pixels = 160,
			At = { 0, 0.14 },
			Blink = true,
			Draw = o.eyes or eyes(ink, 0.2, 0.62),
		},
		{
			Name = "Mouth",
			Size = 0.4,
			Pixels = 128,
			At = { 0, -0.2 },
			Draw = o.smile or smile(ink, 0.17),
			Open = o.laugh or laugh(ink, tongue),
		},
		SHADES,
	}
end

local function with(layers: { any }, more: { any }): { any }
	for _, layer in more do
		table.insert(layers, layer)
	end
	return layers
end

-- Wedges of light that turn slowly behind the sun.
local function burst(count: number, colour: Color3, clear: number, size: number): any
	return {
		Name = "Burst",
		Size = size,
		Pixels = 256,
		Spin = 2.5,
		Clear = clear,
		Draw = function(pen)
			for i = 0, count - 1 do
				local a = i / count * 2 * math.pi
				local far, wide = 0.94, math.pi * 0.94 / count
				pen:Line(
					{ cos(a) * 0.12, sin(a) * 0.12, cos(a) * (far - wide / 2), sin(a) * (far - wide / 2) },
					0.03,
					colour,
					wide
				)
			end
		end,
	}
end

local Suns = {}

Suns.toon = {
	Size = 15,
	Layers = with({
		burst(14, WHITE, 0.86, 5.6),
		{
			Name = "Rays",
			Size = 1.62,
			Pixels = 448,
			Spin = -7,
			Pulse = 0.05,
			Draw = function(pen, look)
				for _, pass in { { 0.035, look.paint.ink }, { 0, rgb(0xFFAE1F) } } do
					for i = 0, 11 do
						local a = i / 12 * 2 * math.pi
						local far = if i % 2 == 0 then 0.95 else 0.86
						pen:Line({
							cos(a) * 0.72,
							sin(a) * 0.72,
							cos(a) * (far - pass[1]),
							sin(a) * (far - pass[1]),
						}, 0.17 + pass[1] * 2, pass[2], 0.03 + pass[1] * 2)
					end
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.06,
			Pixels = 320,
			Draw = function(pen, look)
				pen:Dot(0, 0, 0.94, look.paint.ink)
				pen:Dot(0, 0, 0.88, rgb(0xFFC72E))
				pen:Dot(-0.03, 0.04, 0.8, rgb(0xFFDC45))
				pen:Dot(-0.14, 0.18, 0.55, rgb(0xFFE978))
				for side = -1, 1, 2 do
					pen:Dot(side * 0.56, -0.13, 0.14, rgb(0xFF8F5E), 0.75)
				end
			end,
		},
	}, face(rgb(0x2A1C4A), rgb(0xFF6B6B))),
}

Suns.jelly = {
	Size = 13,
	Layers = with({
		{
			Name = "Drops",
			Size = 1.7,
			Pixels = 320,
			Spin = 11,
			Pulse = 0.09,
			Draw = function(pen, look)
				local sweets = { look.paint.base, look.paint.third, look.paint.accent, WHITE }
				for i = 0, 11 do
					local a = i / 12 * 2 * math.pi
					local r = if i % 2 == 0 then 0.1 else 0.065
					local x, y = cos(a) * 0.84, sin(a) * 0.84
					pen:Dot(x, y, r, sweets[i % 4 + 1]:Lerp(look.paint.ink, 0.2))
					pen:Dot(x, y, r * 0.82, sweets[i % 4 + 1])
					pen:Dot(x - r * 0.3, y + r * 0.35, r * 0.26, WHITE)
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.04,
			Pixels = 320,
			Draw = function(pen, look)
				pen:Dot(0, 0, 0.95, look.paint.second:Lerp(look.paint.ink, 0.25))
				pen:Ball(0, 0, 0.9, look.paint.second, look.paint.accent:Lerp(WHITE, 0.25), 20)
				pen:Arc(0, 0, 0.74, 100, 165, 0.13, WHITE, 0.06)
				pen:Dot(-0.76, -0.02, 0.05, WHITE)
				pen:Arc(0, 0, 0.8, 290, 335, 0.05, rgb(0xFFD9EC), 0.03)
				for side = -1, 1, 2 do
					pen:Dot(side * 0.55, -0.15, 0.13, rgb(0xFF3D7F), 0.5)
				end
			end,
		},
	}, face(rgb(0x4A0F4E), rgb(0xFFB3D1), { eyes = eyes(rgb(0x4A0F4E), 0.25, 0.58) })),
}

Suns.clay = {
	Size = 14,
	Layers = with({
		{
			Name = "Rays",
			Size = 1.66,
			Pixels = 384,
			Spin = -4,
			Draw = function(pen, look)
				for i = 0, 9 do
					local a = i / 10 * 2 * math.pi + (i % 3) * 0.04
					local far = 0.9 + (i * 7 % 3) * 0.02
					local colour = if i % 2 == 0 then look.paint.second else look.paint.base
					local at = { cos(a) * 0.66, sin(a) * 0.66, cos(a) * far, sin(a) * far }
					pen:Line(at, 0.21, colour:Lerp(BLACK, 0.3), 0.07)
					pen:Line(
						{ at[1] - 0.012, at[2] + 0.014, at[3] - 0.012, at[4] + 0.014 },
						0.17,
						colour,
						0.045
					)
					pen:Line(
						{ at[1] - 0.03, at[2] + 0.04, at[3] - 0.02, at[4] + 0.02 },
						0.045,
						colour:Lerp(WHITE, 0.35),
						0.015
					)
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.04,
			Pixels = 320,
			Draw = function(pen, look)
				local orange = rgb(0xF2A33A)
				pen:Dot(0.02, -0.03, 0.95, orange:Lerp(BLACK, 0.35))
				pen:Ball(0, 0, 0.92, orange:Lerp(BLACK, 0.1), rgb(0xFFCB73), 16)
				-- Rolled up from one long string.
				local points = {}
				for i = 0, 90 do
					local t = i / 90
					local r = 0.06 + 0.8 * t
					table.insert(points, cos(t * 7.2 * math.pi) * r)
					table.insert(points, sin(t * 7.2 * math.pi) * r)
				end
				pen:Line(points, 0.028, orange:Lerp(BLACK, 0.26))
				for i = 1, #points, 2 do
					points[i] -= 0.012
					points[i + 1] += 0.024
				end
				pen:Line(points, 0.012, rgb(0xFFE0A3))
				for side = -1, 1, 2 do
					pen:Dot(side * 0.55, -0.16, 0.15, look.paint.base)
					pen:Dot(side * 0.55 - 0.02, -0.14, 0.12, look.paint.base:Lerp(WHITE, 0.18))
				end
			end,
		},
	}, face(rgb(0x4A2014), rgb(0xD9694A))),
}

Suns.plush = {
	Size = 13,
	Layers = with(
		{
			{
				Name = "String",
				Size = 6,
				Pixels = 384,
				Draw = function(pen, look)
					for i = 0, 40 do
						pen:Dot(0, 0.12 + i / 40 * 0.86, 0.006, look.paint.ink:Lerp(WHITE, 0.45))
					end
				end,
			},
			{
				Name = "Rays",
				Size = 1.6,
				Pixels = 384,
				Pulse = 0.03,
				Draw = function(pen, look)
					local cloth = { look.paint.base, look.paint.third, look.paint.accent, look.paint.second }
					for i = 0, 9 do
						local a = i / 10 * 2 * math.pi + 0.3
						local colour = cloth[i % 4 + 1]
						pen:Line(
							{ cos(a) * 0.62, sin(a) * 0.62, cos(a) * 0.86, sin(a) * 0.86 },
							0.3,
							colour:Lerp(look.paint.ink, 0.25),
							0.16
						)
						pen:Line(
							{ cos(a) * 0.62, sin(a) * 0.62, cos(a) * 0.86, sin(a) * 0.86 },
							0.26,
							colour,
							0.12
						)
						for k = 0, 3 do
							local r = 0.64 + k * 0.075
							pen:Line(
								{ cos(a) * r, sin(a) * r, cos(a) * (r + 0.04), sin(a) * (r + 0.04) },
								0.018,
								WHITE
							)
						end
					end
				end,
			},
			{
				Name = "Body",
				Size = 1.04,
				Pixels = 320,
				Draw = function(pen, look)
					local felt = rgb(0xFFD66E)
					pen:Dot(0, 0, 0.95, felt:Lerp(look.paint.ink, 0.22))
					pen:Ball(0, 0, 0.92, felt, rgb(0xFFEDB3), 12)
					for i = 0, 23 do
						local a = i / 24 * 360
						pen:Arc(0, 0, 0.82, a, a + 8, 0.035, WHITE)
					end
					for side = -1, 1, 2 do
						pen:Dot(side * 0.54, -0.16, 0.15, look.paint.base)
						for k = 0, 5 do
							local a = rad(k * 60)
							pen:Dot(side * 0.54 + cos(a) * 0.15, -0.16 + sin(a) * 0.15, 0.016, WHITE)
						end
					end
				end,
			},
		},
		face(rgb(0x5B3D6B), rgb(0xF59BBB), {
			eyes = function(pen)
				for side = -1, 1, 2 do
					local x = side * 0.6
					pen:Dot(x, 0, 0.27, rgb(0x4B2F5A))
					pen:Dot(x, 0.02, 0.22, rgb(0x7A5590))
					for k = 0, 3 do
						pen:Dot(
							x + (if k % 2 == 0 then -0.07 else 0.07),
							if k < 2 then 0.09 else -0.05,
							0.035,
							rgb(0x33203F)
						)
					end
					pen:Line({ x - 0.07, 0.09, x + 0.07, -0.05 }, 0.03, WHITE)
					pen:Line({ x + 0.07, 0.09, x - 0.07, -0.05 }, 0.03, WHITE)
				end
			end,
			smile = function(pen)
				pen:Arc(-0.26, 0.2, 0.28, 180, 360, 0.11, rgb(0x5B3D6B))
				pen:Arc(0.26, 0.2, 0.28, 180, 360, 0.11, rgb(0x5B3D6B))
			end,
		})
	),
}

-- A mirror ball in sunglasses.
Suns.foil = {
	Size = 15,
	Layers = {
		burst(10, rgb(0xFF8CE0), 0.8, 6),
		{
			Name = "Glints",
			Size = 1.9,
			Pixels = 320,
			Spin = 16,
			Pulse = 0.16,
			Draw = function(pen, look)
				for i = 0, 7 do
					local a = i / 8 * 2 * math.pi
					local x, y =
						cos(a) * (if i % 2 == 0 then 0.78 else 0.68),
						sin(a) * (if i % 2 == 0 then 0.78 else 0.68)
					local size = if i % 2 == 0 then 0.17 else 0.1
					local colour = if i % 2 == 0 then WHITE else look.paint.accent
					for k = 0, 3 do
						local b = k * math.pi / 2
						pen:Line({ x, y, x + cos(b) * size, y + sin(b) * size }, size * 0.34, colour, 0.004)
					end
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.04,
			Pixels = 384,
			Draw = function(pen, look)
				pen:Dot(0, 0, 0.95, look.paint.ink)
				pen:Dot(0, 0, 0.91, rgb(0x5A2B9C))
				local tones = { WHITE, look.paint.second, look.paint.accent, look.paint.base, rgb(0xC9B6FF) }
				for row = -5, 5 do
					local lat = row * 15.5
					local y, across = sin(rad(lat)), cos(rad(lat))
					local count = math.max(1, math.round(22 * across))
					for i = -count // 2, count // 2 do
						local lon = i * 180 / math.max(count, 1)
						if math.abs(lon) < 84 then
							local x, z = sin(rad(lon)) * across, cos(rad(lon)) * across
							local n = math.noise(row * 1.7, i * 2.3, 0.5)
							local tone = tones[(row * 7 + i * 3) % 5 + 1]
							local light =
								math.clamp(0.42 + 0.5 * (x * -0.45 + y * 0.6 + z * 0.4) + n * 0.7, 0.08, 1)
							pen:Box(
								x * 0.87,
								y * 0.87,
								0.115 * math.max(cos(rad(lon)), 0.2),
								0.2 * math.max(across, 0.3),
								rgb(0x3A1B78):Lerp(tone, light)
							)
						end
					end
				end
				pen:Arc(0, 0, 0.93, 0, 360, 0.05, look.paint.ink)
				pen:Dot(-0.42, 0.52, 0.09, WHITE, 0.85)
			end,
		},
		{
			Name = "Glasses",
			Size = 1.1,
			Pixels = 256,
			At = { 0, 0.12 },
			Draw = function(pen, look)
				for side = -1, 1, 2 do
					pen:Dot(side * 0.38, 0, 0.3, look.paint.base)
					pen:Dot(side * 0.38, 0, 0.245, rgb(0x160A2E))
					pen:Line({ side * 0.5, 0.12, side * 0.32, -0.1 }, 0.045, rgb(0xB98CFF))
					pen:Line({ side * 0.62, 0.06, side * 0.84, 0.12 }, 0.07, look.paint.base)
				end
				pen:Arc(0, -0.06, 0.13, 40, 140, 0.07, look.paint.base)
			end,
		},
		{
			Name = "Mouth",
			Size = 0.42,
			Pixels = 128,
			At = { 0, -0.3 },
			Draw = smile(rgb(0x160A2E), 0.22),
			Open = laugh(rgb(0x160A2E), rgb(0xFF3FA4)),
		},
	},
}

-- Rings of short brush marks.
Suns.painted = {
	Size = 16,
	Layers = with({
		{
			Name = "Rays",
			Size = 1.9,
			Pixels = 448,
			Spin = 3,
			Pulse = 0.03,
			Draw = function(pen, look)
				local paint = { rgb(0xFFF1B8), rgb(0xFFC93C), rgb(0xF28C28), look.paint.third }
				for ring = 1, 4 do
					local r = 0.6 + ring * 0.085
					local count = 15 + ring * 2
					for i = 0, count - 1 do
						local a = (i + ring * 0.4) / count * 360
						pen:Arc(0, 0, r, a, a + 300 / count, 0.062, paint[(i + ring) % 4 + 1], 0.016)
					end
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.06,
			Pixels = 384,
			Draw = function(pen)
				local paint = { rgb(0xFFD84D), rgb(0xFFC22E), rgb(0xFFE88A), rgb(0xFFAE2B) }
				pen:Dot(0, 0, 0.92, rgb(0xF59A23))
				for ring = 1, 8 do
					local r = ring * 0.107
					local count = 3 + ring * 2
					for i = 0, count - 1 do
						local a = (i + ring * 0.37) / count * 360
						pen:Arc(0, 0, r, a, a + 330 / count, 0.115, paint[(i * 3 + ring) % 4 + 1], 0.05)
					end
				end
				for side = -1, 1, 2 do
					pen:Arc(side * 0.52, -0.2, 0.06, 200, 380, 0.13, rgb(0xF26B4E), 0.06)
				end
			end,
		},
	}, face(rgb(0x3A2A1A), rgb(0xE4572E))),
}

-- The moon of the old pictures, in a top hat.
Suns.film = {
	Size = 18,
	Layers = with(
		{
			burst(18, WHITE, 0.9, 5.4),
			{
				Name = "Shine",
				Size = 1.55,
				Pixels = 320,
				Pulse = 0.08,
				Draw = function(pen)
					for i = 0, 15 do
						local a = i / 16 * 2 * math.pi + 0.1
						local far = if i % 2 == 0 then 0.95 else 0.86
						pen:Line(
							{ cos(a) * 0.76, sin(a) * 0.76, cos(a) * far, sin(a) * far },
							0.036,
							rgb(0xF6F1E2)
						)
					end
				end,
			},
			{
				Name = "Body",
				Size = 1.06,
				Pixels = 384,
				Draw = function(pen)
					pen:Dot(0, 0, 0.94, rgb(0x0B0B0C))
					pen:Dot(0, 0, 0.88, rgb(0xCFC9BA))
					pen:Dot(-0.07, 0.06, 0.8, rgb(0xF6F1E2))
					for _, hole in
						{
							{ 0.52, 0.5, 0.12 },
							{ -0.62, 0.42, 0.09 },
							{ 0.62, -0.42, 0.13 },
							{ -0.3, -0.72, 0.08 },
							{ 0.1, 0.74, 0.07 },
						}
					do
						pen:Dot(hole[1], hole[2], hole[3], rgb(0x9C978B))
						pen:Dot(hole[1] + 0.02, hole[2] - 0.02, hole[3] * 0.78, rgb(0xDAD5C6))
					end
					for side = -1, 1, 2 do
						pen:Dot(side * 0.55, -0.16, 0.13, rgb(0xB9B3A4))
					end
					pen:Dot(0, -0.02, 0.1, rgb(0x0B0B0C))
					pen:Dot(-0.03, 0.02, 0.03, WHITE)
				end,
			},
			{
				Name = "Hat",
				Size = 1.1,
				Pixels = 256,
				At = { 0.34, 1.02 },
				Tilt = 16,
				Draw = function(pen)
					pen:Line({ -0.62, -0.4, 0.62, -0.4 }, 0.17, rgb(0xF6F1E2))
					pen:Line({ -0.62, -0.4, 0.62, -0.4 }, 0.12, rgb(0x0B0B0C))
					pen:Box(0, 0.06, 0.8, 0.86, rgb(0xF6F1E2))
					pen:Box(0, 0.06, 0.74, 0.8, rgb(0x0B0B0C))
					pen:Box(0, -0.24, 0.74, 0.14, rgb(0xF6F1E2))
					pen:Box(-0.24, 0.12, 0.06, 0.5, rgb(0x6A675F))
				end,
			},
		},
		face(rgb(0x0B0B0C), rgb(0x9C978B), {
			eyes = function(pen)
				for side = -1, 1, 2 do
					local x = side * 0.52
					pen:Line({ x, -0.12, x, 0.16 }, 0.46, rgb(0x0B0B0C))
					pen:Line({ x, -0.12, x, 0.16 }, 0.38, WHITE)
					pen:Line({ x - 0.02, -0.12, x - 0.02, 0.04 }, 0.24, rgb(0x0B0B0C))
					-- The slice that is missing.
					pen:Line({ x - 0.02, 0.02, x + 0.12, 0.13 }, 0.02, WHITE, 0.13)
				end
			end,
		})
	),
}

-- Still asleep.
Suns.fluff = {
	Size = 17,
	Layers = {
		{
			Name = "Down",
			Size = 1.5,
			Pixels = 320,
			Pulse = 0.02,
			Draw = function(pen, look)
				for i = 0, 25 do
					local a = i / 26 * 2 * math.pi
					local r = 0.72 + 0.05 * sin(i * 2.7)
					pen:Dot(cos(a) * r, sin(a) * r, 0.17, look.paint.third:Lerp(WHITE, 0.45))
				end
				for i = 0, 25 do
					local a = i / 26 * 2 * math.pi + 0.1
					pen:Dot(cos(a) * 0.68 - 0.02, sin(a) * 0.68 + 0.03, 0.14, WHITE)
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.04,
			Pixels = 320,
			Draw = function(pen)
				pen:Ball(0, 0, 0.92, rgb(0xFFCFA6), rgb(0xFFF0D2), 18)
				for side = -1, 1, 2 do
					pen:Dot(side * 0.5, -0.18, 0.15, rgb(0xFF9C9C), 0.55)
					pen:Arc(side * 0.33, 0.16, 0.16, 200, 340, 0.05, rgb(0x5E4A78))
					for k = 0, 2 do
						local a = rad(215 + k * 55)
						pen:Line({
							side * 0.33 + cos(a) * 0.16,
							0.16 + sin(a) * 0.16,
							side * 0.33 + cos(a) * 0.23,
							0.16 + sin(a) * 0.23,
						}, 0.032, rgb(0x5E4A78))
					end
				end
				pen:Dot(0, -0.24, 0.075, rgb(0x5E4A78))
				pen:Dot(0, -0.25, 0.045, rgb(0xE8808C))
			end,
		},
		{
			Name = "Cap",
			Size = 1.5,
			Pixels = 320,
			At = { 0.1, 0.72 },
			Sway = 4,
			Draw = function(pen, look)
				local cloth, line = rgb(0x8E7CE0), rgb(0x5E4A9E)
				pen:Line({ -0.1, -0.18, 0.08, 0.32, 0.4, 0.42, 0.62, 0.12 }, 0.66, line, 0.1)
				pen:Line({ -0.1, -0.18, 0.08, 0.3, 0.4, 0.4, 0.62, 0.12 }, 0.6, cloth, 0.06)
				for i = 0, 2 do
					pen:Dot(-0.2 + i * 0.2, 0.02 + i * 0.12, 0.04, look.paint.third)
				end
				for i = -4, 4 do
					pen:Dot(-0.1 + i * 0.105, -0.28 - math.abs(i) * 0.012, 0.115, rgb(0xE6E0FF))
				end
				for i = -4, 4 do
					pen:Dot(-0.11 + i * 0.105, -0.26 - math.abs(i) * 0.012, 0.09, WHITE)
				end
				pen:Dot(0.64, 0.06, 0.13, rgb(0xE6E0FF))
				pen:Dot(0.62, 0.08, 0.1, WHITE)
			end,
		},
		SHADES,
	},
}

-- There is no air up here: it needs its sunglasses.
Suns.moon = {
	Size = 8.5,
	Layers = {
		{
			Name = "Rays",
			Size = 4.2,
			Pixels = 448,
			Spin = 2,
			Pulse = 0.05,
			Draw = function(pen)
				for i = 0, 15 do
					local a = i / 16 * 2 * math.pi
					local far = if i % 4 == 0 then 0.98 elseif i % 2 == 0 then 0.66 else 0.42
					pen:Line({ 0, 0, cos(a) * far, sin(a) * far }, 0.075, rgb(0xCFE2FF), 0.002)
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.06,
			Pixels = 256,
			Draw = function(pen)
				pen:Dot(0, 0, 0.94, rgb(0xB9D4FF))
				pen:Ball(0, 0, 0.88, rgb(0xE8F1FF), WHITE, 10)
				pen:Arc(0.03, -0.1, 0.36, 230, 330, 0.08, rgb(0x3B5C9A), 0.05)
			end,
		},
		{
			Name = "Glasses",
			Size = 1.16,
			Pixels = 224,
			At = { 0, 0.16 },
			Draw = function(pen)
				for side = -1, 1, 2 do
					pen:Line({ side * 0.5, 0.02, side * 0.24, 0.02 }, 0.34, rgb(0x0C1230))
					pen:Line({ side * 0.5, 0.1, side * 0.36, -0.06 }, 0.05, rgb(0x6FA8FF))
					pen:Line({ side * 0.6, 0.12, side * 0.86, 0.18 }, 0.06, rgb(0x0C1230))
				end
				pen:Line({ -0.62, 0.17, 0.62, 0.17 }, 0.07, rgb(0x0C1230))
			end,
		},
	},
}

-- The moon over the Patchwork (Painters/night): large and full, asleep in her cap. She smiles in her sleep; when the player has done
-- something great she opens her eyes and laughs.
Suns.night = {
	Size = 15,
	Layers = {
		{
			Name = "Halo",
			Size = 2.6,
			Pixels = 256,
			Pulse = 0.02,
			Draw = function(pen)
				for i = 0, 17 do
					pen:Dot(0, 0, 0.98 - i * 0.035, rgb(0xF3EFD6), 0.022)
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.06,
			Pixels = 384,
			Draw = function(pen)
				pen:Dot(0, 0, 0.94, rgb(0x2B2850))
				pen:Dot(0, 0, 0.88, rgb(0xD9CBB8))
				pen:Dot(-0.05, 0.05, 0.82, rgb(0xF3E7C8))
				pen:Dot(-0.12, 0.13, 0.68, rgb(0xFFF6DC))
				for _, at in
					{
						{ 0.52, 0.34, 0.13 },
						{ 0.36, -0.58, 0.16 },
						{ -0.62, -0.3, 0.1 },
						{ 0.68, -0.12, 0.08 },
					}
				do
					pen:Dot(at[1], at[2], at[3], rgb(0xD3C2AC))
					pen:Dot(at[1] + 0.02, at[2] - 0.025, at[3] * 0.82, rgb(0xE6D8BE))
				end
				for side = -1, 1, 2 do
					pen:Dot(side * 0.46, -0.2, 0.13, rgb(0xF7A8A0), 0.7)
				end
			end,
		},
		{
			Name = "Eyes",
			Size = 0.72,
			Pixels = 192,
			At = { 0, -0.02 },
			Draw = function(pen)
				for side = -1, 1, 2 do
					pen:Arc(side * 0.46, 0.14, 0.25, 205, 335, 0.085, rgb(0x2B2850))
					pen:Line({ side * 0.7, 0.02, side * 0.82, -0.05 }, 0.06, rgb(0x2B2850), 0.03)
				end
			end,
			Open = eyes(rgb(0x2B2850), 0.2, 0.44),
		},
		{
			Name = "Mouth",
			Size = 0.3,
			Pixels = 96,
			At = { 0, -0.36 },
			Awake = true,
			Draw = smile(rgb(0x2B2850), 0.17),
			Open = laugh(rgb(0x2B2850), rgb(0xFF7C86)),
		},
		{
			Name = "Cap",
			Size = 1.9,
			Pixels = 448,
			Sway = 1.6,
			Draw = function(pen)
				-- A long cap that has slipped to one side, its end hangs down with a pompom. Units: 1.9 bodies to the edge.
				local way = { -0.02, 0.42, 0.1, 0.62, 0.34, 0.74, 0.54, 0.64, 0.68, 0.42, 0.74, 0.16 }
				pen:Line(way, 0.62, rgb(0x2B2850), 0.1)
				pen:Line(way, 0.56, rgb(0x7D6BC2), 0.05)
				for _, at in
					{
						{ -0.13, 0.55, 0.07 },
						{ 0.14, 0.6, 0.085 },
						{ 0.36, 0.76, 0.06 },
						{ 0.6, 0.55, 0.045 },
					}
				do
					for k = 0, 4 do -- small stars on the cloth
						local a = math.rad(90 + k * 72)
						pen:Line(
							{ at[1], at[2], at[1] + cos(a) * at[3], at[2] + sin(a) * at[3] },
							at[3] * 0.62,
							rgb(0xFFE59A),
							0.006
						)
					end
				end
				local band = { -0.43, 0.2, -0.24, 0.32, 0, 0.37, 0.24, 0.32, 0.43, 0.2 }
				pen:Line(band, 0.17, rgb(0x2B2850))
				pen:Line(band, 0.12, rgb(0xFFF6E2))
				pen:Dot(0.75, 0.08, 0.12, rgb(0x2B2850))
				pen:Dot(0.75, 0.08, 0.095, rgb(0xFFF6E2))
			end,
		},
	},
}

-- The moon of the feast: she has the ears of a fox, red marks on her cheeks, and looks as if she had stolen something.
Suns.shrine = {
	Size = 17,
	Layers = with({
		{
			Name = "Halo",
			Size = 2.4,
			Pixels = 384,
			Pulse = 0.04,
			Clear = 0.3,
			Draw = function(pen)
				for i = 0, 11 do
					pen:Dot(0, 0, 0.98 - i * 0.05, rgb(0xFFE3B8), 0.045)
				end
				for i = 0, 15 do -- a ring of small flames
					local a = i / 16 * 2 * math.pi
					pen:Dot(cos(a) * 0.72, sin(a) * 0.72, 0.034, rgb(0xFFF3D0))
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.5,
			Pixels = 448,
			Tilt = -7,
			Draw = function(pen)
				local ink, paper, cold, red = rgb(0x3A2468), rgb(0xFFF6E0), rgb(0xE9C9E8), rgb(0xE8392B)
				for _, pass in { { 0.04, ink }, { 0, paper } } do
					for side = -1, 1, 2 do -- an ear: its rows get shorter towards the tip
						for i = 0, 60 do
							local u = i / 60
							local wide = (0.5 * (1 - u) ^ 0.8 + 0.03) + pass[1] * 2.2
							pen:Box(
								side * (0.33 + 0.2 * u),
								0.24 + 0.62 * u + pass[1] * u,
								wide,
								0.02,
								pass[2]
							)
						end
					end
					pen:Dot(0, 0, 0.66 + pass[1], pass[2])
				end
				for side = -1, 1, 2 do
					for i = 0, 40 do
						local u = i / 40
						pen:Box(
							side * (0.41 + 0.1 * u),
							0.42 + 0.35 * u,
							0.24 * (1 - u) ^ 0.8 + 0.01,
							0.02,
							red
						)
					end
				end
				-- Her cold side: a crescent, and three craters.
				for i = 0, 20 do
					local a = rad(-112 + i * 5.6)
					pen:Dot(cos(a) * 0.57, sin(a) * 0.57, 0.085 * sin(i / 20 * math.pi) ^ 0.7 + 0.004, cold)
				end
				pen:Dot(-0.4, -0.38, 0.07, cold)
				pen:Dot(-0.25, -0.47, 0.035, cold)
				pen:Dot(0.42, -0.28, 0.06, rgb(0xD9B0DE))
				-- Marks: one on the brow, two strokes on each cheek.
				pen:Line({ 0, 0.42, 0, 0.27 }, 0.11, red, 0.03)
				for side = -1, 1, 2 do
					pen:Line({ side * 0.56, -0.02, side * 0.38, -0.08 }, 0.05, red, 0.015)
					pen:Line({ side * 0.54, -0.15, side * 0.38, -0.17 }, 0.045, red, 0.015)
				end
			end,
		},
		{
			Name = "Eyes",
			Size = 0.86,
			Pixels = 224,
			At = { 0, 0.07 },
			Tilt = -7,
			Draw = function(pen)
				for side = -1, 1, 2 do -- two bows: she smiles with her eyes shut
					pen:Arc(side * 0.44, -0.16, 0.27, 28, 152, 0.1, rgb(0x3A2468), 0.1)
				end
			end,
		},
		{
			Name = "Mouth",
			Size = 0.5,
			Pixels = 160,
			At = { 0, -0.2 },
			Tilt = -7,
			Draw = function(pen)
				local ink = rgb(0x3A2468)
				pen:Dot(0, 0.42, 0.13, ink)
				for side = -1, 1, 2 do
					pen:Arc(
						side * 0.25,
						0.3,
						0.25,
						if side < 0 then 185 else 230,
						if side < 0 then 310 else 355,
						0.09,
						ink
					)
				end
			end,
			Open = function(pen)
				local ink = rgb(0x3A2468)
				pen:Dot(0, 0.42, 0.13, ink)
				for i = 0, 16 do
					local t = i / 16
					pen:Box(0, 0.14 - t * 0.68, 0.94 * math.sqrt(math.max(1 - t ^ 2.2, 0)), 0.06, ink)
				end
				pen:Dot(0, -0.32, 0.18, rgb(0xFF7F96))
			end,
		},
	}, { SHADES }),
}

-- The sun of the bay plays monster: a hood of cardboard, teeth cut with scissors, two eyes painted on it, and under them its
-- own face, very pleased.
Suns.kaiju = {
	Size = 17,
	Layers = with({
		{
			Name = "Rays",
			Size = 2.3,
			Pixels = 384,
			Spin = 3,
			Pulse = 0.05,
			Draw = function(pen)
				for i = 0, 11 do
					local a = i / 12 * 2 * math.pi
					local far = if i % 2 == 0 then 0.96 else 0.78
					pen:Line({ 0, 0, cos(a) * far, sin(a) * far }, 0.16, rgb(0xFFD85A), 0.05)
				end
			end,
		},
		{
			Name = "Body",
			Size = 1.5,
			Pixels = 448,
			Tilt = -5,
			Draw = function(pen)
				local ink, board, dark, cream = rgb(0x4A2418), rgb(0xE0A266), rgb(0xB9773F), rgb(0xFFF6DC)
				for _, pass in { { 0.045, ink }, { 0, board } } do
					local more, colour = pass[1], pass[2]
					for side = -1, 1, 2 do -- horns
						pen:Line(
							{ side * 0.42, 0.6, side * 0.6, 0.78, side * 0.58, 0.93 },
							0.24 + more * 2,
							colour,
							0.03 + more
						)
					end
					pen:Box(0, 0.32, 1.36 + more * 2, 0.86 + more * 2, colour)
				end
				pen:Dot(0, -0.16, 0.7, ink)
				pen:Ball(0, -0.16, 0.65, rgb(0xFFB930), rgb(0xFFE27A), 14)
				-- The edge of the hood over its brow, and the teeth that hang from it.
				pen:Box(0, 0.5, 1.36, 0.5, board)
				pen:Box(0, 0.7, 1.36, 0.1, dark)
				for k = -3, 3 do
					for i = 0, 16 do
						pen:Box(k * 0.19, 0.27 - i / 16 * 0.2, 0.2 * (1 - i / 16) + 0.01, 0.02, ink)
					end
					for i = 0, 14 do
						pen:Box(k * 0.19, 0.28 - i / 14 * 0.16, 0.15 * (1 - i / 14) + 0.005, 0.02, cream)
					end
				end
				for side = -1, 1, 2 do
					pen:Dot(side * 0.33, 0.5, 0.17, ink)
					pen:Dot(side * 0.33, 0.5, 0.135, cream)
					pen:Dot(side * 0.33 + 0.045, 0.5 + side * 0.045, 0.06, ink)
					pen:Dot(side * 0.42, -0.34, 0.1, rgb(0xFF7A3C), 0.75)
				end
			end,
		},
		{
			Name = "Eyes",
			Size = 0.8,
			Pixels = 224,
			At = { 0, -0.12 },
			Tilt = -5,
			Blink = true,
			Draw = eyes(rgb(0x4A2418), 0.17, 0.42),
		},
		{
			Name = "Mouth",
			Size = 0.46,
			Pixels = 160,
			At = { 0, -0.44 },
			Tilt = -5,
			Draw = smile(rgb(0x4A2418), 0.14),
			Open = laugh(rgb(0x4A2418), rgb(0xFF7F6A)),
		},
	}, { SHADES }),
}

return Suns
