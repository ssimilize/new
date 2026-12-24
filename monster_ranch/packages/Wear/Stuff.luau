--!native
--!optimize 2
--[[
	Stuff: what a piece is made of, by the player's choice: the same jacket in stripes, in gold, as a piece of the night sky.
	A pattern lies under the drawn shade, a shine over it; seams and lines of ink stay, so a jacket stays that jacket.

		look.fabric = "galaxy"                       all her clothes
		look.paints[slot].fabric = "hearts"          this piece (with colours of its own); no fabric there: plain
		Stuff.new(id, colours) -> stuff or nil       { under = fn?, over = fn?, flat = fn }, for Sheet:Chart({ stuff = })
		    under(colour, x, y, z, a, b, c, scale) -> colour      in the space the piece was cut in
		    over(colour, x, y, z, a, b, c, scale) -> colour       in the bind pose, with the shade on it
		    flat(colour) -> colour                                what is one colour only: the inside of a lock, a buckle
		Stuff.IDS                                    all of them, in the order of the studio

	A piece has a main colour and others. Every fabric has two answers, one for each: so two colours stay two.
	Nothing here moves or glows: it is paint, one picture as before, and costs a phone nothing more.
]]

local Cut = require(script.Parent.Cut)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Stuff = {}

local mix, split = Shape.Colour.mix, Shape.Colour.split
local floor, abs, sqrt, sin, cos, max, min =
	math.floor, math.abs, math.sqrt, math.sin, math.cos, math.max, math.min
local clamp = math.clamp

local INK = 0x241A3A
local WHITE = 0xFFFFFF

-- ─── Helpers ─────────────────────────────────────────────────────────────────────────

local function far(a: number, b: number): number
	local r, g, v = split(a)
	local s, h, w = split(b)
	return sqrt((r - s) ^ 2 + (g - h) ^ 2 + (v - w) ^ 2)
end

-- A number from 0 to 1 that is always the same for the same place: two screens paint the same stars.
local function dice(i: number, j: number, k: number): number
	local s = sin(i * 127.1 + j * 311.7 + k * 74.7) * 43758.5453
	return s - floor(s)
end

-- A flat place on round cloth: from the side one looks at it.
local function lay(x: number, y: number, z: number, a: number, b: number, c: number): (number, number, number)
	if abs(b) > 0.8 then
		return x, z, 3
	elseif abs(a) > abs(c) then
		return z, y, 2
	end
	return x, y, 1
end

-- How much of a pixel is inside: d in studs, above 0 inside.
local function cover(d: number, scale: number): number
	return clamp(d * scale + 0.5, 0, 1)
end

-- One small thing in each cell of a grid, every second row half a cell on: where am I from its middle?
local function cell(u: number, v: number, size: number): (number, number, number, number)
	local j = floor(v / size)
	local on = u / size + (j % 2) * 0.5
	local i = floor(on)
	return (on - i - 0.5) * size, (v / size - j - 0.5) * size, i, j
end

-- ─── Small things ────────────────────────────────────────────────────────────────────

local function star(u: number, v: number, r: number): number
	-- Five round points: how far out the edge lies depends on the way.
	local way = math.atan2(u, v) * 5 / (2 * math.pi)
	local near = abs(way - floor(way + 0.5)) * 2
	return r * (1 - 0.5 * near) - sqrt(u * u + v * v)
end

local function heart(u: number, v: number, r: number): number
	local x, y = abs(u) / r, v / r + 0.15
	-- Two round shoulders and a point.
	local top = 0.52 - sqrt((x - 0.42) ^ 2 + (y - 0.3) ^ 2)
	local low = (0.98 + y - x * 1.08) * 0.68
	low = if y < 0.42 then min(low, 0.46 - y + 0.2) else -1
	return max(top, if x < 0.94 then low else -1) * r
end

local function paw(u: number, v: number, r: number): number
	local best = r * 0.5 - sqrt((u * 0.86) ^ 2 + (v + r * 0.3) ^ 2)
	for i = -1.5, 1.5 do
		local x, y = i * r * 0.44, r * (0.52 - abs(i) * 0.16)
		best = max(best, r * 0.21 - sqrt((u - x) ^ 2 + ((v - y) * 0.8) ^ 2))
	end
	return best
end

-- A spark with four thin points.
local function spark(u: number, v: number, r: number): number
	local a, b = abs(u) / r, abs(v) / r
	return if a > 1 or b > 1 then -1 else (1 - sqrt(a) - sqrt(b)) * r * 0.6
end

-- ─── Two answers for two colours ─────────────────────────────────────────────────────

-- main(colour) -> 0..1: is it the main colour, also a little lighter or darker? ink(colour): a line, a seam.
local function kinds(colours: Any): ((number) -> number, (number) -> boolean)
	local mr, mg, mb = split(colours.main)
	local long = max(mr * mr + mg * mg + mb * mb, 1)
	local shares: { [number]: number } = {}
	local lines: { [number]: boolean } = {}
	local dark = far(colours.main, INK) < 40
	return function(colour: number): number
		local share = shares[colour]
		if not share then
			local r, g, b = split(colour)
			local t = clamp((r * mr + g * mg + b * mb) / long, 0.62, 1.4)
			local d = sqrt((r - t * mr) ^ 2 + (g - t * mg) ^ 2 + (b - t * mb) ^ 2)
			share = clamp((58 - d) / 26, 0, 1)
			shares[colour] = share
		end
		return share
	end, function(colour: number): boolean
		local line = lines[colour]
		if line == nil then
			line = not dark and far(colour, INK) < 34
			lines[colour] = line
		end
		return line
	end
end

-- What is drawn on the main colour: the first of hers that can be told from it.
local function drawn(colours: Any): number
	for _, key in { "second", "accent" } do
		if colours[key] and far(colours[key], colours.main) > 95 then
			return colours[key]
		end
	end
	local r, g, b = split(colours.main)
	return if 0.3 * r + 0.6 * g + 0.1 * b > 158 then Cut.shade(colours.main, 1.4) else WHITE
end

-- A little darker, or lighter where dark would not be seen.
local softs: { [number]: number } = {}
local function soft(colour: number): number
	local out = softs[colour]
	if not out then
		local r, g, b = split(colour)
		out = if 0.3 * r + 0.6 * g + 0.1 * b < 105 then mix(colour, WHITE, 0.2) else Cut.shade(colour, 0.8)
		softs[colour] = out
	end
	return out
end

-- A pattern: on the main colour in full, on the others only as a breath of their own.
local function pattern(size: (Any) -> (any, any, any, any, any, any, any) -> number): (Any) -> Any
	return function(colours: Any): Any
		local main, ink = kinds(colours)
		local paint, value = drawn(colours), size(colours)
		return {
			under = function(colour, x, y, z, a, b, c, scale)
				if ink(colour) then
					return colour
				end
				local share = value(x, y, z, a, b, c, scale)
				if share <= 0 then
					return colour
				end
				local much = main(colour)
				local on = if much > 0 then mix(colour, paint, share * much) else colour
				return if much < 1 then mix(on, soft(on), share * (1 - much)) else on
			end,
			flat = function(colour)
				return colour
			end,
		}
	end
end

local ALL: { [string]: (Any) -> Any } = {}

-- ─── Patterns ────────────────────────────────────────────────────────────────────────

ALL.stripes = pattern(function()
	return function(_, y, _, _, _, _, scale)
		local at = y / 0.3
		return cover((0.25 - abs(at - floor(at) - 0.5)) * 0.3, scale)
	end
end)

ALL.checks = pattern(function()
	return function(x, y, z, a, b, c, scale)
		local u, v = lay(x, y, z, a, b, c)
		u, v = u / 0.26, v / 0.26
		return (
			cover((0.25 - abs(u - floor(u) - 0.5)) * 0.26, scale)
			+ cover((0.25 - abs(v - floor(v) - 0.5)) * 0.26, scale)
		) / 2
	end
end)

ALL.dots = pattern(function()
	return function(x, y, z, a, b, c, scale)
		local u, v = lay(x, y, z, a, b, c)
		u, v = cell(u, v, 0.27)
		return cover(0.075 - sqrt(u * u + v * v), scale)
	end
end)

local function scattered(
	shape: (number, number, number) -> number,
	size: number,
	r: number,
	lean: number
): any
	return pattern(function()
		return function(x, y, z, a, b, c, scale)
			local u, v, side = lay(x, y, z, a, b, c)
			local i, j
			u, v, i, j = cell(u, v, size)
			local turn = (dice(i, j, side) - 0.5) * lean
			local s, k = sin(turn), cos(turn)
			return cover(shape(u * k - v * s, u * s + v * k, r), scale)
		end
	end)
end
ALL.stars = scattered(star, 0.36, 0.14, 1.2)
ALL.hearts = scattered(heart, 0.34, 0.12, 0.7)
ALL.paws = scattered(paw, 0.38, 0.135, 0.9)

-- Leftovers sewn together: a square of every colour she has, with stitches between them.
function ALL.patchwork(colours: Any): Any
	local _, ink = kinds(colours)
	local list = {
		colours.main,
		colours.second,
		colours.accent,
		mix(colours.main, WHITE, 0.45),
		mix(colours.accent, WHITE, 0.5),
		Cut.shade(colours.main, 0.8),
	}
	local size = 0.46
	return {
		under = function(colour, x, y, z, a, b, c, scale)
			if ink(colour) then
				return colour
			end
			local u, v, side = lay(x, y, z, a, b, c)
			local i, j = floor(u / size), floor(v / size)
			local pick = list[floor(dice(i, j, side) * #list) + 1]
			local p, q = u - i * size, v - j * size
			local from = min(p, size - p, q, size - q)
			local along = if min(p, size - p) < min(q, size - q) then q else p
			local dash = along / 0.075
			local stitch = cover(0.011 - abs(from - 0.03), scale)
				* (if dash - floor(dash) < 0.6 then 1 else 0)
			local kind = dice(i, j, side + 7)
			if kind > 0.72 then -- some of them have dots
				local du, dv = cell(p, q, 0.13)
				pick = mix(pick, WHITE, 0.7 * cover(0.03 - sqrt(du * du + dv * dv), scale))
			elseif kind < 0.22 then
				local at = (p + q) / 0.12
				pick = mix(pick, WHITE, 0.4 * cover((0.25 - abs(at - floor(at) - 0.5)) * 0.12, scale))
			end
			return mix(pick, mix(Cut.shade(pick, 1.6), INK, 0.4), stitch)
		end,
		flat = function(colour)
			return colour
		end,
	}
end

local RAINBOW = { 0xFF6B7A, 0xFFA552, 0xFFE066, 0x7BE07F, 0x5CB8FF, 0xB48CFF }
function ALL.rainbow(colours: Any): Any
	local main, ink = kinds(colours)
	return {
		under = function(colour, x, y, z, a, b, c, scale)
			local much = if ink(colour) then 0 else main(colour)
			if much <= 0 then
				return colour
			end
			local u = lay(x, y, z, a, b, c)
			local at = -(y + 0.05 * sin(u * 5)) / 0.21
			local n = floor(at)
			local on = RAINBOW[n % 6 + 1]
			local edge = cover((at - n) * 0.21, scale) -- half a pixel of the band before
			return mix(colour, if edge < 1 then mix(RAINBOW[(n - 1) % 6 + 1], on, edge) else on, much)
		end,
		flat = function(colour)
			return if main(colour) > 0.5 then RAINBOW[5] else colour
		end,
	}
end

-- ─── Shines ──────────────────────────────────────────────────────────────────────────

-- The shade of a comic: small dots that grow into the dark, and a clean white light.
function ALL.comic(colours: Any): Any
	local _, ink = kinds(colours)
	local LX, LY, LZ = Cut.LIGHT[1], Cut.LIGHT[2], Cut.LIGHT[3]
	return {
		over = function(colour, x, y, z, a, b, c, scale)
			if ink(colour) then
				return colour
			end
			local light = a * LX + b * LY + c * LZ
			if light > 0.86 then
				return mix(colour, WHITE, 0.75)
			end
			local dark = clamp((0.62 - light) / 0.9, 0, 1)
			if dark <= 0 or scale < 60 then
				return colour
			end
			local u, v = lay(x, y, z, a, b, c)
			-- The dots of a print stand in rows that run aslant.
			u, v = cell((u + v) * 0.7071, (v - u) * 0.7071, 0.085)
			return mix(colour, Cut.shade(colour, 1.5), cover(0.05 * sqrt(dark) - sqrt(u * u + v * v), scale))
		end,
		flat = function(colour)
			return colour
		end,
	}
end

-- Hard candy: more colour, a window of light and a warm glow from below.
function ALL.candy(colours: Any): Any
	local _, ink = kinds(colours)
	local rich: { [number]: number } = {}
	local function sweet(colour: number): number
		local out = rich[colour]
		if not out then
			local h, s, l = Cut.toHsl(colour)
			out = if s < 0.12 then colour else Cut.fromHsl(h, min(1, s * 1.25 + 0.1), l)
			rich[colour] = out
		end
		return out
	end
	return {
		over = function(colour, _, _, _, a, b, c)
			if ink(colour) then
				return colour
			end
			local on = sweet(colour)
			local h = -0.38 * a + 0.72 * b - 0.58 * c
			if h > 0.955 then
				return mix(on, WHITE, 0.92)
			elseif h > 0.86 and h < 0.9 then
				return mix(on, WHITE, 0.42)
			elseif b < -0.5 or (b < 0 and -c < 0.25 and h < -0.2) then
				return mix(on, WHITE, 0.22)
			end
			return on
		end,
		flat = sweet,
	}
end

-- Metal as it is drawn: a bright sky, a dark line where the land begins, light from the ground. { sky, light, middle, line, ground }
local function metal(one: { number }, two: { number }, glints: number): (Any) -> Any
	return function(colours: Any): Any
		local main, ink = kinds(colours)
		local function of(colour: number, i: number): number
			local much = main(colour)
			return if much >= 1 then one[i] elseif much <= 0 then two[i] else mix(two[i], one[i], much)
		end
		return {
			under = function(colour, x, y, z, a, b, c, scale)
				if ink(colour) then
					return colour
				end
				local t = b + 0.16 * sin(x * 5.2 + z * 4.1 + y * 1.3) + 0.07 * sin(y * 11 + x * 3)
				local on = of(
					colour,
					if t > 0.62
						then 1
						elseif t > 0.24 then 2
						elseif t > -0.02 then 3
						elseif t > -0.17 then 4
						else 5
				)
				if glints > 0 and scale > 60 then
					local u, v, side = lay(x, y, z, a, b, c)
					local i, j
					u, v, i, j = cell(u, v, 0.52)
					if dice(i, j, side) < glints then
						on = mix(on, WHITE, cover(spark(u, v, 0.1 + 0.05 * dice(j, i, side)), scale))
					end
				end
				return on
			end,
			flat = function(colour)
				return if ink(colour) then colour else of(colour, 2)
			end,
		}
	end
end
ALL.silver = metal(
	{ 0xFFFFFF, 0xDDEAF8, 0xA9BEDA, 0x54668C, 0x8CA4C6 },
	{ 0xCBD8EA, 0x93A5C2, 0x6B7C98, 0x323E5A, 0x566784 },
	0.16
)
ALL.gold = metal(
	{ 0xFFF8D2, 0xFFDA62, 0xF3AC2E, 0x9A5814, 0xDC8E22 },
	{ 0xFFF0B8, 0xF7CB58, 0xD99A30, 0x74430F, 0xB87726 },
	0.22
)
-- (No rose gold: on trousers and a shirt it was bare skin from ten studs away.)
ALL.beetle = metal(
	{ 0xF0FFF2, 0x86F5C6, 0x2FBBA4, 0x3A2380, 0x9560E6 },
	{ 0xDCD2FF, 0xA583F0, 0x6B47C8, 0x1D3B6E, 0x2F9E9A },
	0.2
)

local HOLO = { 0xFFB0E4, 0xFFD3A6, 0xFFF5A8, 0xB4F6CC, 0xA0E9FF, 0xC3B5FF }
function ALL.holo(colours: Any): Any
	local main, ink = kinds(colours)
	return {
		under = function(colour, x, y, z, a, b, c, scale)
			if ink(colour) then
				return colour
			end
			local at = (x * 0.9 + y * 1.35 + z * 0.7 + b * 0.35 + a * 0.3 + 0.07 * sin(y * 9 + x * 4)) * 2.6
			local n = floor(at)
			local on = HOLO[n % 6 + 1]
			-- A thin white line where one colour becomes the next, as on the back of a sticker.
			if at - n < 0.09 then
				on = WHITE
			end
			local much = main(colour)
			local out = mix(mix(colour, 0xF4F0FF, 0.7), on, 0.4 + 0.6 * much)
			if scale > 60 then
				local u, v, side = lay(x, y, z, a, b, c)
				local i, j
				u, v, i, j = cell(u, v, 0.4)
				if dice(i, j, side) < 0.3 then
					out = mix(out, WHITE, cover(spark(u, v, 0.09), scale))
				end
			end
			return out
		end,
		flat = function(colour)
			return if ink(colour) then colour elseif main(colour) > 0.5 then HOLO[6] else 0xF4F0FF
		end,
	}
end

-- A piece of the night: clouds of light in four steps, small stars, now and then one with rays.
local NIGHTS = {
	{ 0x1A0E48, 0x33197E, 0x6A32BE, 0xC058D8, 0xFF9AD6 },
	{ 0x0C1648, 0x143679, 0x226CB4, 0x3DBBDF, 0xB4F4FF },
}
function ALL.galaxy(colours: Any): Any
	local main, ink = kinds(colours)
	return {
		under = function(colour, x, y, z, a, b, c, scale)
			if ink(colour) then
				return 0x0B0726
			end
			local night = NIGHTS[if main(colour) > 0.5 then 1 else 2]
			local n = math.noise(x * 1.7 + 3.1, y * 1.5 - 1.7, z * 1.7)
				+ 0.45 * math.noise(x * 4.1, y * 4.1 + 9, z * 4.1)
			local on = night[if n > 0.44
				then 5
				elseif n > 0.27 then 4
				elseif n > 0.07 then 3
				elseif n > -0.17 then 2
				else 1]
			local u, v, side = lay(x, y, z, a, b, c)
			local p, q, i, j = cell(u, v, 0.115)
			local luck = dice(i, j, side)
			if luck < 0.4 then
				p += (dice(j, i, side) - 0.5) * 0.07
				q += (dice(i, side, j) - 0.5) * 0.07
				on = mix(on, WHITE, cover(0.006 + 0.03 * luck - sqrt(p * p + q * q), scale))
			end
			p, q, i, j = cell(u + 0.2, v + 0.13, 0.55)
			if dice(i, j, side + 5) < 0.45 then
				on = mix(on, WHITE, cover(spark(p, q, 0.13), scale))
			end
			return on
		end,
		flat = function(colour)
			return NIGHTS[if main(colour) > 0.5 then 1 else 2][2]
		end,
	}
end

-- Broken into pieces: the number of the piece one is in, and how far its edge is.
local function shards(x: number, y: number, z: number, size: number): (number, number)
	x, y, z = x / size, y / size, z / size
	local i, j, k = floor(x - 0.5), floor(y - 0.5), floor(z - 0.5)
	local one, two, id = 9, 9, 0
	for p = i, i + 1 do
		for q = j, j + 1 do
			for r = k, k + 1 do
				local own = dice(p, q, r)
				local dx = p + 0.5 + (own - 0.5) * 0.9 - x
				local dy = q + 0.5 + (own * 7.3 % 1 - 0.5) * 0.9 - y
				local dz = r + 0.5 + (own * 13.7 % 1 - 0.5) * 0.9 - z
				local d = dx * dx + dy * dy + dz * dz
				if d < one then
					one, two, id = d, one, own
				elseif d < two then
					two = d
				end
			end
		end
	end
	return id, (sqrt(two) - sqrt(one)) * size * 0.5
end

local ICE = { { 0xF0FDFF, 0xC6F0FF, 0x9ADCFF, 0x74C2FA }, { 0x9CCBFF, 0x6FA9F2, 0x4C86DE, 0x3769C6 } }
function ALL.ice(colours: Any): Any
	local main, ink = kinds(colours)
	return {
		under = function(colour, x, y, z, _, b, _, scale)
			if ink(colour) then
				return colour
			end
			local tones = ICE[if main(colour) > 0.5 then 1 else 2]
			local id, edge = shards(x, y, z, 0.42)
			local on = tones[clamp(floor(id * 3 + 1.6 - b * 0.9), 1, 4)]
			return mix(on, WHITE, cover(0.012 - edge, scale))
		end,
		flat = function(colour)
			return if ink(colour) then colour else ICE[if main(colour) > 0.5 then 1 else 2][2]
		end,
	}
end

function ALL.lava(colours: Any): Any
	local main, ink = kinds(colours)
	local ROCK = { { 0x3A2433, 0x4B2E3F, 0x2C1B2A }, { 0x6B2436, 0x7F2B38, 0x561D30 } }
	return {
		-- Over the shade: the cracks shine, so no shade lies on them.
		over = function(colour, x, y, z, _, b, _, scale)
			if ink(colour) then
				return 0x140A14
			end
			local id, edge = shards(x, y, z, 0.46)
			local on = ROCK[if main(colour) > 0.5 then 1 else 2][floor(id * 2.99) + 1]
			on = if b < -0.1 then Cut.shade(on, 0.8) else on
			on = mix(on, 0xC2361F, cover(0.044 - edge, scale))
			on = mix(on, 0xFF7A1F, cover(0.03 - edge, scale))
			return mix(on, 0xFFE27A, cover(0.012 - edge, scale))
		end,
		flat = function(colour)
			return ROCK[if main(colour) > 0.5 then 1 else 2][1]
		end,
	}
end

Stuff.IDS = {
	"stripes",
	"dots",
	"checks",
	"stars",
	"hearts",
	"paws",
	"rainbow",
	"patchwork",
	"comic",
	"candy",
	"silver",
	"beetle",
	"gold",
	"ice",
	"lava",
	"holo",
	"galaxy",
}

function Stuff.new(id: any, colours: Any): Any
	local make = ALL[id]
	return make and make(colours)
end

return Stuff
