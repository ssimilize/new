--[[
	Tiles: the materials of the nine crafts as small pictures that repeat without a seam. Pure Luau: each row is
	{ width, height, draw = function(width, height, pause) -> RGBA buffer }. White and black with little alpha, so
	they lie over any colour. Seeded: the same every time.
]]

local Tiles = {}

type Canvas = { w: number, h: number, light: { number }, dark: { number } }

local function random(seed: number): () -> number
	local state = seed
	return function()
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
end

local function canvas(w: number, h: number): Canvas
	return { w = w, h = h, light = table.create(w * h, 0), dark = table.create(w * h, 0) }
end

-- Adds a soft dot, wrapped around the edges: strength above 0 lightens, below 0 darkens.
local function dab(c: Canvas, x: number, y: number, radius: number, strength: number)
	local list = if strength > 0 then c.light else c.dark
	local power = math.abs(strength)
	local reach = math.ceil(radius + 0.5)
	local cx, cy = math.floor(x), math.floor(y)
	for row = cy - reach, cy + reach do
		for column = cx - reach, cx + reach do
			local dx, dy = column + 0.5 - x, row + 0.5 - y
			local cover = math.clamp(radius + 0.5 - math.sqrt(dx * dx + dy * dy), 0, 1)
			if cover > 0 then
				local cell = row % c.h * c.w + column % c.w + 1
				list[cell] = math.max(list[cell], cover * power)
			end
		end
	end
end

local function stroke(
	c: Canvas,
	x: number,
	y: number,
	angle: number,
	length: number,
	bend: number,
	r: number,
	s: number
)
	local steps = math.ceil(length)
	for step = 0, steps do
		local u = step / steps
		dab(c, x, y, r * math.min(1, 2.4 * (1 - u) + 0.35), s)
		x += math.cos(angle)
		y += math.sin(angle)
		angle += bend / steps
	end
end

local function finish(c: Canvas): buffer
	local pixels = buffer.create(c.w * c.h * 4)
	for cell = 1, c.w * c.h do
		local light, dark = c.light[cell], c.dark[cell]
		local alpha = light + dark * (1 - light)
		local white = if alpha > 0 then math.floor(light / alpha * 255 + 0.5) else 0
		local at = (cell - 1) * 4
		buffer.writeu8(pixels, at, white)
		buffer.writeu8(pixels, at + 1, white)
		buffer.writeu8(pixels, at + 2, white)
		buffer.writeu8(pixels, at + 3, math.floor(math.min(alpha, 1) * 255 + 0.5))
	end
	return pixels
end

-- Half-tone dots; a UIGradient over the picture makes them fade.
Tiles.dots = {
	width = 32,
	height = 32,
	draw = function(w, h)
		local c = canvas(w, h)
		dab(c, 8, 8, 5.2, 1)
		dab(c, 24, 24, 5.2, 1)
		return finish(c)
	end,
}

Tiles.bubbles = {
	width = 128,
	height = 128,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(11)
		for _ = 1, 9 do
			local x, y, r = roll() * w, roll() * h, 3 + roll() ^ 2 * 9
			dab(c, x, y, r, 0.16)
			for step = 0, 11 do -- the bright rim, stronger at the top left
				local angle = step * math.pi / 6
				local bright = 0.22 + 0.4 * math.max(0, -math.cos(angle - math.pi / 4))
				dab(c, x + math.cos(angle) * r, y + math.sin(angle) * r, 1, bright)
			end
			pause()
		end
		return finish(c)
	end,
}

-- Soft lumps and the lines of a finger that pressed here and there.
Tiles.clay = {
	width = 128,
	height = 128,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(29)
		for row = 0, h - 1 do
			for column = 0, w - 1 do
				local a, b = column / w * 2 * math.pi, row / h * 2 * math.pi
				local lump = math.sin(a * 2 + math.sin(b) * 1.6) * math.sin(b * 2 + math.cos(a) * 1.4)
				local cell = row * w + column + 1
				if lump > 0 then
					c.light[cell] = lump * 0.1
				else
					c.dark[cell] = -lump * 0.07
				end
			end
			pause()
		end
		for _, print in { { 34, 40, 15, -0.5 }, { 98, 92, 13, 0.7 } } do
			local turn = print[4]
			for ring = 1, 5 do
				local r = ring / 5 * print[3]
				for step = 0, math.ceil(r * 7) do
					local angle = step / math.ceil(r * 7) * math.pi * 2
					if math.sin(angle * 1.5 + ring * 2) > -0.75 then
						local x, y = math.cos(angle) * r * 0.78, math.sin(angle) * r * 1.2
						local px = print[1] + x * math.cos(turn) - y * math.sin(turn)
						local py = print[2] + x * math.sin(turn) + y * math.cos(turn)
						dab(c, px, py, 0.7, -0.13)
						dab(c, px + 1, py + 1, 0.6, 0.13)
					end
				end
				pause()
			end
		end
		for _ = 1, 60 do
			dab(c, roll() * w, roll() * h, 0.5 + roll() * 0.6, if roll() > 0.5 then 0.16 else -0.12)
		end
		return finish(c)
	end,
}

Tiles.felt = {
	width = 128,
	height = 128,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(7)
		for index = 1, 420 do
			local strength = if index % 2 == 0 then 0.1 + roll() * 0.14 else -(0.04 + roll() * 0.07)
			stroke(
				c,
				roll() * w,
				roll() * h,
				roll() * 6.28,
				6 + roll() * 9,
				(roll() - 0.5) * 4,
				0.55,
				strength
			)
			if index % 12 == 0 then
				pause()
			end
		end
		return finish(c)
	end,
}

-- Crumpled foil: flat facets that each catch the light another way.
Tiles.foil = {
	width = 128,
	height = 128,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(5)
		local points = {}
		for index = 1, 26 do
			points[index] = { x = roll() * w, y = roll() * h, tone = roll() * 2 - 1, turn = roll() * 6.28 }
		end
		for row = 0, h - 1 do
			for column = 0, w - 1 do
				local best, second, facet = math.huge, math.huge, points[1]
				local fx, fy = 0, 0
				for _, point in points do
					local dx = (column - point.x + w / 2) % w - w / 2
					local dy = (row - point.y + h / 2) % h - h / 2
					local distance = dx * dx + dy * dy
					if distance < best then
						second = best
						best, facet, fx, fy = distance, point, dx, dy
					elseif distance < second then
						second = distance
					end
				end
				local slope = (fx * math.cos(facet.turn) + fy * math.sin(facet.turn)) / 16
				local value = facet.tone * 0.1 + slope * 0.2
				if math.sqrt(second) - math.sqrt(best) < 1.2 then
					value += 0.06 -- the fold
				end
				local cell = row * w + column + 1
				if value > 0 then
					c.light[cell] = math.min(value, 0.34)
				else
					c.dark[cell] = math.min(-value, 0.2)
				end
			end
			pause()
		end
		return finish(c)
	end,
}

-- The hairs of a broad brush.
Tiles.bristle = {
	width = 256,
	height = 64,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(17)
		for row = 0, h - 1 do
			local tone, fade, speed = roll() * 2 - 1, roll() * 6.28, 1 + math.floor(roll() * 3)
			local lift = roll() * 0.8
			for column = 0, w - 1 do
				local along = math.sin(column / w * 6.2832 * speed + fade) * 0.5 + 0.5
				local value = tone * (0.3 + 0.7 * along) + (if along > 0.93 - lift * 0.1 then 0.3 else 0)
				local cell = row * w + column + 1
				if value > 0 then
					c.light[cell] = value * 0.26
				else
					c.dark[cell] = -value * 0.13
				end
			end
			pause()
		end
		return finish(c)
	end,
}

Tiles.grain = {
	width = 128,
	height = 128,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(3)
		for cell = 1, w * h do
			local value = roll() - 0.5
			if value > 0 then
				c.light[cell] = value * 0.2
			else
				c.dark[cell] = -value * 0.2
			end
			if cell % 512 == 0 then
				pause()
			end
		end
		for _ = 1, 3 do
			local x = math.floor(roll() * w)
			for row = 0, h - 1 do
				if roll() > 0.25 then
					c.dark[row * w + x + 1] = 0.16
				end
			end
		end
		for _ = 1, 9 do
			stroke(c, roll() * w, roll() * h, roll() * 6.28, 3 + roll() * 6, 3, 0.6, -0.3)
		end
		return finish(c)
	end,
}

-- Short fur, combed downwards.
Tiles.fur = {
	width = 128,
	height = 128,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(23)
		for index = 1, 520 do
			local strength = if index % 5 < 2 then 0.5 else -(0.05 + roll() * 0.1)
			stroke(
				c,
				roll() * w,
				roll() * h,
				1.57 + (roll() - 0.5) * 1.1,
				7 + roll() * 9,
				(roll() - 0.5) * 1.6,
				0.9,
				strength
			)
			if index % 12 == 0 then
				pause()
			end
		end
		return finish(c)
	end,
}

Tiles.dust = {
	width = 128,
	height = 128,
	draw = function(w, h, pause)
		local c = canvas(w, h)
		local roll = random(41)
		for index = 1, 26 do
			local bright = roll()
			dab(c, roll() * w, roll() * h, 0.4 + bright ^ 3 * 1.1, 0.25 + bright * 0.6)
			if index % 8 == 0 then
				pause()
			end
		end
		return finish(c)
	end,
}

-- One broad stroke of a wet brush, for a picture stretched between its rough ends (SliceCenter Tiles.stroke.slice).
Tiles.stroke = {
	width = 256,
	height = 80,
	slice = Rect.new(60, 38, 180, 42),
	draw = function(w, h, pause)
		local pixels = buffer.create(w * h * 4)
		local roll = random(77)
		local left, right, tone, gap = {}, {}, {}, {}
		local a, b, t = 14, 16, 0
		for row = 0, h - 1 do
			a = math.clamp(a + (roll() - 0.5) * 9, 5, 26)
			b = math.clamp(b + (roll() - 0.5) * 12, 5, 40)
			t = math.clamp(t + (roll() - 0.5) * 0.5, -1, 1)
			-- the hairs leave the paper earlier at the edges of the brush
			local edge = math.abs(row / (h - 1) * 2 - 1)
			left[row], right[row] = a + edge ^ 5 * 12, w - b - edge ^ 4 * 22
			tone[row], gap[row] = t, if roll() > 0.72 then roll() * 54 else 0
		end
		for row = 0, h - 1 do
			local cover = math.clamp(math.min(row, h - 1 - row) * 0.7 + 0.35, 0, 1)
			for column = 0, w - 1 do
				local alpha = math.clamp(math.min(column - left[row], right[row] - column) * 0.6, 0, 1)
					* cover
				local dry = right[row] - column
				if gap[row] > 0 and dry < gap[row] then
					alpha *= math.clamp(dry / gap[row], 0.12, 1) -- running out of paint
				end
				local streak = tone[row] * 0.07 + (tone[(row + 7) % h] * math.sin(column * 0.02 + row)) * 0.03
				local white = math.floor(255 * math.clamp(0.93 + streak, 0.75, 1))
				local at = (row * w + column) * 4
				buffer.writeu8(pixels, at, white)
				buffer.writeu8(pixels, at + 1, white)
				buffer.writeu8(pixels, at + 2, white)
				buffer.writeu8(pixels, at + 3, math.floor(alpha * 255))
			end
			if row % 4 == 0 then
				pause()
			end
		end
		return pixels
	end,
}

-- A round dab of the same brush.
Tiles.daub = {
	width = 160,
	height = 160,
	draw = function(w, h, pause)
		local pixels = buffer.create(w * h * 4)
		local roll = random(91)
		local waves = {}
		for index = 1, 7 do
			waves[index] = { index + 1, roll() * 6.28, (roll() * 0.6 + 0.4) * 1.3 / math.sqrt(index) }
		end
		local hairs = {}
		for index = 0, 96 do
			hairs[index] = roll() * 2 - 1
		end
		for row = 0, h - 1 do
			for column = 0, w - 1 do
				local x, y = column + 0.5 - w / 2, row + 0.5 - h / 2
				local radius, angle = math.sqrt(x * x + y * y), math.atan2(y, x)
				local edge = w / 2 - 5
				for _, wave in waves do
					edge += math.sin(angle * wave[1] + wave[2]) * wave[3] - 0.35
				end
				edge -= math.abs(math.sin(angle * 23)) * 1.6 * math.max(0, math.sin(angle * 2 + 1))
				-- one turn of the wrist: the hairs run in shallow arcs
				local across = row + (column - w / 2) ^ 2 * 0.0022 + column * 0.12
				local at0 = math.floor(across * 0.5)
				local hair = (hairs[at0 % 97] + hairs[(at0 * 3 + 5) % 97] * 0.5) / 1.5
				local white = math.floor(255 * math.clamp(0.95 + hair * 0.055, 0.8, 1))
				local at = (row * w + column) * 4
				buffer.writeu8(pixels, at, white)
				buffer.writeu8(pixels, at + 1, white)
				buffer.writeu8(pixels, at + 2, white)
				buffer.writeu8(pixels, at + 3, math.floor(math.clamp((edge - radius) * 0.7, 0, 1) * 255))
			end
			if row % 4 == 0 then
				pause()
			end
		end
		return pixels
	end,
}

return Tiles
