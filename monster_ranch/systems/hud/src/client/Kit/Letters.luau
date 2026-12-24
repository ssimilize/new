--!native
--[[
	Letters: our own alphabet, sewn in satin stitch. Capitals, digits, signs and all accents of Spanish and Portuguese.
	Pure Luau.

		Letters.has(text) -> boolean                       can all of it be sewn? (small letters become capitals)
		Letters.width(text, tall) -> points                how long the word gets, `tall` = height of a capital
		Letters.paint(text, tall, colour, shade, density, options?, pause?) -> pixels, width, height
		    options = { seed?, ink = true? (drawn, not sewn), edge = Color3? (a second thread around it) }
	The picture has Letters.AIR points of air on all sides, and above the capitals room for accents (Letters.HAT * tall).
]]

local Letters = { AIR = 4, HAT = 0.32 }

local floor, sqrt, sin, max, min, abs = math.floor, math.sqrt, math.sin, math.max, math.min, math.abs

-- Ten units tall. { width, stroke ... }; a stroke that begins with "~" is drawn as one soft curve through its points.
local GLYPHS: { [string]: { any } } = {
	A = { 7, { 0, 10, 3.5, 0, 7, 10 }, { 1.3, 6.7, 5.7, 6.7 } },
	B = {
		6,
		{ 0, 10, 0, 0 },
		{ "~", 0, 0, 3.4, 0.1, 5.2, 2.4, 3.4, 4.6, 0, 4.7 },
		{ "~", 0, 4.7, 3.9, 4.8, 6, 7.3, 3.9, 9.9, 0, 10 },
	},
	C = { 6.4, { "~", 6.4, 1.9, 3.9, 0, 0.9, 1.8, 0, 5, 0.9, 8.2, 3.9, 10, 6.4, 8.1 } },
	D = { 6.5, { 0, 10, 0, 0 }, { "~", 0, 0, 3.6, 0.3, 6.1, 2.6, 6.1, 7.4, 3.6, 9.7, 0, 10 } },
	E = { 5.2, { 5.2, 0, 0, 0, 0, 10, 5.2, 10 }, { 0, 4.8, 4.3, 4.8 } },
	F = { 5, { 5, 0, 0, 0, 0, 10 }, { 0, 4.9, 4.1, 4.9 } },
	G = {
		6.8,
		{ "~", 6.3, 1.7, 3.9, 0, 0.9, 1.8, 0, 5, 0.9, 8.2, 3.9, 10, 6.4, 8.6, 6.8, 5.5 },
		{ 6.8, 5.5, 4, 5.5 },
	},
	H = { 6.3, { 0, 0, 0, 10 }, { 6.3, 0, 6.3, 10 }, { 0, 5, 6.3, 5 } },
	I = { 0, { 0, 0, 0, 10 } },
	J = { 4.4, { 4.4, 0, 4.4, 6.8 }, { "~", 4.4, 6.8, 3.9, 9.2, 2, 10, 0, 8.7 } },
	K = { 5.9, { 0, 0, 0, 10 }, { 5.5, 0, 0, 5.7 }, { 2.1, 3.9, 5.9, 10 } },
	L = { 4.9, { 0, 0, 0, 10, 4.9, 10 } },
	M = { 8, { 0, 10, 0.5, 0, 4, 6.2, 7.5, 0, 8, 10 } },
	N = { 6.4, { 0, 10, 0, 0, 6.4, 10, 6.4, 0 } },
	O = { 7.6, { "~", 3.8, 0, 0.9, 1.6, 0, 5, 0.9, 8.4, 3.8, 10, 6.7, 8.4, 7.6, 5, 6.7, 1.6, 3.8, 0 } },
	P = { 5.6, { 0, 10, 0, 0 }, { "~", 0, 0, 3.7, 0.1, 5.6, 2.8, 3.7, 5.6, 0, 5.7 } },
	Q = {
		7.6,
		{ "~", 3.8, 0, 0.9, 1.6, 0, 5, 0.9, 8.4, 3.8, 10, 6.7, 8.4, 7.6, 5, 6.7, 1.6, 3.8, 0 },
		{ 4.8, 7.3, 7.7, 10.8 },
	},
	R = { 5.9, { 0, 10, 0, 0 }, { "~", 0, 0, 3.7, 0.1, 5.5, 2.7, 3.7, 5.3, 0, 5.4 }, { 2.8, 5.4, 5.9, 10 } },
	S = { 5.5, { "~", 5.2, 1.6, 2.9, 0, 0.5, 1.1, 0.6, 3.5, 2.8, 4.9, 5, 6.3, 5.3, 8.7, 2.8, 10, 0, 8.5 } },
	T = { 6.4, { 0, 0, 6.4, 0 }, { 3.2, 0, 3.2, 10 } },
	U = { 6.4, { 0, 0, 0, 6.2 }, { "~", 0, 6.2, 0.8, 9, 3.2, 10, 5.6, 9, 6.4, 6.2 }, { 6.4, 6.2, 6.4, 0 } },
	V = { 6.8, { 0, 0, 3.4, 10, 6.8, 0 } },
	W = { 9.4, { 0, 0, 2.2, 10, 4.7, 2.8, 7.2, 10, 9.4, 0 } },
	X = { 6.2, { 0, 0, 6.2, 10 }, { 6.2, 0, 0, 10 } },
	Y = { 6.4, { 0, 0, 3.2, 5, 6.4, 0 }, { 3.2, 5, 3.2, 10 } },
	Z = { 5.8, { 0, 0, 5.8, 0, 0, 10, 5.8, 10 } },
	["0"] = { 6.2, { "~", 3.1, 0, 0.7, 1.8, 0, 5, 0.7, 8.2, 3.1, 10, 5.5, 8.2, 6.2, 5, 5.5, 1.8, 3.1, 0 } },
	["1"] = { 2.6, { 0, 2.2, 2.6, 0, 2.6, 10 } },
	["2"] = { 5.4, { "~", 0.2, 2.2, 2.6, 0, 5, 1.4, 4.8, 4, 2.6, 7, 0, 10 }, { 0, 10, 5.4, 10 } },
	["3"] = {
		5.2,
		{ "~", 0.2, 1.3, 2.6, 0, 4.8, 1.5, 4.4, 3.9, 2, 4.8 },
		{ "~", 2, 4.8, 4.8, 5.6, 5.1, 8, 2.7, 10, 0, 8.7 },
	},
	["4"] = { 6, { 4.4, 10, 4.4, 0, 0, 7, 6, 7 } },
	["5"] = {
		5.3,
		{ 4.8, 0, 0.7, 0, 0.3, 4.6 },
		{ "~", 0.3, 4.6, 2.9, 3.8, 5.2, 5.8, 4.9, 8.6, 2.6, 10, 0, 8.8 },
	},
	["6"] = { 5.7, { "~", 4.6, 0.2, 1.6, 2.4, 0.1, 6, 0.9, 9, 3, 10, 5.4, 8.6, 5.3, 5.9, 3, 4.6, 0.4, 6.2 } },
	["7"] = { 5.4, { 0, 0, 5.4, 0, 1.8, 10 } },
	["8"] = {
		5.8,
		{ "~", 2.9, 0, 0.6, 1, 0.7, 3.5, 2.9, 4.7, 5.1, 3.5, 5.2, 1, 2.9, 0 },
		{ "~", 2.9, 4.7, 0.2, 6.2, 0.4, 9, 2.9, 10, 5.4, 9, 5.6, 6.2, 2.9, 4.7 },
	},
	["9"] = {
		5.7,
		{ "~", 5.3, 3.8, 2.7, 5.4, 0.4, 4.1, 0.3, 1.4, 2.7, 0, 4.8, 1, 5.6, 4, 4.1, 7.6, 1.1, 9.8 },
	},
	["."] = { 0.1, { 0, 9.9, 0.1, 9.9 } },
	[","] = { 0.8, { 0.8, 9.4, 0, 11.4 } },
	["!"] = { 0.1, { 0, 0, 0, 6.6 }, { 0, 9.9, 0.1, 9.9 } },
	["¡"] = { 0.1, { 0, 3.4, 0, 10 }, { 0, 0.1, 0.1, 0.1 } },
	["?"] = { 4.8, { "~", 0, 1.7, 2.4, 0, 4.7, 1.5, 4.2, 4, 2.4, 5.2, 2.3, 6.8 }, { 2.3, 9.9, 2.4, 9.9 } },
	["¿"] = { 4.8, { "~", 4.8, 8.3, 2.4, 10, 0.1, 8.5, 0.6, 6, 2.4, 4.8, 2.5, 3.2 }, { 2.4, 0.1, 2.5, 0.1 } },
	[":"] = { 0.1, { 0, 3.2, 0.1, 3.2 }, { 0, 8.4, 0.1, 8.4 } },
	["-"] = { 3.4, { 0, 5.4, 3.4, 5.4 } },
	["+"] = { 5, { 0, 5.4, 5, 5.4 }, { 2.5, 2.9, 2.5, 7.9 } },
	["×"] = { 4.4, { 0, 3.2, 4.4, 7.6 }, { 4.4, 3.2, 0, 7.6 } },
	["/"] = { 4, { 0, 10.6, 4, -0.6 } },
	["'"] = { 0.1, { 0.1, 0, 0, 2.4 } },
	["%"] = {
		7.4,
		{ 6.4, 0, 1, 10 },
		{ "~", 1.5, 0.4, 0, 2, 1.5, 3.6, 3, 2, 1.5, 0.4 },
		{ "~", 5.9, 6.4, 4.4, 8, 5.9, 9.6, 7.4, 8, 5.9, 6.4 },
	},
}

-- Accents stand over (or under) the middle of their letter: x from the middle, y from the top of a capital.
local HATS: { [string]: { any } } = {
	acute = { { -0.5, -2, 1, -3.4 } },
	tilde = { { "~", -2.1, -1.9, -0.9, -3, 0.7, -2, 2, -3 } },
	hat = { { -1.8, -1.8, 0, -3.3, 1.8, -1.8 } },
	grave = { { 0.5, -2, -1, -3.4 } },
	dots = { { -1.6, -2.4, -1.5, -2.4 }, { 1.5, -2.4, 1.6, -2.4 } },
	hook = { { "~", 0.2, 10, 1, 11.4, -0.8, 12.3 } },
}
local PUT: { [string]: { string } } = {
	["Á"] = { "A", "acute" },
	["É"] = { "E", "acute" },
	["Í"] = { "I", "acute" },
	["Ó"] = { "O", "acute" },
	["Ú"] = { "U", "acute" },
	["Ñ"] = { "N", "tilde" },
	["Ã"] = { "A", "tilde" },
	["Õ"] = { "O", "tilde" },
	["Â"] = { "A", "hat" },
	["Ê"] = { "E", "hat" },
	["Ô"] = { "O", "hat" },
	["À"] = { "A", "grave" },
	["Ü"] = { "U", "dots" },
	["Ç"] = { "C", "hook" },
}
local SMALL: { [string]: string } = {
	["á"] = "Á",
	["é"] = "É",
	["í"] = "Í",
	["ó"] = "Ó",
	["ú"] = "Ú",
	["ñ"] = "Ñ",
	["ã"] = "Ã",
	["õ"] = "Õ",
	["â"] = "Â",
	["ê"] = "Ê",
	["ô"] = "Ô",
	["à"] = "À",
	["ü"] = "Ü",
	["ç"] = "Ç",
}
local GAP, SPACE, PEN = 3.5, 4.4, 1.02 -- between letters, a blank, half the width of a stroke

local function letters(text: string): { string }
	local list = {}
	for _, code in utf8.codes(text) do
		local one = utf8.char(code)
		table.insert(list, SMALL[one] or string.upper(one))
	end
	return list
end

local function known(one: string): boolean
	return one == " " or one == "\u{A0}" or GLYPHS[one] ~= nil or PUT[one] ~= nil
end

function Letters.has(text: string): boolean
	for _, one in letters(text) do
		if not known(one) then
			return false
		end
	end
	return true
end

function Letters.width(text: string, tall: number): number
	local wide, last = 0, 0
	for _, one in letters(text) do
		if one == " " or one == "\u{A0}" then
			wide += SPACE
		else
			local put = PUT[one]
			local glyph = GLYPHS[if put then put[1] else one]
			wide += (if glyph then glyph[1] else 5) + GAP
			last = GAP
		end
	end
	return max(0, wide - last + PEN * 2) * tall / 10
end

-- The points of a stroke; a soft one through a Catmull-Rom curve.
local function points(stroke: { any }): { number }
	if stroke[1] ~= "~" then
		return stroke
	end
	local out, count = {}, (#stroke - 1) // 2
	local function at(i: number): (number, number)
		local j = math.clamp(i, 1, count)
		return stroke[j * 2], stroke[j * 2 + 1]
	end
	for i = 1, count - 1 do
		local x0, y0 = at(i - 1)
		local x1, y1 = at(i)
		local x2, y2 = at(i + 1)
		local x3, y3 = at(i + 2)
		for step = 0, 4 do
			local u = step / 5
			local uu, uuu = u * u, u * u * u
			local a, b, c, d = -uuu + 2 * uu - u, 3 * uuu - 5 * uu + 2, -3 * uuu + 4 * uu + u, uuu - uu
			table.insert(out, (a * x0 + b * x1 + c * x2 + d * x3) / 2)
			table.insert(out, (a * y0 + b * y1 + c * y2 + d * y3) / 2)
		end
	end
	local x, y = at(count)
	table.insert(out, x)
	table.insert(out, y)
	return out
end

function Letters.paint(
	text: string,
	tall: number,
	colour: Color3,
	shade: Color3,
	density: number,
	options: any?,
	pause: (() -> ())?
): (buffer, number, number)
	local o = options or {}
	local seed = o.seed or 1
	local k = density
	local unit = tall / 10
	local air, top = Letters.AIR, Letters.AIR + Letters.HAT * tall
	local width = math.ceil((Letters.width(text, tall) + air * 2) * k)
	local height = math.ceil((tall * 1.14 + top + air) * k)
	local pixels = buffer.create(width * height * 4)
	-- For each pixel the nearest stroke: how far, how far along it, and on which side.
	local far, along, side =
		table.create(width * height, 1e9), table.create(width * height, 0), table.create(width * height, 0)
	local half = PEN * unit
	local reach = half + 2.6

	local function draw(stroke: { any }, dx: number, dy: number, turn: number)
		local list = points(stroke)
		local long = 0
		local function place(i: number): (number, number)
			local x, y = list[i * 2 - 1], list[i * 2]
			return air + half + (dx + x + (y - 5) * -turn) * unit, top + (dy + y + (x - 3) * turn) * unit
		end
		for i = 1, #list // 2 - 1 do
			local ax, ay = place(i)
			local bx, by = place(i + 1)
			local ex, ey = bx - ax, by - ay
			local size = sqrt(ex * ex + ey * ey)
			local size2 = max(size * size, 1e-6)
			for row = max(0, floor((min(ay, by) - reach) * k)), min(height - 1, floor((max(ay, by) + reach) * k)) do
				for column = max(0, floor((min(ax, bx) - reach) * k)), min(width - 1, floor((max(ax, bx) + reach) * k)) do
					local x, y = (column + 0.5) / k - ax, (row + 0.5) / k - ay
					local u = math.clamp((x * ex + y * ey) / size2, 0, 1)
					local px, py = x - ex * u, y - ey * u
					local d = sqrt(px * px + py * py)
					local cell = row * width + column + 1
					if d < far[cell] then
						far[cell] = d
						along[cell] = long + u * size
						side[cell] = -(px * 0.5 + py * 0.8)
					end
				end
			end
			long += size
		end
		if pause then
			pause()
		end
	end

	local x = 0
	for index, one in letters(text) do
		if one == " " or one == "\u{A0}" then
			x += SPACE
			continue
		end
		local put = PUT[one]
		local glyph = GLYPHS[if put then put[1] else one]
		if glyph then
			-- sewn by hand: every letter stands a little differently
			local tilt = sin(index * 2.3 + seed) * 0.022
			local hop = sin(index * 3.9 + seed * 1.7) * 0.22
			for i = 2, #glyph do
				draw(glyph[i], x, hop, tilt)
			end
			for _, stroke in if put then HATS[put[2]] else {} do
				draw(stroke, x + glyph[1] / 2, hop, 0)
			end
			x += glyph[1] + GAP
		end
	end

	local cr, cg, cb = colour.R, colour.G, colour.B
	local sr, sg, sb = shade.R, shade.G, shade.B
	local edge: Color3? = o.edge
	local wide = half + (if edge then 1.1 else 0)
	for cell = 1, width * height do
		local d = far[cell]
		if d < reach then
			local cover = math.clamp((half - d) * k + 0.5, 0, 1)
			local r, g, b, a = sr, sg, sb, 0
			if edge then
				r, g, b, a = edge.R, edge.G, edge.B, math.clamp((wide - d) * k + 0.5, 0, 1)
			elseif not o.ink then
				a = 0.45 * math.clamp(1 - (d - half) / 1.7, 0, 1) -- it lies on the cloth
				local row, column = (cell - 1) // width, (cell - 1) % width
				if row > 0 and column > 0 and d > half then
					local above = far[cell - width]
					a *= if above < d then 1 else 0.35 -- light comes from above
				end
			end
			if cover > 0 then
				local lit = 0
				if not o.ink then
					-- satin stitch: threads side by side across the stroke, a little slanted
					local s = side[cell] / half
					lit = 0.1 + 0.3 * s + 0.15 * sin((along[cell] + s * 0.55) * 4.6)
					lit -= 0.25 * max(0, d / half - 0.72) * 3
				end
				local lr, lg, lb = cr, cg, cb
				if lit > 0 then
					lr, lg, lb = cr + (1 - cr) * lit, cg + (1 - cg) * lit, cb + (1 - cb) * lit
				else
					lr, lg, lb = cr + (sr - cr) * -lit, cg + (sg - cg) * -lit, cb + (sb - cb) * -lit
				end
				local all = cover + a * (1 - cover)
				r = (lr * cover + r * a * (1 - cover)) / all
				g = (lg * cover + g * a * (1 - cover)) / all
				b = (lb * cover + b * a * (1 - cover)) / all
				a = all
			end
			local at = (cell - 1) * 4
			buffer.writeu8(pixels, at, floor(math.clamp(r, 0, 1) * 255 + 0.5))
			buffer.writeu8(pixels, at + 1, floor(math.clamp(g, 0, 1) * 255 + 0.5))
			buffer.writeu8(pixels, at + 2, floor(math.clamp(b, 0, 1) * 255 + 0.5))
			buffer.writeu8(pixels, at + 3, floor(math.clamp(a, 0, 1) * 255 + 0.5))
		end
		if pause and cell % 4096 == 0 then
			pause()
		end
	end
	local _ = abs
	return pixels, width, height
end

return Letters
