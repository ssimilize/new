--!native
--[[
	Brushes: shapes that several skies are painted with. Everything is in degrees, on a Canvas.

		Brushes.air(canvas, look, rng, stops?)        the colours of a look from below to above, and its stars. First.
		Brushes.stars(canvas, rng, count, low)        stars above an elevation
		Brushes.star(points, out, inner)              outline of a star
		Brushes.heart(size)                           outline of a heart
		Brushes.puffs(rng, count) -> puffs            a cloud as circles, from -1 to 1 wide, its flat side at 0
		Brushes.cloud(canvas, az, el, wide, puffs, { body, shade, light?, ink?, line?, alpha? })
		Brushes.heap(rng, rows) -> puffs              a tower of cloud, for Brushes.cloud: about as high as it is wide
		Brushes.bank(rng, count, low, high) -> fn(az)          upper edge of a row of round tops (for Canvas:Ridge)
		Brushes.sea(canvas, rng, from, light, shade)           clouds from an elevation down to the feet, near ones larger
		Brushes.island(canvas, az, el, wide, grass, rock, tree?)   a small floating island, far away
		Brushes.fbm(x, y, z)                          noise in three sizes, about -1 to 1
		Brushes.way(az, el) -> x, y, z                direction in the world
]]

local Brushes = {}

local sin, cos, rad, sqrt, floor, noise = math.sin, math.cos, math.rad, math.sqrt, math.floor, math.noise

function Brushes.stars(canvas: any, rng: any, count: number, low: number)
	local from = sin(rad(low))
	for i = 1, count do
		local az, el = rng:Float(0, 360), math.deg(math.asin(rng:Float(from, 1)))
		local tint = rng:Float(0, 1)
		local colour = if tint < 0.6
			then Color3.new(1, 1, 1)
			elseif tint < 0.85 then Color3.fromRGB(170, 205, 255)
			else Color3.fromRGB(255, 226, 170)
		canvas:Disc(az, el, 0.08 + 0.16 * rng:Float(0, 1) ^ 3, colour, rng:Float(0.35, 1))
		if i % 45 == 0 then
			canvas:Glow(az, el, 1.8, 1.8, colour, 0.5)
			canvas:Shape(az, el, Brushes.star(4, rng:Float(0.9, 1.7), 0.17), colour)
		end
	end
end

function Brushes.air(canvas: any, look: any, rng: any, stops: { any }?)
	canvas:Sweep(stops or {
		{ -90, look.ground },
		{ -8, look.ground },
		{ 3, look.low },
		{ 27, look.high },
		{ 66, look.top },
		{ 90, look.top },
	})
	if look.stars > 0.05 then
		Brushes.stars(canvas, rng, floor(700 * look.stars), -4)
	end
end

function Brushes.star(points: number, out: number, inner: number): { number }
	local list = {}
	for i = 0, points * 2 - 1 do
		local r, a = if i % 2 == 0 then out else inner, rad(90 + i * 180 / points)
		table.insert(list, r * cos(a))
		table.insert(list, r * sin(a))
	end
	return list
end

function Brushes.heart(size: number): { number }
	local list = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * math.pi
		table.insert(list, size * 16 * sin(a) ^ 3 / 16)
		table.insert(list, size * (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) / 16)
	end
	return list
end

function Brushes.puffs(rng: any, count: number): { { number } }
	local list = { { 0, 0.12, 0.92, 0.2 } }
	for i = 1, count do
		local x = -0.68 + 1.36 * (i - 0.5) / count + rng:Float(-0.05, 0.05)
		local r = (0.19 + 0.17 * cos(x * 1.9)) * rng:Float(0.85, 1.2)
		table.insert(list, { x, 0.05 + r * 0.72, r })
	end
	for _ = 1, count // 2 do
		table.insert(list, { rng:Float(-0.34, 0.34), 0.34 + rng:Float(0, 0.16), rng:Float(0.19, 0.29) })
	end
	return list
end

function Brushes.heap(rng: any, rows: number): { { number } }
	local list = { { 0, 0.1, 0.96, 0.16 } }
	for row = 1, rows do
		local up = (row - 1) / rows
		local half = 0.74 * (1 - up) ^ 0.8
		local count = math.max(1, floor(half * 5 + 0.5))
		for i = 1, count do
			local x = if count > 1 then -half + 2 * half * (i - 1) / (count - 1) else 0
			local r = (0.3 - 0.12 * up) * rng:Float(0.85, 1.2)
			table.insert(list, { x + rng:Float(-0.05, 0.05), 0.16 + up * 0.95 + rng:Float(-0.03, 0.05), r })
		end
	end
	return list
end

function Brushes.cloud(canvas: any, az: number, el: number, wide: number, puffs: { { number } }, style: any)
	local function pass(colour: Color3, grow: number, dx: number, dy: number, share: number, alpha: number?)
		for _, p in puffs do
			local r, flat = p[3] * wide, p[4] or 1
			local a, e = canvas:At(az, el, p[1] * wide + dx * r, p[2] * wide + dy * r * flat)
			canvas:Oval(a, e, r * share + grow, r * share * flat + grow, colour, alpha)
		end
	end
	if style.ink then
		pass(style.ink, style.line or 0.3, 0, 0, 1, style.alpha)
	end
	pass(style.shade, 0, 0, 0, 1, style.alpha)
	pass(style.body, 0, -0.05, 0.1, 0.88, style.alpha)
	if style.light then
		pass(style.light, 0, -0.14, 0.24, 0.62, style.alpha)
	end
end

function Brushes.bank(rng: any, count: number, low: number, high: number): (number) -> number
	local step = 360 / count
	local tops = {}
	for i = 0, count - 1 do
		tops[i] = { (i + rng:Float(-0.3, 0.3)) * step, step * rng:Float(0.75, 1.05), rng:Float(0.4, 1) }
	end
	return function(az: number): number
		local at = floor(az / step + 0.5)
		local best = 0
		for i = at - 1, at + 1 do
			local top = tops[i % count]
			local d = ((az - top[1] + 180) % 360 - 180) / top[2]
			if d * d < 1 then
				best = math.max(best, sqrt(1 - d * d) * top[3])
			end
		end
		return low + (high - low) * best
	end
end

function Brushes.sea(canvas: any, rng: any, from: number, light: Color3, shade: Color3)
	local el, size = from, 1.3
	while el > -76 do
		local count = math.max(7, floor(360 * cos(rad(el)) / (size * 3.1)))
		canvas:Ridge({
			top = Brushes.bank(rng, count, el - size * 1.2, el + size * 0.7),
			low = el - size * 3.4,
			colour = light,
			below = shade,
			fade = size * 2.4,
		})
		el -= size * 1.55
		size *= 1.24
	end
end

local ROCK = {
	-1,
	0,
	-0.78,
	-0.2,
	-0.55,
	-0.27,
	-0.4,
	-0.58,
	-0.16,
	-0.66,
	-0.02,
	-1.02,
	0.14,
	-0.7,
	0.36,
	-0.52,
	0.52,
	-0.26,
	0.8,
	-0.18,
	1,
	0,
}
local GRASS = {
	-1.06,
	0,
	-0.9,
	0.12,
	-0.5,
	0.18,
	0,
	0.21,
	0.5,
	0.17,
	0.92,
	0.11,
	1.06,
	0,
	0.82,
	-0.1,
	0.42,
	-0.05,
	0,
	-0.12,
	-0.42,
	-0.05,
	-0.82,
	-0.1,
}

function Brushes.island(
	canvas: any,
	az: number,
	el: number,
	wide: number,
	grass: Color3,
	rock: Color3,
	tree: Color3?
)
	canvas:Shape(az, el, ROCK, rock, 1, 0, wide)
	canvas:Shape(az, el, GRASS, grass, 1, 0, wide)
	if tree then
		for _, t in { { -0.42, 0.3, 0.2 }, { 0.3, 0.36, 0.26 }, { 0.55, 0.26, 0.15 } } do
			local a, e = canvas:At(az, el, t[1] * wide, t[2] * wide)
			local b, f = canvas:At(az, el, t[1] * wide, 0.12 * wide)
			canvas:Line({ b, f, a, e }, 0.06 * wide, rock)
			canvas:Disc(a, e + 0.08 * wide, t[3] * wide, tree)
		end
	end
end

function Brushes.fbm(x: number, y: number, z: number): number
	return noise(x, y, z)
		+ noise(x * 2.13 + 5.2, y * 2.13, z * 2.13) * 0.5
		+ noise(x * 4.41, y * 4.41 + 9.1, z * 4.41) * 0.25
end

function Brushes.way(az: number, el: number): (number, number, number)
	local a, e = rad(az), rad(el)
	return sin(a) * cos(e), sin(e), -cos(a) * cos(e)
end

return Brushes
