--!native
--[[
	Mane: many locks from a few numbers. A hairstyle says where its rows of locks begin and how they fall; Mane sets them.

		Mane.set(hair, defaults) -> lock(name, wide, path, options)       hair:Lock with the same options for all of them
		Mane.row(lock, name, { turns, wide, path = fn(turn, i) -> { places }, options = table | fn(turn, i) })
		Mane.WIDE.broad | slim | leaf | strand                                how a lock swells and ends, times `size`
		Mane.wide(kind, size) -> { ... }
		Mane.glints(hair, colour, { { degrees wide, { turn, height }, ... } })      instead of the ring of light: strokes of
		                       a brush across the crown, swollen in the middle, sharp at both ends. colour: 0xRRGGBB or fn(before)
		Mane.fold(hair, colour, share)      every lock like folded paper: one half in this colour, cut off by a straight line
		Mane.strand(hair, colour | fn(colour) -> colour)      the light strand of each lock
]]

local Mane = {}

Mane.WIDE = {
	broad = { 0.36, 0.58, 0.6, 0.42, 0 }, -- strong until late, then a quick sharp end
	leaf = { 0.3, 0.56, 0.6, 0.38, 0.16, 0 }, -- a long end
	slim = { 0.2, 0.3, 0.28, 0.16, 0 },
	strand = { 0.1, 0.16, 0.14, 0.08, 0 },
	rope = { 0.3, 0.34, 0.34, 0.32, 0.26, 0 },
}

function Mane.wide(kind: string, size: number?): { number }
	local out = {}
	for i, v in Mane.WIDE[kind] do
		out[i] = v * (size or 1)
	end
	return out
end

function Mane.set(hair: any, defaults: any?): (string, any, any, any?) -> any
	return function(name, wide, path, options)
		local one = if defaults then table.clone(defaults) else {}
		for k, v in options or {} do
			one[k] = v
		end
		one.name, one.path = name, path
		one.wide = if type(wide) == "string" then Mane.wide(wide) else wide
		one.thick = one.thick or 0.5
		one.lines = one.lines or { 0.25 }
		one.bones = one.bones or 2
		if hair.w.far and one.ink == nil and hair.w.Lock.pick(one.wide, 0.4) < 0.3 then
			one.ink = false -- from afar a wisp would be nothing but its line
		end
		local bind = hair:Lock(one)
		if one.rise == false and type(bind) == "table" then
			bind.kind = "tail" -- when power lifts all hair it only stirs: something must stay on the head
		end
		return bind
	end
end

function Mane.row(lock: any, name: string, row: any)
	for i, turn in row.turns do
		local o = row.options
		lock(
			name,
			if type(row.wide) == "function" then row.wide(turn, i) else row.wide,
			row.path(turn, i),
			if type(o) == "function" then o(turn, i) else o
		)
	end
end

function Mane.fold(hair: any, colour: any, share: number?)
	local w = hair.w
	local LIGHT = Vector3.new(0.5, 0.75, 0).Unit
	hair._strands = function(_, shape, curve, options, paint)
		local middle = curve[#curve // 2 + 1]
		local way = (curve[math.min(#curve // 2 + 2, #curve)] - curve[#curve // 2]).Unit
		local out = options.out or (middle - w.M.head)
		local across = way:Cross(out - way * out:Dot(way))
		local lit = options.lit or (if across:Dot(LIGHT) >= 0 then 1 else -1)
		local wide, covered = options.wide or 0.3, options.dark or 0
		local much = options.fold or share or 0
		local function half(p: number): number
			return w.Lock.pick(wide, math.clamp(p, 0, 1)) / 2
		end
		shape.rules = {
			{
				-- Broad at the root, a sharp wedge at the tip.
				field = function(_, _, _, _, _, _, p, q, h)
					if h < 0 then
						return 0.05
					end
					return math.max(
						(-q * lit - much - 0.62 * p) * math.max(half(p), 0.03),
						(covered - p) * shape.long
					)
				end,
				inside = function(_, _, _, _, _, _, before, p)
					local tone = if type(colour) == "function" then colour(before) else colour
					return if p < covered then w.Cut.shade(tone, 0.7) else tone
				end,
			},
		}
		-- The inside too: the kit would shade white hair in lavender.
		local h, f, c = shape.h, shape.f, shape.c
		local inner = w.Cut.shade(if type(colour) == "function" then colour(paint(0.5)) else colour, 0.7)
		for i = 1, #f, 3 do
			if h[f[i]] + h[f[i + 1]] + h[f[i + 2]] < -0.2 then
				c[i], c[i + 1], c[i + 2] = inner, inner, inner
			end
		end
	end
end

-- The one light strand beside the lit edge of every lock in a colour of its own: on dark hair a paler one looks grey.
function Mane.strand(hair: any, colour: any)
	local kit = hair._strands
	hair._strands = function(self, shape, curve, options, paint, line)
		kit(self, shape, curve, options, paint, line)
		local many = #shape.rules
		if options.strands ~= false and many > 1 and hair.w.Lock.pick(options.wide or 0.3, 0.45) > 0.3 then
			shape.rules[many].inside = if type(colour) == "function"
				then function(_, _, _, _, _, _, _, p)
					return colour(paint(p))
				end
				else colour
		end
	end
end

function Mane.glints(hair: any, colour: any, strokes: any)
	local w = hair.w
	local HEAD = w.M.head
	local HX, HY, HZ = HEAD.X, HEAD.Y, HEAD.Z
	local sqrt, sin, abs, max, min = math.sqrt, math.sin, math.abs, math.max, math.min
	-- Every stroke is a row of numbers: its middle, how far it reaches, how broad it is, its places.
	local rows = {}
	for _, one in strokes do
		local path = {}
		for i = 1, #one - 1 do
			local p = one[i + 1]
			local a, e = math.rad(p[1]), math.rad(p[2])
			path[i] = Vector3.new(sin(a) * math.cos(e), sin(e), -math.cos(a) * math.cos(e))
		end
		local curve = if #path > 2 then w.Lock.soft(path, 4) else path
		local middle = curve[#curve // 2 + 1].Unit
		local half = math.rad(one[1]) / 2
		local row, reach = { 0, 0, 0, 0, half }, 0
		for _, p in curve do
			reach = max(reach, (p - middle).Magnitude)
			table.insert(row, p.X)
			table.insert(row, p.Y)
			table.insert(row, p.Z)
		end
		row[1], row[2], row[3], row[4] = middle.X, middle.Y, middle.Z, reach
		table.insert(rows, row)
	end
	hair._ring = function(_, shape)
		if hair.ring == false or w.far then
			return
		end
		w.Cut.split(shape, function(x, y, z, nx, ny, nz)
			x, y, z = x - HX, y - HY, z - HZ
			local r = sqrt(x * x + y * y + z * z)
			x, y, z = x / r, y / r, z / r
			local best = -9
			for _, row in rows do
				local half = row[5]
				local gap = half + row[4] - sqrt((x - row[1]) ^ 2 + (y - row[2]) ^ 2 + (z - row[3]) ^ 2)
				if gap <= max(best, -0.05) then
					best = max(best, gap)
					continue
				end
				local count = (#row - 5) // 3 - 1
				for i = 0, count - 1 do
					local o = 6 + i * 3
					local ax, ay, az = row[o], row[o + 1], row[o + 2]
					local bx, by, bz = row[o + 3] - ax, row[o + 4] - ay, row[o + 5] - az
					local px, py, pz = x - ax, y - ay, z - az
					local t = max(0, min(1, (px * bx + py * by + pz * bz) / (bx * bx + by * by + bz * bz)))
					local d = sqrt((px - bx * t) ^ 2 + (py - by * t) ^ 2 + (pz - bz * t) ^ 2)
					best = max(best, half * sin(math.pi * ((i + t) / count) ^ 0.8) - d)
				end
			end
			-- Only what looks outwards, and is not far out in a tip.
			return min(best * r, (nx * x + ny * y + nz * z - 0.3) * 0.4, 0.8 - abs(r - 1.1))
		end, colour)
	end
end

return Mane
