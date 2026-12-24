--!native
--[[
	Weave: the textures of the nine stuffs, as light and dark over a colour: 0 = the colour itself, 1 = white,
	-1 = black. Each is a square of SIDE x SIDE signed bytes (127 = 1) that repeats without a seam, half a point a step.
	Seeded: always the same. Pure Luau; made when first asked for: 64 KB and some milliseconds each.

		Weave.get(name) -> buffer      at row * SIDE + column
]]

local Weave = { SIDE = 256 }

local SIDE = Weave.SIDE
local floor, sqrt, sin, cos, abs, max, min, pi =
	math.floor, math.sqrt, math.sin, math.cos, math.abs, math.max, math.min, math.pi

local function random(seed: number): () -> number
	local state = seed
	return function()
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
end

-- Smooth noise that repeats after SIDE steps; `cells` hills across.
local function noise(seed: number, cells: number, tall: number?): (number, number) -> number
	local roll = random(seed)
	local down = tall or cells
	local grid = table.create(cells * down)
	for i = 1, cells * down do
		grid[i] = roll() * 2 - 1
	end
	return function(x: number, y: number): number
		local u, v = x / SIDE * cells, y / SIDE * down
		local i, j = floor(u), floor(v)
		local fx, fy = u - i, v - j
		fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
		local a, b = i % cells, (i + 1) % cells
		local c, d = j % down * cells + 1, (j + 1) % down * cells + 1
		local top = grid[c + a] + (grid[c + b] - grid[c + a]) * fx
		local low = grid[d + a] + (grid[d + b] - grid[d + a]) * fx
		return top + (low - top) * fy
	end
end

local function fill(at: (number, number) -> number): { number }
	local out = table.create(SIDE * SIDE)
	for y = 0, SIDE - 1 do
		for x = 0, SIDE - 1 do
			out[y * SIDE + x + 1] = at(x, y)
		end
	end
	return out
end

-- Adds a soft line of a hair, wrapped around the edges.
local function hair(
	out: { number },
	x: number,
	y: number,
	turn: number,
	long: number,
	bend: number,
	power: number
)
	local steps = floor(long)
	for step = 0, steps do
		local u = step / steps
		local fade = power * min(1, 3 * (1 - u), 0.3 + 3 * u)
		local cx, cy = floor(x), floor(y)
		local fx, fy = x - cx, y - cy
		for oy = 0, 1 do
			for ox = 0, 1 do
				local share = (if ox == 0 then 1 - fx else fx) * (if oy == 0 then 1 - fy else fy)
				local i = (cy + oy) % SIDE * SIDE + (cx + ox) % SIDE + 1
				out[i] += fade * share
			end
		end
		x += cos(turn)
		y += sin(turn)
		turn += bend / steps
	end
end

local MAKE: { [string]: () -> { number } } = {}

-- Ink on cheap paper: the ink did not take everywhere, and some fibres show.
function MAKE.press()
	local roll = random(19)
	local wide, fine = noise(3, 9), noise(4, 96)
	local out = fill(function(x, y)
		return wide(x, y) * 0.018 + fine(x, y) * 0.018
	end)
	for _ = 1, 340 do
		hair(out, roll() * SIDE, roll() * SIDE, roll() * 6.28, 5 + roll() * 8, roll() * 3 - 1.5, -0.05)
	end
	return out
end

function MAKE.bubbles()
	local roll = random(11)
	local wide = noise(8, 5)
	local out = fill(function(x, y)
		return wide(x, y) * 0.05
	end)
	for _ = 1, 34 do
		local bx, by, r = roll() * SIDE, roll() * SIDE, 2.4 + roll() ^ 2 * 8
		for y = floor(by - r - 2), floor(by + r + 2) do
			for x = floor(bx - r - 2), floor(bx + r + 2) do
				local dx, dy = x + 0.5 - bx, y + 0.5 - by
				local d = sqrt(dx * dx + dy * dy)
				if d < r + 1 then
					local rim = max(0, 1 - abs(d - r + 0.8) / 1.3)
					local lit = 0.16 + 0.42 * max(0, -(dx + dy) / (r * 1.42))
					local i = y % SIDE * SIDE + x % SIDE + 1
					out[i] += rim * lit + 0.05
				end
			end
		end
	end
	return out
end

-- Lumps, and the prints of the thumb that pressed it flat.
function MAKE.clay()
	local wide, mid, fine = noise(29, 7), noise(30, 21), noise(31, 120)
	local out = fill(function(x, y)
		return wide(x, y) * 0.055 + mid(x, y) * 0.03 + fine(x, y) * 0.022
	end)
	for _, thumb in { { 48, 60, 19, -0.5 }, { 190, 176, 17, 0.8 }, { 130, 30, 15, 2.2 } } do
		for y = floor(thumb[2] - 26), floor(thumb[2] + 26) do
			for x = floor(thumb[1] - 26), floor(thumb[1] + 26) do
				local dx, dy = x - thumb[1], y - thumb[2]
				local c, s = cos(thumb[4]), sin(thumb[4])
				local u, v = (dx * c + dy * s) / 0.72, (dy * c - dx * s) / 1.15
				local r = sqrt(u * u + (v + 5) * (v + 5) * 0.8)
				local reach = sqrt(u * u + v * v) / thumb[3]
				if reach < 1 then
					local i = y % SIDE * SIDE + x % SIDE + 1
					out[i] += sin(r * 1.75) * 0.075 * (1 - reach * reach) - 0.03 * (1 - reach)
				end
			end
		end
	end
	return out
end

function MAKE.felt()
	local roll = random(7)
	local wide = noise(12, 11)
	local out = fill(function(x, y)
		return wide(x, y) * 0.035
	end)
	for i = 1, 3000 do
		hair(
			out,
			roll() * SIDE,
			roll() * SIDE,
			roll() * 6.28,
			7 + roll() * 11,
			roll() * 5 - 2.5,
			if i % 2 == 0 then 0.09 else -0.075
		)
	end
	return out
end

-- Crumpled once and smoothed out again: small flat facets, and the long soft bands of a mirror that is not flat.
function MAKE.foil()
	local roll = random(5)
	local CELLS = 11 -- one point in every square of a grid: only the squares around are looked at
	local wide = SIDE / CELLS
	local points = {}
	for i = 0, CELLS * CELLS - 1 do
		points[i] =
			{ (i % CELLS + roll()) * wide, (i // CELLS + roll()) * wide, roll() * 2 - 1, roll() * 6.28 }
	end
	local band = noise(6, 4)
	return fill(function(x, y)
		local best, second, facet, fx, fy = 1e9, 1e9, points[0], 0, 0
		local cx, cy = floor(x / wide), floor(y / wide)
		for oy = -1, 1 do
			for ox = -1, 1 do
				local point = points[(cy + oy) % CELLS * CELLS + (cx + ox) % CELLS]
				local dx = (x - point[1] + SIDE / 2) % SIDE - SIDE / 2
				local dy = (y - point[2] + SIDE / 2) % SIDE - SIDE / 2
				local d = dx * dx + dy * dy
				if d < best then
					second = best
					best, facet, fx, fy = d, point, dx, dy
				elseif d < second then
					second = d
				end
			end
		end
		local slope = (fx * cos(facet[4]) + fy * sin(facet[4])) / wide
		local fold = max(0, 1 - (sqrt(second) - sqrt(best)) / 2)
		local mirror = sin((x + 2 * y) / SIDE * 6.2832 + band(x, y) * 2.4)
		return facet[3] * 0.055 + slope * 0.16 + fold * 0.09 + mirror * 0.13
	end)
end

-- Hairs of a broad brush, pulled from left to right, over canvas.
function MAKE.bristle()
	local long, mid, warp = noise(17, 5, 128), noise(18, 9, 60), noise(16, 5)
	return fill(function(x, y)
		local v = (y + warp(x, y) * 3) % SIDE
		local cloth = (sin(x * pi / 2) * sin(y * pi / 2)) * 0.016
		return long(x, v) * 0.085 + mid(x, v) * 0.045 + cloth
	end)
end

function MAKE.grain()
	local roll = random(3)
	local wide = noise(33, 5)
	local out = fill(function(x, y)
		return (roll() - 0.5) * 0.085 + wide(x, y) * 0.03
	end)
	for _ = 1, 6 do
		local x = floor(roll() * SIDE)
		for y = 0, SIDE - 1 do
			if roll() > 0.3 then
				out[y * SIDE + x + 1] -= 0.09
			end
		end
	end
	for _ = 1, 16 do
		hair(out, roll() * SIDE, roll() * SIDE, roll() * 6.28, 5 + roll() * 9, 4, -0.2)
	end
	return out
end

-- Teased wool: soft tufts, and short hairs that never lie straight.
function MAKE.wool()
	local roll = random(23)
	local tuft, small = noise(24, 13), noise(25, 34)
	local out = fill(function(x, y)
		return tuft(x, y) * 0.06 + small(x, y) * 0.035
	end)
	for i = 1, 3800 do
		hair(
			out,
			roll() * SIDE,
			roll() * SIDE,
			roll() * 6.28,
			6 + roll() * 8,
			(if roll() > 0.5 then 1 else -1) * (3 + roll() * 4),
			if i % 2 == 0 then 0.085 else -0.07
		)
	end
	return out
end

-- Velvet with the dust of stars in it.
function MAKE.velvet()
	local roll = random(41)
	local wide, fine = noise(42, 5), noise(43, 112)
	local out = fill(function(x, y)
		return wide(x, y) * 0.05 + fine(x, y) * 0.018
	end)
	for _ = 1, 170 do
		local x, y, power = floor(roll() * SIDE), floor(roll() * SIDE), 0.12 + roll() ^ 3 * 0.75
		out[y * SIDE + x + 1] += power
		if power > 0.4 then
			for _, o in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				out[(y + o[2]) % SIDE * SIDE + (x + o[1]) % SIDE + 1] += power * 0.4
			end
		end
	end
	return out
end

local made: { [string]: buffer } = {}

function Weave.get(name: string): buffer
	local known = made[name]
	if not known then
		local list = (MAKE[name] or error("Weave: no texture called " .. tostring(name)))()
		known = buffer.create(SIDE * SIDE)
		for i, value in list do
			buffer.writei8(known, i - 1, math.clamp(floor(value * 127 + 0.5), -127, 127))
		end
		made[name] = known
	end
	return known
end

return Weave
