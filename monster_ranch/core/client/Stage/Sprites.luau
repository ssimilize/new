--[[
	Sprites: the little pictures the effects are made of, drawn by the client itself when the game starts (64 pixels, white
	with darker shading, so any colour can tint them). About 26 of them, 2 milliseconds of drawing a frame, a few seconds
	in all; until one is ready, or where images may not be made, a built-in file stands in.

		local sprites = Sprites.new(root)       draws in the background
		sprites:Put(instance, "star")           ParticleEmitter, Beam, Trail, Decal or ImageLabel
		Sprites.draw(name) -> buffer, side      RGBA, for the specs

	A shape is a signed distance in a square from -1 to 1, y up: below 0 is inside. `ink` draws the darker rim that makes
	a sticker of it, `shade` the darker lower half, `fine` = 2 twice as many pixels for what gets as large as a pet.
]]

local Picture = require(script.Parent.Picture)

local SIZE = 64
local BUDGET = 0.002 -- seconds a frame

local Sprites = {}
Sprites.__index = Sprites

local abs, min, max, sqrt, sin, cos, atan2, pi =
	math.abs, math.min, math.max, math.sqrt, math.sin, math.cos, math.atan2, math.pi
local clamp, noise = math.clamp, math.noise

-- ─── Shapes ─────────────────────────────────────────────────────────────────────────

local function length(x: number, y: number): number
	return sqrt(x * x + y * y)
end

local function segment(x: number, y: number, ax: number, ay: number, bx: number, by: number): number
	local px, py, dx, dy = x - ax, y - ay, bx - ax, by - ay
	local u = clamp((px * dx + py * dy) / (dx * dx + dy * dy), 0, 1)
	return length(px - dx * u, py - dy * u)
end

-- A star with n points, r1 out, r2 in.
local function star(x: number, y: number, n: number, out: number, inner: number): number
	local wedge = pi / n
	local a = atan2(x, y) % (2 * wedge)
	if a > wedge then
		a = 2 * wedge - a
	end
	local r = length(x, y)
	local px, py = r * cos(a), r * sin(a) -- the tip lies on the x axis
	local qx, qy = inner * cos(wedge), inner * sin(wedge)
	local ex, ey = qx - out, qy
	local side = ((px - out) * ey - py * ex) / length(ex, ey)
	return side
end

-- Two circles cut into a leaf that stands upright.
local function leaf(x: number, y: number, tall: number, wide: number): number
	local r = (tall * tall + wide * wide) / (2 * wide)
	return length(abs(x) + r - wide, y) - r
end

-- Two shapes that flow into each other like paint.
local function melt(a: number, b: number, wide: number): number
	local near = max(wide - abs(a - b), 0) / wide
	return min(a, b) - near * near * wide / 4
end
local ARMS = { 0.8, 0.62, 0.74, 0.58, 0.82, 0.66, 0.72, 0.6, 0.78 } -- how far the arms of a splash reach

local function blob(x: number, y: number, size: number, rough: number, seed: number): number
	local a = atan2(y, x)
	local bump = noise(cos(a) * 1.3 + seed, sin(a) * 1.3, seed * 0.7) * rough
	return length(x, y) - size - bump
end

local function box(x: number, y: number, w: number, h: number, round: number): number
	local qx, qy = abs(x) - w + round, abs(y) - h + round
	return length(max(qx, 0), max(qy, 0)) + min(max(qx, qy), 0) - round
end

local function bumps(x: number, y: number, list: { { number } }): number
	local d = 9
	for _, c in list do
		d = min(d, length(x - c[1], y - c[2]) - c[3])
	end
	return d
end

-- Every sprite: fn(x, y) -> distance, or, with `raw`, opacity and brightness.
local LIST: { [string]: any } = {
	star = {
		ink = 0.13,
		shade = 0.2,
		like = "sparkles",
		at = function(x, y)
			return star(x, y, 5, 0.9, 0.47) - 0.05
		end,
	},
	spark = {
		like = "sparkles",
		raw = function(x, y)
			local d = (abs(x) ^ 0.5 + abs(y) ^ 0.5) ^ 2
			local glow = max(0, 1 - length(x, y)) ^ 2 * 0.5
			return clamp((0.95 - d) * 6, 0, 1) + glow, 1
		end,
	},
	glow = {
		like = "glow",
		raw = function(x, y)
			return max(0, 1 - length(x, y)) ^ 2, 1
		end,
	},
	-- A wave seen from above: sharp outside, melting inwards.
	wave = {
		like = "ring",
		raw = function(x, y)
			local r = length(x, y)
			if r > 0.96 or r < 0.45 then
				return clamp((0.98 - r) * 30, 0, 1) * (if r < 0.45 then 0 else 1), 1
			end
			return ((r - 0.45) / 0.51) ^ 3, 1
		end,
	},
	-- The same with a rough edge: dust that is pushed along the ground.
	dustwave = {
		like = "ring",
		raw = function(x, y)
			local a = atan2(y, x)
			local r = length(x, y)
				+ noise(cos(a) * 3.1, sin(a) * 3.1, 0.3) * 0.16
				+ noise(x * 5, y * 5, 2.2) * 0.1
			local u = clamp((r - 0.4) / 0.45, 0, 1)
			return u * u * clamp((0.9 - r) * 9, 0, 1), 0.86 + 0.14 * u
		end,
	},
	hoop = {
		like = "ring",
		ink = 0.05,
		at = function(x, y)
			return abs(length(x, y) - 0.8) - 0.09
		end,
	},
	bubble = {
		like = "bubble",
		raw = function(x, y)
			local r = length(x, y)
			local rim = clamp((0.1 - abs(r - 0.82)) * 12, 0, 1)
			local shine = clamp((0.13 - segment(x, y, -0.5, 0.25, -0.24, 0.52)) * 12, 0, 1)
			local dot = clamp((0.09 - length(x - 0.42, y + 0.42)) * 14, 0, 1)
			return max(rim * 0.9, shine, dot, if r < 0.82 then 0.16 else 0), 1
		end,
	},
	drop = {
		like = "circle",
		ink = 0.1,
		shade = 0.18,
		at = function(x, y)
			local h = clamp((y + 0.3) / 1.15, 0, 1)
			return length(x, y + 0.3 - h * 1.15) - 0.58 * (1 - h) ^ 0.8 - 0.02
		end,
	},
	heart = {
		like = "circle",
		ink = 0.11,
		shade = 0.18,
		at = function(x, y)
			local px, py = abs(x) * 0.68, (y + 0.74) * 0.68
			if px + py > 1 then
				return (length(px - 0.25, py - 0.75) - 0.3536) / 0.68
			end
			local along = max(px + py, 0) * 0.5
			local d = min(length(px, py - 1), length(px - along, py - along))
			return d * (if px - py < 0 then -1 else 1) / 0.68
		end,
	},
	petal = {
		like = "circle",
		ink = 0.07,
		shade = 0.22,
		at = function(x, y)
			local bent = x + 0.22 * y * y - 0.1
			return max(leaf(bent, y, 0.92, 0.42), 0.12 - length(bent, y - 1.0))
		end,
	},
	feather = {
		like = "circle",
		raw = function(x, y)
			local bent = x - 0.18 * y * y + 0.08
			local d = leaf(bent, y - 0.1, 0.82, 0.32)
			local stem = segment(bent, y, 0, -0.95, 0, 0.7) - 0.035
			local cut = abs(((y + abs(bent) * 0.9) * 5) % 1 - 0.5) - 0.06
			local solid = clamp(-d * 26, 0, 1) * (if cut < 0 and abs(bent) > 0.1 then 0.35 else 1)
			local line = clamp(-stem * 30, 0, 1)
			return max(solid, line), if stem < 0 then 0.72 else 0.9 + 0.1 * clamp(-d * 5, 0, 1)
		end,
	},
	flake = {
		like = "sparkles",
		at = function(x, y)
			local r = length(x, y)
			local a = (atan2(y, x) + pi / 6) % (pi / 3) - pi / 6
			local px, py = r * cos(a), abs(r * sin(a))
			return min(
				segment(px, py, 0, 0, 0.88, 0) - 0.07,
				segment(px, py, 0.5, 0, 0.7, 0.2) - 0.055,
				segment(px, py, 0.24, 0, 0.36, 0.13) - 0.05
			)
		end,
	},
	crumb = {
		like = "circle",
		ink = 0.16,
		shade = 0.25,
		at = function(x, y)
			return max(blob(x, y, 0.72, 0.5, 4.2), 0.18 - length(x - 0.55, y - 0.5))
		end,
	},
	z = {
		like = "circle",
		ink = 0.1,
		at = function(x, y)
			return min(
				segment(x, y, -0.5, 0.58, 0.5, 0.58),
				segment(x, y, 0.5, 0.58, -0.5, -0.58),
				segment(x, y, -0.5, -0.58, 0.5, -0.58)
			) - 0.2
		end,
	},
	-- Speed: pointed at the head (up), melting away behind.
	streak = {
		like = "glow",
		raw = function(x, y)
			local u = (y + 1) / 2
			local wide = 0.2 * u ^ 0.7 * clamp((1 - u) * 9, 0, 1) ^ 0.5
			return clamp((wide - abs(x)) * 14 + 0.3, 0, 1) * u ^ 1.4 * (if wide > 0 then 1 else 0), 1
		end,
	},
	-- One stroke of light on water, lying down: a long thin leaf, thicker below.
	glint = {
		like = "glow",
		raw = function(x, y)
			local edge = 0.13 * max(0, 1 - x * x) ^ 0.8
			local d = if y > 0 then y * 1.7 else -y
			return clamp((edge - d) * 22 + 0.3, 0, 1) * (if abs(x) < 0.99 then 1 else 0), 1
		end,
	},
	splat = { -- paint that hit the ground: a middle, nine arms with a drop at the end, three drops that flew on
		like = "circle",
		ink = 0.045,
		shade = 0.12,
		fine = 2,
		at = function(x, y)
			local d = length(x, y) - 0.46
			for i, long in ARMS do
				local a = (i + 0.16 * sin(i * 2.4)) * 2 * pi / #ARMS
				local ux, uy = cos(a), sin(a)
				local along, beside = x * ux + y * uy, abs(x * uy - y * ux)
				local neck = if along > 0 then max(beside - 0.13 + 0.1 * along / long, along - long) else 1
				d = melt(d, min(neck, length(x - ux * long, y - uy * long) - 0.055 - 0.035 * (i % 3)), 0.1)
			end
			return min(
				d,
				length(x - 0.86, y - 0.42) - 0.075,
				length(x + 0.6, y + 0.76) - 0.06,
				length(x + 0.36, y - 0.88) - 0.07
			)
		end,
	},
	crack = {
		like = "ring",
		at = function(x, y)
			local d = 9
			for arm = 0, 6 do
				local a = arm / 7 * 2 * pi + sin(arm * 5.1) * 0.25
				local r = 0.55 + 0.35 * abs(sin(arm * 2.3 + 0.4))
				local mx, my = cos(a + 0.22) * r * 0.5, sin(a + 0.22) * r * 0.5
				local ex, ey = cos(a - 0.05) * r, sin(a - 0.05) * r
				d = min(d, segment(x, y, 0, 0, mx, my) - 0.05, segment(x, y, mx, my, ex, ey) - 0.028)
			end
			return d
		end,
	},
	rays = {
		like = "burst",
		raw = function(x, y)
			local a, r = atan2(y, x), length(x, y)
			local beam = max(0, cos(a * 9)) ^ 1.5 * (0.75 + 0.25 * cos(a * 3 + 1))
			return clamp(beam * (1 - r) * 1.5, 0, 1) + max(0, 0.45 - r) * 1.2, 1
		end,
	},
	shard = {
		like = "triangle",
		raw = function(x, y)
			local d = max(-y - 0.7, x * 0.9 + y * 0.42 - 0.42, -x * 0.86 + y * 0.36 - 0.4)
			return clamp(-d * 24, 0, 1), if x * 0.8 + y * 0.3 > 0 then 1 else 0.74
		end,
	},
	coin = {
		like = "circle",
		raw = function(x, y)
			local r = length(x, y)
			local mark = star(x, y, 5, 0.46, 0.23)
			local light = if r > 0.76 then 0.62 elseif mark < 0 then 1 else 0.84
			return clamp((0.92 - r) * 26, 0, 1), light
		end,
	},
	paper = {
		like = "square",
		raw = function(x, y)
			local d = box(x + 0.12 * y, y, 0.46, 0.8, 0.08)
			return clamp(-d * 26, 0, 1), if y > 0.1 then 1 else 0.8
		end,
	},
	flame = {
		like = "smoke",
		raw = function(x, y)
			local h = clamp((y + 0.45) / 1.4, 0, 1)
			local sway = sin(y * 4 + 0.5) * 0.12 * h
			local d = length(x - sway, y + 0.45 - h * 1.4) - 0.5 * (1 - h) ^ 0.7
			return clamp(-d * 12 + 0.2, 0, 1), 0.7 + 0.3 * clamp(-d * 4, 0, 1)
		end,
	},
	-- Four kinds of dust: a drawn cloud, a soft one, a woolly one, a painted one.
	puff = {
		like = "smoke",
		ink = 0.09,
		shade = 0.2,
		at = function(x, y)
			return bumps(x, y, {
				{ -0.46, -0.2, 0.4 },
				{ 0.48, -0.24, 0.38 },
				{ -0.22, 0.24, 0.46 },
				{ 0.3, 0.16, 0.42 },
				{ 0, -0.36, 0.44 },
			})
		end,
	},
	smoke = {
		like = "smoke",
		raw = function(x, y)
			local r = length(x, y) + noise(x * 1.9, y * 1.9, 7.1) * 0.34
			return clamp(1 - r, 0, 1) ^ 1.2, 0.82 + 0.18 * clamp(y + 0.4, 0, 1)
		end,
	},
	wool = {
		like = "smoke",
		raw = function(x, y)
			local curl = noise(x * 6, y * 6, 3.3) * 0.16
			local d = bumps(
				x,
				y,
				{ { -0.36, -0.1, 0.42 }, { 0.36, -0.12, 0.42 }, { 0, 0.26, 0.46 }, { 0, -0.34, 0.4 } }
			) + curl
			return clamp(-d * 5, 0, 1), 0.86 + clamp(curl, -0.14, 0.14)
		end,
	},
	brush = {
		like = "smoke",
		raw = function(x, y)
			local d = blob(x, y * 1.35, 0.68, 0.34, 1.7)
			local bristle = noise(x * 1.4, y * 11, 5.2)
			return clamp(-d * 9, 0, 1) * clamp(1.15 + bristle * 1.4, 0, 1), 0.86 + bristle * 0.28
		end,
	},
}
Sprites.List = LIST

-- Built-in files, for when an own picture is not there.
local LIKE = {
	sparkles = "rbxasset://textures/particles/sparkles_main.dds",
	glow = "rbxasset://textures/particles/explosion01_implosion_main.dds",
	ring = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
	bubble = "rbxasset://textures/particles/forcefield_vortex_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
	circle = "rbxasset://textures/whiteCircle.png",
	burst = "rbxasset://textures/glow.png",
	triangle = "rbxasset://textures/triangle.png",
	square = "rbxasset://textures/particles/SquareParticle.png",
}

-- ─── Drawing ────────────────────────────────────────────────────────────────────────

-- edge = one pixel of soft edge
local function pixel(sprite: any, x: number, y: number, edge: number): (number, number)
	if sprite.raw then
		local alpha, light = sprite.raw(x, y)
		return clamp(alpha, 0, 1), light
	end
	local d = sprite.at(x, y)
	local light = 1
	if sprite.shade then
		light -= sprite.shade * clamp(0.5 - (y + x * 0.25) * 2.4, 0, 1)
	end
	if sprite.ink then
		light += (0.42 - light) * clamp((d + sprite.ink) * edge * 0.7 + 0.5, 0, 1)
	end
	return clamp(0.5 - d * edge, 0, 1), light
end

-- between(): called after every row; may yield.
function Sprites.draw(name: string, between: (() -> ())?): (buffer, number)
	local sprite = LIST[name]
	local side = SIZE * (sprite.fine or 1)
	local edge = side / 2
	local out = buffer.create(side * side * 4)
	for row = 0, side - 1 do
		for column = 0, side - 1 do
			local x, y = (column + 0.5) / edge - 1, 1 - (row + 0.5) / edge
			local alpha, light = pixel(sprite, x, y, edge)
			local tone = math.round(clamp(light, 0, 1) * 255)
			local at = (row * side + column) * 4
			buffer.writeu8(out, at, tone)
			buffer.writeu8(out, at + 1, tone)
			buffer.writeu8(out, at + 2, tone)
			buffer.writeu8(out, at + 3, math.round(alpha * 255))
		end
		if between then
			between()
		end
	end
	return out, side
end

function Sprites.new()
	local self = setmetatable({ _ready = {}, _images = {} }, Sprites)
	task.spawn(function()
		local names = {}
		for name in LIST do
			table.insert(names, name)
		end
		table.sort(names)
		local started = os.clock()
		local function between()
			if os.clock() - started > BUDGET then
				task.wait()
				started = os.clock()
			end
		end
		for _, name in names do
			local pixels, side = Sprites.draw(name, between)
			local content = Picture.from(pixels, side)
			if not content then
				return -- images may not be made here: the built-in files do it
			end
			self._ready[name] = content
			task.wait()
			started = os.clock()
		end
	end)
	return self
end

local missed = {}

function Sprites:Put(instance: any, name: string)
	if not LIST[name] then -- one picture less, never a step of the hero less
		if not missed[name] then
			missed[name] = true
			warn("[Sprites] nobody has drawn " .. name)
		end
		name = "glow"
	end
	local content = self._ready[name]
	local label = instance:IsA("ImageLabel")
	if content then
		instance[if label then "ImageContent" else "TextureContent"] = content
	else
		instance[if label then "Image" else "Texture"] = LIKE[LIST[name].like]
	end
end

return Sprites
