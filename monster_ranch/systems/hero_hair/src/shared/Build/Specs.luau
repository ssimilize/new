--!native
--[[
	Specs: glasses. One lens is drawn, the other is its mirror image; the frame is a flat ring with a front, an outside and an
	inside, cut from thick stuff. They sit on the nose, under the fringe, and wrap around the face a little.

		Specs.make(w, {
			outline = { { u, v } ... }      the glass on her right side, around its own middle: u away from the nose, v up
			at = { 0.46, -0.15 }            its middle: the eye
			wide = 0.06      how broad the frame is, seen from the front       deep = 0.09      how thick it is
			lift = 0.13      how far the glass stands off the face            bend = 0.6       0 flat, 1 as round as the face
			frame = 0xRRGGBB, side = its outside (default: a darker one)
			glass = fn(u, v) -> 0xRRGGBB | 0xRRGGBB            nil: no glass at all
			shapes = { { field = fn(u, v, side) -> above 0 inside, colour } ... }      glints and patterns on the glass, hard edges
			clear = false    true: one sees the eyes through it, and glints = { { u, half width, lean } } in the colour `glint`
			inside = true    false: the frame has no inner wall (another one stands in it)
			finish = "matt", line = 0.024
			screws = 4       so many painted around each glass
			gloss = { from, to }      degrees around the glass (0 = her right, 90 = above) where the frame shines
			bridge = { v = 0.06, wide = 0.05, rise = 0.04 } | false
			arms = { v = 0.05, wide = 0.045, colour } | false
		}) -> on(side, u, v, lift) -> Vector3, a place on the right (1) or left (-1) glass, for what is fixed to it
		Specs.round(r, tall, n) -> outline        Specs.bars(list) -> field: { { u, half width, lean } }, broad glints
]]

local Band = require(script.Parent.Band)
local Domino = require(script.Parent.Domino)
local Tube = require(script.Parent.Tube)

local Specs = {}

local V3 = Vector3.new

function Specs.round(r: number, tall: number?, n: number?): any
	local out, many = {}, n or 28
	for i = 1, many do
		local a = math.pi * 2 * (i - 1) / many
		out[i] = { r * math.cos(a), (tall or r) * math.sin(a) }
	end
	return out
end

function Specs.bars(list: any): (number, number, number) -> number
	return function(u, v, side)
		u *= side -- the lamp stands on one side of her
		local best = -1
		for _, one in list do
			best = math.max(best, one[2] - math.abs(u - one[1] - v * (one[3] or 0.6)))
		end
		return best
	end
end

-- The outline moved outwards by so much, sharp corners not further than twice that.
local function grown(outline: any, much: number): any
	local n, out = #outline, {}
	local turn = 0
	for i = 1, n do
		local a, b = outline[i], outline[i % n + 1]
		turn += a[1] * b[2] - b[1] * a[2]
	end
	local sign = if turn > 0 then 1 else -1
	for i = 1, n do
		local p, a, b = outline[(i - 2) % n + 1], outline[i], outline[i % n + 1]
		local ax, ay, bx, by = a[1] - p[1], a[2] - p[2], b[1] - a[1], b[2] - a[2]
		local la, lb =
			math.max(math.sqrt(ax * ax + ay * ay), 1e-5), math.max(math.sqrt(bx * bx + by * by), 1e-5)
		local nx, ny = (ay / la + by / lb) * sign, -(ax / la + bx / lb) * sign
		local long = math.max(math.sqrt(nx * nx + ny * ny), 1e-5)
		local far = much * math.min(2 / long, 1.9)
		out[i] = { a[1] + nx / long * far, a[2] + ny / long * far }
	end
	return out
end

function Specs.make(w: any, o: any): any
	local at = o.at or { 0.46, -0.15 }
	local lift, deep, wide, bend = o.lift or 0.13, o.deep or 0.09, o.wide or 0.06, o.bend or 0.6
	local outline = o.outline
	if w.far and #outline > 14 then
		local less = {}
		for i = 1, #outline, math.ceil(#outline / 12) do
			table.insert(less, outline[i])
		end
		outline = less
	end
	local outer = grown(outline, wide)
	local n = #outline
	-- The plane of a lens: across the face at its middle.
	local middle = Domino.on(w, at[1], at[2], 0)
	local across = (Domino.on(w, at[1] + 0.12, at[2], 0) - Domino.on(w, at[1] - 0.12, at[2], 0)).Unit
	local out = V3(across.Z, 0, -across.X).Unit
	if out.Z > 0 then
		out = -out
	end
	local function on(side: number, u: number, v: number, off: number): Vector3
		local flat = middle + across * u + V3(0, v, 0) + out * off
		local round = Domino.on(w, math.max(at[1] + u, 0), at[2] + v, off)
		local p = flat:Lerp(round, bend)
		return if side < 0 then V3(2 * w.M.head.X - p.X, p.Y, p.Z) else p
	end
	local frame, side = o.frame, o.side or w.Cut.shade(o.frame, 1)
	local own = {
		bind = "neck",
		home = "neck",
		finish = o.finish or "matt",
		tones = false,
		line = o.line or 0.024,
		far = true,
	}
	local function put(name: string, shape: any, more: any?)
		local options = table.clone(own)
		options.name = name
		for key, value in more or {} do
			options[key] = value
		end
		w:Put(shape, options)
	end
	local ring, glass = w.Shape.new(), w.Shape.new()
	local inside = o.inside ~= false and not w.far -- from afar nobody sees the wall inside a ring
	local gu, gv = {}, {} -- where on the glass a vertex lies
	local ringOwner, glassOwner = ring:Part("ball"), glass:Part("ball")
	for hand = 1, -1, -2 do
		local function quad(shape: any, a: number, b: number, c: number, d: number, colour: any, owner: any)
			if hand > 0 then
				shape:Quad(a, b, c, d, colour, -1, owner)
			else
				shape:Quad(a, d, c, b, colour, -1, owner)
			end
		end
		local base = #ring.x
		for i = 1, n do
			local a, b = outline[i], outer[i]
			local rows = {
				on(hand, a[1], a[2], lift - deep * 0.35),
				on(hand, a[1], a[2], lift + deep * 0.65),
				on(hand, b[1], b[2], lift + deep * 0.5),
				on(hand, b[1], b[2], lift - deep * 0.6),
			}
			for _, p in rows do
				ring:Vertex(p.X, p.Y, p.Z)
			end
		end
		for i = 1, n do
			local a, b = base + (i - 1) * 4, base + i % n * 4
			if inside then
				quad(ring, a + 1, b + 1, b + 2, a + 2, side, ringOwner)
			end
			quad(ring, a + 2, b + 2, b + 3, a + 3, frame, ringOwner)
			quad(ring, a + 3, b + 3, b + 4, a + 4, side, ringOwner)
		end
		if o.glass then
			-- Rings from the middle out: a soft bulge, and room for a colour that changes from above to below.
			local rings = if w.far or o.clear then 1 else o.rings or 3
			local start = #glass.x
			local p = on(hand, 0, 0, lift + 0.03)
			glass:Vertex(p.X, p.Y, p.Z)
			gu[#glass.x], gv[#glass.x] = 0, 0
			for r = 1, rings do
				local s = r / rings
				for i = 1, n do
					local a = outline[i]
					local q = on(hand, a[1] * s, a[2] * s, lift + 0.03 * (1 - s * s))
					glass:Vertex(q.X, q.Y, q.Z)
					gu[#glass.x], gv[#glass.x] = a[1] * s, a[2] * s
				end
			end
			for r = 1, rings do
				for i = 1, n do
					local j = i % n + 1
					if r == 1 then
						if hand > 0 then
							glass:Triangle(start + 1, start + 1 + j, start + 1 + i, 0xFFFFFF, -1, glassOwner)
						else
							glass:Triangle(start + 1, start + 1 + i, start + 1 + j, 0xFFFFFF, -1, glassOwner)
						end
					else
						local k, l = start + 1 + (r - 2) * n, start + 1 + (r - 1) * n
						quad(glass, k + i, k + j, l + j, l + i, 0xFFFFFF, glassOwner)
					end
				end
			end
		end
	end
	-- What looks to the front is the side that is drawn.
	local function front(shape: any, corner: number)
		local f, x, y = shape.f, shape.x, shape.y
		local a, b, c = f[corner], f[corner + 1], f[corner + 2]
		local ux, uy, vx, vy = x[b] - x[a], y[b] - y[a], x[c] - x[a], y[c] - y[a]
		if ux * vy - uy * vx > 0 then
			shape:Flip()
		else
			shape:Touch()
		end
	end
	front(ring, if inside then 7 else 1)
	-- A line of light on the upper side of thick frames.
	if o.gloss and not w.far then
		local mid, hx = grown(outline, wide * 0.5), w.M.head.X
		local from, to = o.gloss[1] or 100, o.gloss[2] or 150
		local strip = {}
		for hand = 1, -1, -2 do
			local list = {}
			for _, one in mid do
				local a = math.deg(math.atan2(one[2], one[1] * hand)) % 360
				if a >= from and a <= to then
					table.insert(list, on(hand, one[1], one[2], lift + deep * 0.6))
				end
			end
			strip[hand] = list
		end
		w.Cut.split(ring, function(x: number, y: number, z: number): number
			local best, list, here = 1, strip[if x < hx then -1 else 1], V3(x, y, z)
			for i = 1, #list - 1 do
				local a, way = list[i], list[i + 1] - list[i]
				local t = math.clamp((here - a):Dot(way) / math.max(way:Dot(way), 1e-6), 0, 1)
				best = math.min(best, (here - a - way * t).Magnitude)
			end
			return wide * 0.24 - best
		end, o.glossy or w.Colour.mix(frame, 0xFFFFFF, 0.75))
	end
	-- Screws, painted: so many around each glass.
	if o.screws and not w.far then
		local spots, mid = {}, grown(outline, wide * 0.5)
		for hand = 1, -1, -2 do
			for i = 1, o.screws do
				local one = mid[math.floor((i - 0.5) / o.screws * n + 0.5) % n + 1]
				table.insert(spots, on(hand, one[1], one[2], lift + deep * 0.6))
			end
		end
		w.Cut.split(ring, function(x: number, y: number, z: number): number
			local best = 1
			for _, q in spots do
				best = math.min(best, (q.X - x) ^ 2 + (q.Y - y) ^ 2 + (q.Z - z) ^ 2)
			end
			return wide * 0.3 - math.sqrt(best)
		end, w.Colour.mix(frame, 0x4A2008, 0.65))
	end
	put("frame", ring)
	if o.glass then
		front(glass, 1)
		if type(o.glass) == "function" then
			for i, n in glass.f do
				glass.c[i] = o.glass(gu[n], gv[n])
			end
		else
			glass:Paint(o.glass)
		end
		-- Back from a place in space to one on the glass.
		local hx, right = w.M.head.X, across
		local function field(draw: any): any
			return function(x: number, y: number, z: number): number
				local px = math.abs(x - hx) + hx - middle.X
				local u = px * right.X + (z - middle.Z) * right.Z
				return draw(u, y - middle.Y, if x < hx then -1 else 1)
			end
		end
		if o.clear then
			if not w.far and o.glints then
				-- Clear glass shows only its glints: strips from edge to edge, leaning.
				local function inside(u: number, v: number): boolean
					local odd = false
					for i = 1, n do
						local a, b = outline[i], outline[i % n + 1]
						if
							(a[2] > v) ~= (b[2] > v)
							and u < a[1] + (b[1] - a[1]) * (v - a[2]) / (b[2] - a[2])
						then
							odd = not odd
						end
					end
					return odd
				end
				local light = w.Shape.new()
				local owner = light:Part("ball")
				for hand = 1, -1, -2 do
					for _, one in o.glints do
						local u0, half, lean = one[1], one[2], one[3] or 0.6
						local low, high = nil, nil
						for k = -40, 40 do
							local v = k * 0.0125
							if inside((u0 + v * lean) * hand * 1.12, v * 1.12) then
								low, high = low or v, v
							end
						end
						if low and high > low + 0.05 then
							local last
							for k = 0, 4 do
								local v = low + (high - low) * k / 4
								local thin = half * math.min(1, 0.35 + 1.3 * math.min(k, 4 - k))
								local u = (u0 + v * lean) * hand
								local p, q =
									on(hand, u - thin, v, lift + 0.045), on(hand, u + thin, v, lift + 0.045)
								local i = light:Vertex(p.X, p.Y, p.Z)
								light:Vertex(q.X, q.Y, q.Z)
								if last then
									if hand > 0 then
										light:Quad(last, i, i + 1, last + 1, 0xFFFFFF, -1, owner)
									else
										light:Quad(last, last + 1, i + 1, i, 0xFFFFFF, -1, owner)
									end
								end
								last = i
							end
						end
					end
				end
				if #light.f > 0 then
					front(light, 1)
					light:Paint(o.glint or 0xFFFFFF)
					put("glint", light, { line = false, far = false })
				end
			end
			if not w.far then
				put("glass", glass, { finish = "glass", line = false, far = false })
			end
		else
			for _, one in o.shapes or {} do
				w.Cut.split(glass, field(one.field), one.colour)
			end
			put("glass", glass, { line = false, finish = o.shine or o.finish or "matt" })
		end
	end
	local least, most = 9, -9
	for _, one in outer do
		least, most = math.min(least, one[1]), math.max(most, one[1])
	end
	local tube = Tube.make
	if o.bridge ~= false then
		local b = o.bridge or {}
		local v, rise = b.v or 0.06, b.rise or 0.04
		local from = on(1, (b.u or least) + 0.02, v, lift)
		local hill = Domino.on(w, 0, at[2] + v + rise, lift + 0.02)
		put("bridge", (tube(w, {
			path = { from, hill, V3(2 * w.M.head.X - from.X, from.Y, from.Z) },
			wide = b.wide or 0.05,
			flat = b.flat or 1,
			sides = 5,
			rings = 4,
			colour = b.colour or frame,
		})), { far = false })
	end
	if o.arms ~= false then
		local a = o.arms or {}
		local v = a.v or 0.05
		for hand = 1, -1, -2 do
			local path = { on(hand, most - 0.03, v, lift - deep * 0.2) }
			for _, turn in { 62, 80, 98 } do
				local height = at[2] + v + (turn - 62) / 36 * 0.06
				local rad = math.rad(turn * hand)
				local far = Band.head(w, turn * hand, height) + 0.06
				table.insert(path, w.M.head + V3(math.sin(rad) * far, height, -math.cos(rad) * far))
			end
			put("arm", (tube(w, {
				path = path,
				wide = a.wide or 0.045,
				flat = a.flat or 1,
				sides = 5,
				rings = 5,
				colour = a.colour or side,
				blunt = true,
			})), { far = false })
		end
	end
	return on, put
end

return Specs
