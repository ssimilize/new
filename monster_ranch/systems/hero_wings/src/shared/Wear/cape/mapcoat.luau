--!native
--# selene: allow(mixed_table)
--[[
	Map in the Lining: a captain without a ship. Her long coat hangs over her shoulders, nobody is in its sleeves, and the wind takes
	it for a sail: two broad points, a compass rose on the back with a paw where south should be. In the flight the middle stays
	on her back and both sides fill and rise beside her head, their lining to whoever flies behind her. He sees why she never lost
	her way: the lining is the map, islands, waves, a dotted path, and a red cross at the end of it.
	Places come from the shape sketch of the set (build/tailor/grandvoyage/SKETCH.md): x to her right and y up, both in studs, for
	everything that is printed.
]]
local Build = script.Parent.Parent.Parent.Build
local Cape = require(Build.Cape)
local Leaf = require(Build.Leaf)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)
local Wear = game:GetService("ReplicatedStorage").Systems.HeroWear.Build
local Lay = require(Wear.Lay)
local Stud = require(Wear.Stud)

local V = Vector3.new
local UP: Vector3 = Vector3.yAxis
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt
local sin, cos, rad = math.sin, math.cos, math.rad

local TOP, LONG = 3.08, 2.66
local NECK, BOW = { 0.5, 0.47, 126 }, { 0.58, 0.52 }
local WIDE, DEEP, ROUND = 1.86, 1.06, 63
-- The lower edge from her left to her right, u and v: two broad points, a high bow between them.
local EDGE = {
	{ -1, 0.75 },
	{ -0.93, 0.82 },
	{ -0.85, 0.915 },
	{ -0.77, 0.985 },
	{ -0.7, 1.0 },
	{ -0.6, 0.955 },
	{ -0.46, 0.88 },
	{ -0.31, 0.825 },
	{ -0.15, 0.797 },
	{ 0, 0.79 },
	{ 0.15, 0.797 },
	{ 0.31, 0.825 },
	{ 0.46, 0.88 },
	{ 0.6, 0.955 },
	{ 0.7, 1.0 },
	{ 0.77, 0.985 },
	{ 0.85, 0.915 },
	{ 0.93, 0.82 },
	{ 1, 0.75 },
}
-- The sail in the flight: degrees for each bone of a strand. The middle takes a tenth of it, the strands half-way to the edge all
-- of it, the edges two thirds: with the edges highest the sheet turns its outside to whoever flies behind her.
local FILL = { 80, 10, 0, -10 }
local ACROSS = 1.6 -- studs for one u: distances to the edge are measured with it

local function egg(x: number, y: number, cx: number, cy: number, rx: number, ry: number): number
	return (1 - sqrt(((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2)) * min(rx, ry)
end
local function strokes(w: any, list: { any }): (number, number) -> number
	local rows = {}
	for i, one in list do
		local path = {}
		for k, p in one[1] do
			path[k] = V(p[1], p[2], 0)
		end
		if one[3] then
			path = w.Lock.soft(path, 5)
		end
		local wide = {}
		for k = 1, #path do
			local s = (k - 1) / max(#path - 1, 1)
			wide[k] = if type(one[2]) == "table" then one[2][1] + (one[2][2] - one[2][1]) * s else one[2]
		end
		rows[i] = { path, wide, true }
	end
	local field = w.Cut.strokes(rows)
	return function(x, y)
		return field(x, y, 0)
	end
end

return {
	id = "mapcoat",
	slot = "cape",
	name = "Map in the Lining",
	set = "grandvoyage",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "glow", "hair", "tip" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local far = w.far
		local plum, paper, brass = c.main, c.second, c.metal
		local brown = Tint.seen(mix(mix(brass, 0x5A3218, 0.72), c.main, 0.12), paper, 0.34)
		local sea = Tint.seen(mix(mix(c.hair, c.tip or c.hair, 0.3), 0x1F9C8A, 0.45), paper, 0.24)
		local shore = mix(sea, paper, 0.55)
		local red = Tint.seen(mix(c.accent, 0xD0281E, 0.8), paper, 0.3)
		-- The print on the back is of the lining's paper; where coat and paper look alike, of brass.
		local print = if abs(Tint.bright(paper) - Tint.bright(plum)) > 0.3 then paper else brass
		local printShade = mix(print, plum, 0.38)
		if abs(Tint.bright(paper) - Tint.bright(plum)) <= 0.3 then
			printShade = mix(brass, w.ink, 0.35)
		end

		-- ── Where a place of the cloth lies, seen from behind ──
		local function flat(rule: any): any
			return function(u: number, v: number, _: number, down: number): number
				local a = rad(u * (NECK[3] + (ROUND - NECK[3]) * v))
				return rule((NECK[1] + (WIDE - NECK[1]) * v ^ BOW[1]) * sin(a), TOP - down)
			end
		end
		-- Few points from afar; the borders are measured from the same ones.
		local edges = EDGE
		if far then
			edges = {}
			for _, n in { 1, 3, 5, 7, 10, 13, 15, 17, 19 } do
				table.insert(edges, EDGE[n])
			end
		end
		local line = {}
		for n, p in edges do
			line[n] = { p[1] * ACROSS, p[2] * LONG }
		end
		table.insert(line, { ACROSS, -1 })
		table.insert(line, { -ACROSS, -1 })
		local cloth = w.Cut.poly(line)
		local function edge(u: number, v: number): number
			return cloth(u * ACROSS, v * LONG)
		end

		-- ── The compass rose on the back ──
		local RY, R = 1.96, 0.58
		local function kite(turn: number, long: number, s: number, half: number): any
			local size = sqrt(s * s + (long - s) ^ 2)
			local k, z = cos(turn), sin(turn)
			return function(x: number, y: number): number
				local p, q = x * k + (y - RY) * z, (y - RY) * k - x * z
				-- Into the quarter of the nearest point; half = -1: only its shaded side.
				if abs(p) < abs(q) then
					p, q = q, -p
				end
				if p < 0 then
					p, q = -p, -q
				end
				local inside = (long * s - (p * s + abs(q) * (long - s))) / size
				return if half < 0 then min(inside, -q) else inside
			end
		end
		local ring = 0.375
		local paint: { any } = {
			{
				function(u, v)
					return min(0.06 - edge(u, v), v * LONG - 0.2)
				end,
				brass,
				"outer",
				far = true,
			},
			{
				flat(function(x, y)
					return 0.021 - abs(sqrt(x * x + (y - RY) ^ 2) - ring)
				end),
				print,
				"outer",
				far = true,
			},
			{ flat(kite(math.pi / 4, 0.36, 0.11, 1)), print, "outer", far = true },
			{ flat(kite(math.pi / 4, 0.36, 0.11, -1)), printShade, "outer" },
			-- A line of coat round the long points, so that they lie on top.
			{
				flat(function(x, y)
					return kite(0, R + 0.06, 0.135, 1)(x, y)
				end),
				plum,
				"outer",
			},
			{ flat(kite(0, R, 0.11, 1)), print, "outer", far = true },
			{ flat(kite(0, R, 0.11, -1)), printShade, "outer", far = true },
			-- South is a paw.
			{
				flat(function(x, y)
					local py = RY - R - 0.135
					return max(
						egg(x, y, 0, py - 0.018, 0.06, 0.048),
						egg(abs(x), y, 0.067, py + 0.036, 0.022, 0.028),
						egg(abs(x), y, 0.025, py + 0.066, 0.022, 0.029)
					)
				end),
				print,
				"outer",
			},
			-- Above, where it ends under the collar, both sides are coat.
			{
				function(_, v)
					return 0.32 - v * LONG
				end,
				plum,
				"inner",
				far = true,
			},
			-- The line along the brass; the brass goes round the edge to the lining.
			{
				function(u, v)
					return min(0.0085 - abs(edge(u, v) - 0.06), v * LONG - 0.2)
				end,
				w.ink,
				"outer",
			},
			{
				function(u, v)
					return min((if far then 0.085 else 0.05) - edge(u, v), v * LONG - 0.2)
				end,
				brass,
			},
		}

		-- ── The map ──
		local CROSS = { -1.16, 1.16 }
		local way = {}
		for i, p in
			{
				{ 1.3, 2.02 },
				{ 1.2, 1.76 },
				{ 0.9, 1.56 },
				{ 0.72, 1.26 },
				{ 0.42, 1.2 },
				{ 0.12, 1.46 },
				{ -0.28, 1.52 },
				{ -0.56, 1.24 },
				{ -0.8, 1.2 },
				{ -0.92, 1.18 },
			}
		do
			way[i] = V(p[1], p[2], 0)
		end
		local curve = w.Lock.soft(way, 8)
		local dashes = {}
		local places = w.Lock.along(curve, 45)
		for i = 1, 44, 2 do
			table.insert(
				dashes,
				{ { { places[i].X, places[i].Y }, { places[i + 1].X, places[i + 1].Y } }, 0.0235 }
			)
		end
		local path = strokes(w, dashes)
		local k, bold = if far then 0.17 else 0.145, if far then 0.062 else 0.05
		local cross = strokes(w, {
			{ { { CROSS[1] - k, CROSS[2] - k }, { CROSS[1] + k, CROSS[2] + k } }, bold },
			{ { { CROSS[1] - k, CROSS[2] + k * 1.05 }, { CROSS[1] + k, CROSS[2] - k * 0.95 } }, bold },
		})
		-- Five islands; the third is a cat asleep.
		local function islands(x: number, y: number): number
			local best = max(
				egg(x, y, 1.15, 1.29, 0.22, 0.105),
				egg(x, y, 1.02, 1.25, 0.16, 0.085),
				egg(x, y, 1.05, 0.74, 0.13, 0.075),
				egg(x, y, -1.2, 1.84, 0.12, 0.085),
				egg(x, y, 0.1, 1.14, 0.19, 0.08)
			)
			-- Her back, her head with two ears, the tail around it.
			local cx, cy = -1.0, 0.72
			best = max(
				best,
				egg(x, y, cx + 0.02, cy, 0.2, 0.11),
				egg(x, y, cx - 0.12, cy + 0.0, 0.095, 0.08),
				min(y - cy - 0.04, cy + 0.135 - y - abs(abs(x - cx + 0.12) - 0.05) * 1.4)
			)
			return best
		end
		local face = strokes(w, {
			{ { { -1.165, 0.715 }, { -1.15, 0.7 }, { -1.135, 0.715 } }, 0.007 },
			{ { { -1.105, 0.715 }, { -1.09, 0.7 }, { -1.075, 0.715 } }, 0.007 },
			{ { { -0.88, 0.665 }, { -0.96, 0.645 }, { -1.02, 0.665 } }, 0.007, true },
		})
		local palm = strokes(w, {
			{ { { 1.12, 1.31 }, { 1.13, 1.4 }, { 1.16, 1.49 } }, { 0.017, 0.012 }, true },
		})
		local leaves = strokes(w, {
			{ { { 1.16, 1.5 }, { 1.23, 1.53 }, { 1.29, 1.48 } }, { 0.028, 0.004 }, true },
			{ { { 1.16, 1.5 }, { 1.09, 1.54 }, { 1.03, 1.49 } }, { 0.028, 0.004 }, true },
			{ { { 1.16, 1.5 }, { 1.2, 1.58 }, { 1.26, 1.6 } }, { 0.024, 0.004 }, true },
			{ { { 1.16, 1.5 }, { 1.12, 1.59 }, { 1.06, 1.61 } }, { 0.024, 0.004 }, true },
		})
		local function wave(x0: number, y0: number, s: number): any
			local list = {}
			for i = 0, 6 do
				list[i + 1] = { x0 + (i - 3) * 0.035 * s, y0 + (if i % 2 == 0 then 0 else 0.03 * s) }
			end
			return { list, 0.0095, true }
		end
		local waves = strokes(w, {
			wave(0.8, 1.02, 1.1),
			wave(-0.62, 0.98, 1),
			wave(-1.02, 1.56, 1),
			wave(0.98, 1.98, 0.9),
			wave(0.5, 1.62, 1),
		})
		local HX, HY = -0.1, 1.95
		local star = w.Cut.poly(w.Cut.star(0.22, 0.32, 4))
		local map: { any } = {
			{
				function(u, v)
					return min(0.011 - abs(edge(u, v) - 0.058), v * LONG - 0.2)
				end,
				brown,
				"inner",
			},
			{
				flat(function(x, y)
					return islands(x, y) + 0.032
				end),
				shore,
				"inner",
			},
			{ flat(islands), sea, "inner", far = true },
			{ flat(waves), mix(sea, paper, 0.25), "inner" },
			{ flat(face), brown, "inner" },
			{ flat(palm), brown, "inner" },
			{ flat(leaves), mix(sea, w.ink, 0.25), "inner" },
			{
				flat(function(x, y)
					return max(star(x - HX, y - HY), 0.012 - abs(sqrt((x - HX) ^ 2 + (y - HY) ^ 2) - 0.13))
				end),
				Tint.seen(brass, paper, 0.2),
				"inner",
			},
			{ flat(path), brown, "inner" },
			{ flat(cross), red, "inner", far = true },
		}
		if far then
			-- From there the path is a line, and the cross a little larger.
			local all = strokes(
				w,
				{ { { { 1.2, 1.76 }, { 0.9, 1.56 }, { 0.72, 1.26 }, { 0.42, 1.2 } }, 0.02, true } }
			)
			table.insert(map, { flat(all), brown, "inner", far = true })
		end
		for _, one in map do
			table.insert(paint, one)
		end
		if far then
			local list = {}
			for _, one in paint do
				if one.far then
					table.insert(list, one)
				end
			end
			paint = list
		end

		-- ── What lies on her shoulders goes with them, half: with a raised arm the coat goes up, not the arm through it ──
		local soft, INDEX = w.Bind.soft, w.Figure.INDEX
		local function worn(bind: any, most: number): any
			return function(x: number, y: number, z: number, out: { number }): number
				local share = most * soft(0.36, 0.7, abs(x)) * soft(2.5, 2.84, y)
				local count = bind(x, y, z, out)
				if share <= 0 then
					return count
				end
				for i = 1, count do
					out[i * 2] *= 1 - share
				end
				out[count * 2 + 1], out[count * 2 + 2] =
					INDEX[(if x > 0 then "right" else "left") .. "shoulder"], share
				return count + 1
			end
		end
		-- What the wind of the flight adds to a strand at u: every beat is a gust that fills it once more. In a dive it lies back.
		-- (The sides rise backwards more than to the side: only so whoever flies behind her sees their lining.)
		local function fill(i: number, s: any, u: number): CFrame
			local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * s.flat
			local gust = w.Move.beat(s.phase - i * 0.7) * s.beat / 24 * (1 - dive) * (if i == 1 then 5 else 6)
			local much = 0.1 + 0.9 * soft(0.05, 0.45, abs(u)) - 0.35 * soft(0.5, 1, abs(u))
			local turn = rad(u * 88 * (0.2 + 0.7 * dive))
			local side = -(UP:Cross(V(sin(turn), 0, cos(turn)))).Unit
			return CFrame.fromAxisAngle(side, rad(s.flat * much * (FILL[i] * (1 - 0.72 * dive) + gust)))
		end
		local plain: { any } = {} -- how each strand moves without it
		local strands = if far then 3 else 5
		-- The cloth is that of Cape; its last touch is ours: the binding, the shade of the sheets, few pieces from afar.
		local view: any = setmetatable({
			far = false,
			Chain = function(_, options: any): any
				local n = #plain + 1
				local u = (n - 1) / (strands - 1) * 2 - 1
				local move = options.move
				plain[n] = move
				options.move = function(i: number, s: any): CFrame
					return move(i, s) * fill(i, s, u)
				end
				return w:Chain(options)
			end,
			Put = function(_, shape: any, options: any): any
				options.bind = worn(options.bind, 0.6)
				if options.tones then
					options.tones.tint = Lay.tone
				end
				options.line = if far then 0.017 else 0.03
				options.thin = if far then false else 0.7
				return w:Put(shape, options)
			end,
		}, { __index = w, __newindex = w })
		local _, place = Cape.put(view, {
			long = LONG,
			top = TOP,
			neck = NECK,
			bow = BOW,
			wide = WIDE,
			deep = DEEP,
			round = ROUND,
			folds = 3,
			fold = 0.085,
			edge = edges,
			steps = 1,
			cells = { 0, if far then { 0, 0.07, 0.35, 0.68, 1 } else { 0, 0.03, 0.085, 0.2, 0.42, 0.7, 1 } },
			thick = if far then 0.08 else 0.036,
			strands = strands,
			outer = plum,
			inner = paper,
			paint = paint,
			fly = { lift = 4, curl = 1, spread = 14, ripple = 4 },
		})

		-- ── The collar: stands up behind her neck, its corners fall outwards, its ends lie on the shoulders in front ──
		local function both(list: { Vector3 }): { Vector3 }
			local out = table.clone(list)
			for i = #list - 1, 1, -1 do
				table.insert(out, V(-list[i].X, list[i].Y, list[i].Z))
			end
			return out
		end
		local base = both({
			V(0.54, 2.74, -0.49),
			V(0.56, 2.9, -0.44),
			V(0.53, 3.04, -0.22),
			V(0.49, 3.1, 0.02),
			V(0.33, 3.08, 0.29),
			V(0, 3.06, 0.42),
		})
		local rim = both({
			V(0.72, 2.77, -0.47),
			V(0.87, 3.0, -0.43),
			V(0.92, 3.21, -0.27),
			V(0.76, 3.31, 0.06),
			V(0.52, 3.35, 0.43),
			V(0, 3.35, 0.6),
		})
		local high = Leaf.edge(rim)
		local collar = Leaf.make({
			at = Leaf.between(Leaf.edge(base), high, function(_, v)
				return V(0, 0.03 * sin(v * math.pi), 0)
			end),
			cells = if far then { 8, 1 } else { 14, 2 },
			thick = 0.024,
			colour = plum,
			crisp = 60,
		})
		local top = {}
		for i = 0, 24 do
			top[i + 1] = high(i / 24)
		end
		local wide = {}
		for i = 1, 25 do
			wide[i] = 0.055
		end
		local border = w.Cut.strokes({ { top, wide, true } })
		w.Cut.split(collar, border, brass)
		if not far then
			w.Cut.split(collar, function(x, y, z)
				return 0.009 - abs(border(x, y, z))
			end, w.ink)
		end
		local waist = w.Bind.bone(INDEX.waist)
		w:Put(collar, {
			name = "collar",
			far = true,
			bind = worn(waist, 0.5),
			thin = false,
			line = if far then 0.018 else 0.032,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					-- Inside, under her head.
					if a and k and a * x + k * (z + 0.05) < 0 then
						return 0.2
					end
					return max(3.06 - y - 0.4 * abs(x), -x - 0.6)
				end,
			},
		})

		-- ── Two empty sleeves: they hang on the coat and do what it does, a moment later ──
		local AT = 0.64
		local SHARES = { 0.05, 0.3, 0.52, 0.74 }
		local pair: any = { pair = true }
		local a = rad(AT * (NECK[3] + (ROUND - NECK[3]) * 0.4))
		local out = V(sin(a), 0, cos(a))
		local points = {}
		for i, v in SHARES do
			points[i] = place(AT, v, 0.04 + 0.1 * min(v * 2, 1))
		end
		for _, side in { 1, -1 } do
			local mine = {}
			for i, p in points do
				mine[i] = V(p.X * side, p.Y, p.Z)
			end
			local host = plain[if far then (if side > 0 then 3 else 1) else (if side > 0 then 4 else 2)]
			local axis = -(UP:Cross(V(out.X * side, 0, out.Z))).Unit
			local Move = w.Move
			pair[side] = w:Chain({
				name = if side > 0 then "sleeveright" else "sleeveleft",
				kind = "own",
				above = "waist",
				points = mine,
				move = function(i: number, s: any): CFrame
					local flying = s.flat
					local late = i * 0.9 + 0.8
					local goal = math.clamp(-s.jolt.Y * 0.1 + s.jolt.Z * 0.05, 0, 16)
						+ math.clamp(s.speed / 14, 0, 1) * (1 - flying) * 5
					local up = Move.spring(s.own, 100 + i, goal, 7 - i, 0.2, s.dt)
					local flap = Move.beat(s.phase - late) * s.beat / 24 * (3 + 4 * i) * flying
					local flutter = sin(s.time * 13 - late * 1.7 + side) * (1 + 1.4 * i) * flying
					local calm = sin(s.time * 1.3 - late + side) * 1.2 * (1 - flying)
					local rise = max(up + flap + flutter + calm + 4 * flying, if i == 1 then 0 else -5)
					return host(i, s) * CFrame.fromAxisAngle(axis, rad(rise)) * fill(i, s, AT * side)
				end,
			})
		end
		local CUFF = 0.8
		local sleeve = Sweep.make({
			path = {
				place(AT, 0.045, 0.02),
				place(AT, 0.17, 0.11),
				place(AT, 0.36, 0.15),
				place(AT, 0.64, 0.17),
			},
			-- (Flat: nobody is in it.)
			wide = { 0.12, 0.175, 0.19, 0.185, 0.175, 0.205, 0.21 },
			deep = { 0.07, 0.07, 0.05, 0.045, 0.045, 0.06, 0.055 },
			out = out,
			sides = if far then 5 else 9,
			rings = if far then 4 else 8,
			ends = { 0.4, 0 },
			colour = plum,
			place = true,
		})
		w.Cut.split(sleeve, function(_, _, _, _, _, _, p)
			return (p - CUFF) * 1.55 + (if far then 0.05 else 0)
		end, paper)
		if not far then
			w.Cut.split(sleeve, function(_, _, _, _, _, _, p)
				return 0.016 - abs(p - CUFF) * 1.55
			end, w.ink)
			-- Below, the two sides of the cuff lie on each other.
			w.Cut.split(sleeve, function(_, _, _, _, b, _, p)
				return if p < 0.995 or not b or b > -0.6 then -0.1 else 0.1
			end, mix(Lay.tone(paper), w.ink, 0.35))
			-- A crease, and three buttons of brass on the cuff.
			w.Cut.split(sleeve, function(_, _, _, _, _, _, p, q, h)
				if h < 0 or p > CUFF - 0.02 then
					return -0.1
				end
				local t = math.clamp((p - 0.3) / 0.45, -0.1, 1.1)
				return 0.011 * 4 * t * (1 - t) - abs(q - 0.25 + 0.3 * t) * 0.17
			end, w.ink)
			local function button(r: number): any
				return function(_: number, _: number, _: number, _, _, _, p, q, h)
					if h < 0 then
						return -0.1
					end
					local best = -0.1
					for i = -1, 1 do
						local dx, dy = (q - i * 0.5) * 0.24, (p - 0.905) * 1.55
						best = max(best, r - sqrt(dx * dx + dy * dy))
					end
					return best
				end
			end
			w.Cut.split(sleeve, button(0.054), w.ink)
			w.Cut.split(sleeve, button(0.038), Tint.seen(brass, paper, 0.2))
		end
		w:Put(sleeve, {
			name = "sleeve",
			pair = true,
			far = true,
			bind = pair,
			thin = false,
			line = if far then 0.017 else 0.03,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- The side away from the light and what the cuff throws.
					local d = V(x, 0, z) - V(place(AT, math.clamp((TOP - y) / LONG, 0, 1), 0.14).X, 0, 0)
					return -d.X - 0.075
				end,
			},
		})

		-- ── Two buttons of shell and a short chain of brass hold it in front ──
		if not far then
			local shell = mix(paper, 0xFFFFFF, 0.5)
			local P = V(0.615, 2.82, -0.49)
			local clasp = worn(waist, 0.3)
			local function hold(x: number, _: number, _: number, to: { number }): number
				return clasp(P.X * math.sign(x), P.Y, P.Z, to)
			end
			local list = {}
			for _, side in { 1, -1 } do
				table.insert(
					list,
					{ at = V(P.X * side, P.Y, P.Z), out = V(0.35 * side, 0.15, -1), r = 0.066, high = 0.04 }
				)
			end
			w:Put(Stud.make(w, list, { colour = mix(shell, c.accent, 0.28), light = shell, sides = 7 }), {
				name = "clasp",
				bind = hold,
				line = 0.028,
				tones = false,
				thin = false,
			})
			local links = Sweep.make({
				path = {
					V(P.X, P.Y, P.Z - 0.01),
					V(0.32, 2.7, -0.585),
					V(0, 2.655, -0.56),
					V(-0.32, 2.7, -0.585),
					V(-P.X, P.Y, P.Z - 0.01),
				},
				wide = 0.018,
				sides = 4,
				rings = 11,
				ends = { 0, 0 },
				colour = brass,
				place = true,
			})
			w.Cut.split(links, function(_, _, _, _, _, _, p)
				local s = p * 14
				return (0.17 - abs(s - math.floor(s) - 0.5)) * 0.07
			end, mix(brass, w.ink, 0.6))
			w:Put(links, { name = "chain", bind = waist, line = 0.02, tones = false, thin = false })
		end
	end,
}
