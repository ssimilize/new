--!native
--!optimize 2
--[[
	Lunar: what the outfit of the Moon is made of. Her right side is day: pale dust with craters in the hard light of one lamp; her left
	side is night: blue, with stars. Where something ends it is broken off, and inside the moon is a biscuit.

		Lunar.half(x, y, z) -> studs      above 0 = day, the bent line down her middle; the same one for every piece
		Lunar.on(w, shape, { side = fn | 1 | -1, size = 0.36, seed = 1, at = CFrame?, first = fn(x, y, z, nx, ny, nz, old) -> 0x | nil,
		                     craters = true, stars = true })
		          paints both. side = 1: all day, -1: all night. at: places are asked there (a shape made around its own middle that shall
		          go on with the pattern of its neighbour). first: what lies on top of it, else nil
		Lunar.crust(w, x, y, z) -> colour      where it is broken: biscuit with pores
		Lunar.crumb(w, r, { seed, side = 1, flat = 0.8, bare }) -> Shape      a small stone of it around the origin: dust above, biscuit
		          below; bare: from the inside of the moon, biscuit all around
		Lunar.colours(w) -> { day, shade, deep, bright, night, dusk, star, crust, pore, gold }
		Lunar.rough(degrees, seed) -> -1 .. 1      how a broken edge runs around her; goes round without a seam
]]
type Any = any
local V = Vector3.new
local floor, sqrt, sin, cos, max, min, pi =
	math.floor, math.sqrt, math.sin, math.cos, math.max, math.min, math.pi
local noise = math.noise

local Lunar = {}

-- The lamp stands at her right, high, a little in front.
local LX, LY, LZ = 0.74, 0.5, -0.45

function Lunar.half(x: number, y: number, z: number): number
	local k = (y - 2.3) / 0.8
	k = min(k * k, 1.4)
	-- In front the day bulges over the middle, behind the night does.
	local front = math.clamp(-z * 3, -1, 1)
	return x + front * (0.17 - 0.3 * k)
end

function Lunar.colours(w: Any): Any
	local known = w.lunar
	if known then
		return known
	end
	local c, mix = w.colours, w.Colour.mix
	known = {
		day = c.main,
		shade = mix(c.main, c.second, 0.27),
		deep = mix(mix(c.main, c.second, 0.4), w.ink, 0.34),
		bright = mix(c.main, 0xFFFFFF, 0.85),
		-- (A little ink in it: so it stays the night in every colour somebody dyes it.)
		night = mix(c.second, w.ink, 0.6),
		dusk = mix(c.second, c.metal, 0.24),
		gold = mix(c.accent, c.glow, 0.45),
		star = mix(c.glow, 0xFFFFFF, 0.5),
		crust = c.accent,
		pore = mix(c.accent, c.second, 0.36),
		toast = mix(c.accent, 0xFFFFFF, 0.42),
	}
	w.lunar = known
	return known
end

function Lunar.rough(degrees: number, seed: number?): number
	local a, n = math.rad(degrees), (seed or 1) * 1.37
	return 0.42 * sin(a * 7 + n) + 0.34 * sin(a * 11 + 2.1 * n) + 0.24 * sin(a * 17 + 3.3 * n)
end

function Lunar.crust(w: Any, x: number, y: number, z: number): number
	local k = Lunar.colours(w)
	local n = noise(x * 17, y * 17, z * 17)
	return if n > 0.3 then k.pore elseif n < -0.36 then k.toast else k.crust
end

-- A number between 0 and 1 for a cell; the same everywhere.
local function dice(a: number, b: number, c: number, n: number): number
	local v = sin(a * 127.1 + b * 311.7 + c * 74.7 + n * 43.3) * 43758.5453
	return v - floor(v)
end

-- Every crater is a ball cut by the surface. Its colour there, or nil.
local function crater(
	k: Any,
	x: number,
	y: number,
	z: number,
	size: number,
	seed: number,
	night: boolean
): number?
	local i, j, l = floor(x / size - 0.5), floor(y / size - 0.5), floor(z / size - 0.5)
	local found
	for a = i, i + 1 do
		for b = j, j + 1 do
			for c = l, l + 1 do
				local r = dice(a, b, c, seed)
				if r < 0.3 then
					continue
				end
				r = size * (0.12 + 0.36 * ((r - 0.3) / 0.7) ^ 1.6)
				local dx = x - (a + 0.5 + 0.44 * (dice(b, c, a, seed + 1) - 0.5) * 2) * size
				local dy = y - (b + 0.5 + 0.44 * (dice(c, a, b, seed + 2) - 0.5) * 2) * size
				local dz = z - (c + 0.5 + 0.44 * (dice(a, c, b, seed + 3) - 0.5) * 2) * size
				local u = sqrt(dx * dx + dy * dy + dz * dz) / r
				if u > 1.2 then
					continue
				end
				local e = (dx * LX + dy * LY + dz * LZ) / r
				if u < 1 then
					if night then
						-- In the dark only the wall across from the lamp is seen.
						return if u > 0.72 and e < -0.42 then k.bright else k.night
					end
					local px, py, pz = dx / r + LX * 0.24, dy / r + LY * 0.24, dz / r + LZ * 0.24
					if px * px + py * py + pz * pz > 0.92 then
						return k.deep
					end
					return k.shade
				elseif e < -0.3 then
					found = k.bright
				end
			end
		end
	end
	return found
end

local function star(k: Any, x: number, y: number, z: number, seed: number): number?
	local size = 0.2
	local a, b, c = floor(x / size), floor(y / size), floor(z / size)
	local r = dice(a, b, c, seed + 7)
	if r < 0.42 then
		return nil
	end
	r = 0.011 + 0.026 * ((r - 0.42) / 0.58) ^ 3
	local dx = x - (a + 0.3 + 0.4 * dice(b, c, a, seed + 8)) * size
	local dy = y - (b + 0.3 + 0.4 * dice(c, a, b, seed + 9)) * size
	local dz = z - (c + 0.3 + 0.4 * dice(a, c, b, seed + 10)) * size
	return if dx * dx + dy * dy + dz * dz < r * r then k.star else nil
end

function Lunar.on(w: Any, shape: Any, o: Any)
	local k = Lunar.colours(w)
	local side, size, seed, first, at = o.side or Lunar.half, o.size or 0.36, o.seed or 1, o.first, o.at
	local fixed = if type(side) == "number" then side else nil
	local craters, stars = o.craters ~= false, o.stars ~= false
	local far = w.far
	w.Cut.split(shape, function()
		return 1
	end, function(x, y, z, nx, ny, nz, old)
		if first then
			local got = first(x, y, z, nx, ny, nz, old)
			if got then
				return got
			end
		end
		local s
		if at then
			local p = at * V(x, y, z)
			local n = at:VectorToWorldSpace(V(nx, ny, nz))
			x, y, z, nx, ny, nz = p.X, p.Y, p.Z, n.X, n.Y, n.Z
		end
		s = fixed or side(x, y, z)
		if s > 0 then
			if far then
				return k.day
			end
			-- Beside the line to the night the light comes in flat.
			local lit = nx * LX + ny * LY + nz * LZ
			local got = if craters then crater(k, x, y, z, size, seed, false) else nil
			if s < 0.03 then
				return k.deep
			elseif got then
				return got
			end
			return if lit < -0.34 or s < 0.075 then k.shade else k.day
		end
		if far then
			return k.night
		end
		if craters and not fixed and s > -0.24 then
			local got = crater(k, x, y, z, size, seed, true)
			if got == k.bright then
				return got
			end
		end
		return (stars and star(k, x, y, z, seed))
			or (if nx * LX + ny * LY + nz * LZ > 0.74 then k.dusk else k.night)
	end)
end

function Lunar.crumb(w: Any, r: number, options: Any?): Any
	local o = options or {}
	local k = Lunar.colours(w)
	local seed, flat = o.seed or 1, o.flat or 0.8
	local many = if w.far then 3 else 4
	local rows = {}
	for i = 0, many do
		local a = pi * i / many
		rows[i + 1] = { -r * flat * cos(a), max(r * sin(a), 0.004) }
	end
	local top = if o.bare then k.crust elseif (o.side or 1) > 0 then k.day else k.night
	local shape = w.Loft.make(rows, { sides = if w.far then 5 else 7, crisp = 24, colour = top })
	for i = 1, #shape.x do
		local x, y, z = shape.x[i], shape.y[i], shape.z[i]
		local f = 1 + 0.34 * noise(x / r * 1.7 + seed * 5.3, y / r * 1.7, z / r * 1.7 + seed)
		shape.x[i], shape.y[i], shape.z[i] = x * f, y * f, z * f
	end
	shape:Touch()
	if not w.far then
		w.Cut.split(shape, function()
			return 1
		end, function(x, y, z, nx, ny, nz)
			local edge = r * (0.1 + 0.18 * noise(x / r * 2 + seed, z / r * 2, 3))
			if o.bare or y < edge then
				return Lunar.crust(w, x, y, z)
			end
			if top == k.night then
				return star(k, x * 1.6, y * 1.6, z * 1.6, seed) or k.night
			end
			return if nx * LX + ny * LY + nz * LZ < -0.1 then k.shade else k.day
		end)
	end
	return shape
end

return Lunar
