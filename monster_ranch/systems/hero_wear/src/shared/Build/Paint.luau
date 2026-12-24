--!native
--!optimize 2
--[[
	Paint: laid on thick with a brush, and not dry. It is told by strokes: round where the brush was set down, single bristles where it
	was lifted, both edges pushed up; by one colour that runs over the next with a hard wet light at its end; and by the linen with
	pencil lines on it where nobody has painted yet.

		Paint.cloth(w, { uv = fn(x, y, z) -> u, v, colour = fn(u, v) -> colour | nil (linen), wide = 0.19, long = 0.5, turn = 0, seed = 0 }) -> over
		        a surface laid of strokes. u, v in studs on it; a stroke runs along v (upwards), at most a quarter radian aslant. The whole
		        stroke takes the colour of its middle: so the border of two colours is ragged without more work
		Paint.wet(w, over?, { { field, shine, colour } }) -> over      what runs on top of it (field, shine of Wet.run)
		Paint.linen(w, { lines = { { { u, v }, ... } }, uv, hatch = fn(x, y, z) -> above 0 in the shade }) -> over      not painted yet
		Paint.number(n, u, v, high) -> lines   a figure from 1 to 9 as a pencil writes it, for `lines`: painting by numbers. It says "not
		        finished yet" in every language
		Paint.on(w, shape, over)               the last word on every point of a shape
		Paint.stroke(w, { path, up = Vector3 | fn(s) -> Vector3, wide, thick = 0.05, colours = { from first to last }, many = 5, ragged = 0.3,
		                  rows = 7, seed, cup = 0 }) -> Shape      one fat stroke that stands in the air; looks to `up`. cup: its edges bend that way
		Paint.drop(w, at, long, r, colour) -> Shape      hangs from `at`
		Paint.shine(w, shape, colour, turn?)   a round thing of paint (a dab, a drop): its wet light and its shade
		Paint.mix(w, a, b, t) -> colour        two paints: never grey
		Paint.tone(colour) -> colour           the shade of paint: deeper and cooler. For tones.tint
		Paint.coat(w) -> fn(u, v) -> colour    the three colours of her coat by height: sunflower poured over coral over ultramarine
]]
local Colour = require(game:GetService("ReplicatedStorage").Packages.Shape).Colour
type Any = any
type Over = (number, number, number, number, number, number, number) -> number
local V = Vector3.new
local floor, abs, sqrt, sin, cos, min, max, clamp, noise =
	math.floor, math.abs, math.sqrt, math.sin, math.cos, math.min, math.max, math.clamp, math.noise

local Paint = {}

local function hash(a: number, b: number, c: number): number
	local n = sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453
	return n - floor(n)
end

local function parts(c: number): (number, number, number)
	return c // 65536 % 256, c // 256 % 256, c % 256
end
local function whole(r: number, g: number, b: number): number
	return clamp(floor(r + 0.5), 0, 255) * 65536
		+ clamp(floor(g + 0.5), 0, 255) * 256
		+ clamp(floor(b + 0.5), 0, 255)
end
-- Colour drawn away from its own grey, or nearer to it.
local function vivid(c: number, much: number): number
	local r, g, b = parts(c)
	local grey = 0.3 * r + 0.59 * g + 0.11 * b
	return whole(grey + (r - grey) * much, grey + (g - grey) * much, grey + (b - grey) * much)
end

function Paint.mix(_: Any, a: number, b: number, t: number): number
	return vivid(Colour.mix(a, b, t), 1 + 2.4 * t * (1 - t))
end

local tones: { [number]: number } = {}
function Paint.tone(colour: number): number
	local out = tones[colour]
	if not out then
		local r, g, b = parts(colour)
		-- Deeper, and a little of the evening in it: never grey, never brown.
		out = vivid(whole(r * 0.72, g * 0.62, b * 0.82 + 14), 1.12)
		tones[colour] = out
	end
	return out
end

-- The hairs of one stroke: where it was dragged thin a dark line, where it lies thick a light one.
local HAIRS = 7
local function hair(colour: number, across: number, along: number, seed: number): number
	local place = (across * 0.5 + 0.5) * HAIRS
	local i = floor(place)
	local t = abs(place - i - 0.5)
	local h = hash(i, seed, 3)
	if across > 0.8 then
		return Colour.mix(colour, 0xFFFFFF, 0.24)
	elseif across < -0.8 then
		return Paint.tone(colour)
	elseif h < 0.3 and t < 0.2 and along > -0.7 + h then
		return Colour.mix(colour, Paint.tone(colour), 0.62)
	elseif h > 0.8 and t < 0.24 and along < 0.75 then
		return Colour.mix(colour, 0xFFFFFF, 0.2)
	end
	return colour
end
-- Where it ends: above 0 there is paint. along -1 = set down, 1 = lifted.
local function ends(across: number, along: number, seed: number): boolean
	if along < 0 then
		return along * along + across * across * across * across < 1
	end
	return along < 0.62 + 0.38 * hash(floor((across * 0.5 + 0.5) * HAIRS), seed, 9)
end

function Paint.cloth(w: Any, o: Any): Over
	local wide, long, seed, uv, colour = o.wide or 0.19, o.long or 0.5, o.seed or 0, o.uv, o.colour
	local far = w.far
	if far then
		wide, long = wide * 1.7, long * 1.4
	end
	local W, L = wide * 0.84, long * 0.62
	local a, b = wide * 0.62, long * 0.56 -- half as large as one stroke
	local turn = o.turn or 0
	local warm = 0xFFE9B0
	local cells: { [number]: any } = {}
	local function cell(i: number, j: number): any
		local key = i * 4096 + j
		local s = cells[key]
		if s == nil then
			local h, k = hash(i, j, seed + 1), hash(i, j, seed + 2)
			local u, v = (i + 0.5 + (h - 0.5) * 0.6) * W, (j + 0.5 * (i % 2) + 0.5 + (k - 0.5) * 0.6) * L
			local own = colour(u, v)
			if own then
				local q = hash(i, j, seed + 4)
				own = if q < 0.22
					then Colour.mix(own, warm, 0.24)
					elseif q > 0.8 then Colour.mix(own, Paint.tone(own), 0.42)
					elseif q > 0.66 then vivid(own, 1.25)
					else own
				local angle = turn + (hash(i, j, seed + 5) - 0.5) * 0.42
				s = { u, v, sin(angle), cos(angle), hash(i, j, seed + 6), own, i * 31 + j * 17 }
			else
				s = false
			end
			cells[key] = s
		end
		return s
	end
	return function(x: number, y: number, z: number, _: number, _: number, _: number, old: number): number
		local u, v = uv(x, y, z)
		local i0, j0 = floor(u / W), floor(v / L)
		local best, high, over, along = nil, -1, 0, 0
		for i = i0 - 1, i0 + 1 do
			for j = j0 - 2, j0 + 1 do
				local s = cell(i, j)
				if s and s[5] > high then
					local du, dv = u - s[1], v - s[2]
					local p, q = (du * s[4] - dv * s[3]) / a, -(du * s[3] + dv * s[4]) / b
					if p > -1 and p < 1 and q > -1 and q < 1 and ends(p, q, s[7]) then
						best, high, over, along = s, s[5], p, q
					end
				end
			end
		end
		if best then
			return if far then best[6] else hair(best[6], over, along, best[7])
		end
		-- (Between the strokes one sees what lay there before: the same, dry and thin.)
		local under = colour(u, v)
		return if under then Colour.mix(under, Paint.tone(under), 0.5) else old
	end
end

function Paint.coat(w: Any): (number, number) -> number
	local c = w.colours
	local HIGH, LOW = 2.68, 2.24 -- where sunflower ends and coral, where coral and blue
	return function(u: number, v: number): number
		local a = HIGH + 0.1 * noise(u * 2.1, 3, 5)
		local b = LOW + 0.12 * noise(u * 1.9, 8, 1)
		if v > a + 0.07 then
			return c.second
		elseif v > a - 0.07 then
			return Paint.mix(w, c.second, c.accent, 0.5)
		elseif v > b + 0.08 then
			return c.accent
		elseif v > b - 0.1 then
			return Paint.mix(w, c.accent, c.main, 0.55)
		end
		return c.main
	end
end

function Paint.wet(w: Any, over: Over?, list: { Any }): Over
	local far = w.far
	local deep = {}
	for i, one in list do
		deep[i] = Paint.tone(one[3])
	end
	return function(x, y, z, a, b, c, old)
		for i = 1, #list do
			local one = list[i]
			local d = one[1](x, y, z)
			if d > 0 then
				if far then
					return one[3]
				elseif one[2] and one[2](x, y, z) > 0 then
					return 0xFFFFFF
				end
				-- Its own shade lies along the lower left edge.
				return if d < 0.011 or one[1](x - 0.018, y - 0.022, z) < 0.006 then deep[i] else one[3]
			end
			-- And it throws one on what lies under it.
			if not far and one[1](x + 0.012, y + 0.03, z) > 0 then
				old = Paint.tone(if over then over(x, y, z, a, b, c, old) else old)
				return old
			end
		end
		return if over then over(x, y, z, a, b, c, old) else old
	end
end

function Paint.linen(w: Any, o: Any): Over
	local linen = w.colours.glow
	local lead = Colour.mix(linen, w.ink, 0.58)
	local thin = Colour.mix(linen, w.ink, 0.3)
	local uv, lines, hatch = o.uv, {}, o.hatch
	for _, one in o.lines or {} do
		for i = 1, #one - 1 do
			local a, b = one[i], one[i + 1]
			local dx, dy = b[1] - a[1], b[2] - a[2]
			table.insert(lines, { a[1], a[2], dx, dy, max(dx * dx + dy * dy, 1e-9), one.thin })
		end
	end
	return function(x, y, z)
		if w.far then
			return linen
		end
		local u, v = uv(x, y, z)
		-- (By hand: no line is straight, and each was drawn twice.)
		local pu, pv = u + 0.012 * noise(v * 5, 1, 2), v + 0.012 * noise(u * 5, 7, 3)
		local qu, qv = u + 0.03 * noise(v * 3, 4, 9), v + 0.03 * noise(u * 3, 5, 6)
		local best, second = 9, 9
		for _, s in lines do
			local t = clamp(((pu - s[1]) * s[3] + (pv - s[2]) * s[4]) / s[5], 0, 1)
			best = min(best, (pu - s[1] - s[3] * t) ^ 2 + (pv - s[2] - s[4] * t) ^ 2)
			t = clamp(((qu - s[1]) * s[3] + (qv - s[2]) * s[4]) / s[5], 0, 1)
			second = min(second, (qu - s[1] - s[3] * t) ^ 2 + (qv - s[2] - s[4] * t) ^ 2)
		end
		if best < 0.00018 then
			return lead
		elseif second < 0.00007 then
			return thin
		end
		if hatch then
			local h = hatch(x, y, z)
			if h > 0 then
				local d = (u * 0.8 + v * 0.6) / 0.062
				local k = floor(d)
				-- Every line of the hatching ends somewhere else.
				if d - k < 0.3 and h > 0.05 * hash(k, 3, 1) then
					return thin
				end
			end
		end
		return linen
	end
end

-- Figures one unit high.
local FIGURES: { { { { number } } } } = {
	{ { { 0.05, 0.72 }, { 0.27, 1 }, { 0.27, 0 } } },
	{
		{
			{ 0.02, 0.74 },
			{ 0.14, 0.97 },
			{ 0.36, 0.98 },
			{ 0.47, 0.76 },
			{ 0.38, 0.5 },
			{ 0, 0.02 },
			{ 0.52, 0.03 },
		},
	},
	{
		{
			{ 0.02, 0.9 },
			{ 0.26, 1 },
			{ 0.44, 0.8 },
			{ 0.17, 0.55 },
			{ 0.47, 0.32 },
			{ 0.3, 0.02 },
			{ 0, 0.08 },
		},
	},
	{ { { 0.37, 0 }, { 0.37, 1 }, { 0, 0.34 }, { 0.54, 0.34 } } },
	{
		{
			{ 0.45, 1 },
			{ 0.07, 1 },
			{ 0.04, 0.56 },
			{ 0.32, 0.6 },
			{ 0.48, 0.34 },
			{ 0.3, 0.02 },
			{ 0, 0.06 },
		},
	},
	{
		{
			{ 0.4, 1 },
			{ 0.1, 0.62 },
			{ 0.02, 0.26 },
			{ 0.22, 0 },
			{ 0.46, 0.2 },
			{ 0.32, 0.46 },
			{ 0.06, 0.36 },
		},
	},
	{ { { 0, 1 }, { 0.48, 1 }, { 0.16, 0 } } },
	{
		{
			{ 0.25, 0.54 },
			{ 0.05, 0.78 },
			{ 0.25, 1 },
			{ 0.44, 0.78 },
			{ 0.04, 0.24 },
			{ 0.25, 0 },
			{ 0.47, 0.24 },
			{ 0.25, 0.54 },
		},
	},
	{
		{
			{ 0.44, 0.66 },
			{ 0.18, 0.56 },
			{ 0.04, 0.8 },
			{ 0.26, 1 },
			{ 0.45, 0.8 },
			{ 0.36, 0.3 },
			{ 0.16, 0 },
		},
	},
}
function Paint.number(n: number, u: number, v: number, high: number): { { { number } } }
	local out = {}
	for i, one in FIGURES[n] do
		out[i] = {}
		for k, p in one do
			out[i][k] = { u + p[1] * high, v + p[2] * high }
		end
	end
	return out
end

function Paint.on(w: Any, shape: Any, over: Over)
	w.Cut.split(shape, function()
		return 1
	end, over)
end

local SKY = V(0.5, 0.7, -0.52).Unit
local GROUND = V(-0.55, -0.62, -0.5).Unit
function Paint.shine(w: Any, shape: Any, colour: number, turn: CFrame?)
	if w.far then
		return
	end
	local sky = if turn then turn:VectorToObjectSpace(SKY) else SKY
	local ground = if turn then turn:VectorToObjectSpace(GROUND) else GROUND
	local cut = w.Cut
	cut.split(shape, function(_, _, _, a, b, c)
		return (a * ground.X + b * ground.Y + c * ground.Z - 0.25) * 0.3
	end, Paint.tone(colour))
	cut.split(shape, function(_, _, _, a, b, c)
		return (a * sky.X + b * sky.Y + c * sky.Z - 0.925) * 0.3
	end, 0xFFFFFF)
end

function Paint.drop(w: Any, at: Vector3, long: number, r: number, colour: number): Any
	local rows = {}
	for i, one in
		{
			{ -long, 0.02 },
			{ -long + r * 0.1, 0.55 },
			{ -long + r * 0.45, 0.94 },
			{ -long + r * 0.95, 1 },
			{ -long + r * 1.6, 0.74 },
			{ -long + r * 2.3, 0.46 },
			{ min(-(long - r * 2.1) * 0.4, -r * 0.2), 0.42 },
			{ 0.03, 0.85 },
		}
	do
		rows[i] = { at.Y + one[1], r * one[2], nil, nil, at.X, at.Z }
	end
	rows = if w.far
		then { rows[1], rows[4], rows[7], rows[8] }
		else { rows[1], rows[3], rows[4], rows[6], rows[7], rows[8] }
	local shape = w.Loft.make(
		rows,
		{ sides = if w.far then 4 else 7, crisp = 180, colour = colour, bottom = false, top = false }
	)
	Paint.shine(w, shape, colour)
	return shape
end

function Paint.stroke(w: Any, o: Any): Any
	local far = w.far
	local many, rows = if far then 2 else o.many or 5, if far then 3 else o.rows or 7
	local thick, seed, ragged, cup = o.thick or 0.05, o.seed or 1, o.ragged or 0.3, o.cup or 0
	local soft = if #o.path > 2 then w.Lock.soft(o.path, 6) else o.path
	local N = 12
	local line = w.Lock.along(soft, N + 1)
	local way, side, up, half = {}, {}, {}, {}
	for i = 1, N + 1 do
		local s = (i - 1) / N
		way[i] = (line[min(i + 1, N + 1)] - line[max(i - 1, 1)]).Unit
		local u = if type(o.up) == "function" then o.up(s) else o.up
		side[i] = way[i]:Cross(u).Unit
		up[i] = side[i]:Cross(way[i])
		half[i] = w.Lock.pick(o.wide, s) / 2
	end
	local function at(s: number, across: number, high: number): Vector3
		local k = clamp(s, 0, 1) * N
		local i = min(floor(k), N - 1)
		local t = k - i
		local h = half[i + 1] + (half[i + 2] - half[i + 1]) * t
		-- Round where it was set down.
		local round = min(1, 0.36 + sqrt(min(s / 0.12, 1)) * 0.64)
		local p = line[i + 1]:Lerp(line[i + 2], t)
		return p
			+ side[i + 1]:Lerp(side[i + 2], t) * (across * h * round)
			+ up[i + 1]:Lerp(up[i + 2], t) * (high + cup * h * across * across)
	end
	-- As thick in the middle as it says, more where it was pushed aside.
	local function high(s: number, across: number): number
		return thick * (0.62 + 0.38 * across * across) * min(1, 0.5 + s * 5) * (1 - 0.35 * s)
	end
	local shape = w.Shape.new()
	local colour = o.colours[1]
	local last = 1 - ragged
	local front, behind = shape:Part("lathe"), shape:Part("lathe")
	local A, B = {}, {}
	for r = 0, rows do
		A[r], B[r] = {}, {}
		local s = last * r / rows
		for i = 0, many do
			local across = i / many * 2 - 1
			local p, q = at(s, across, high(s, across)), at(s, across, -high(s, across) * 0.7)
			A[r][i], B[r][i] = shape:Vertex(p.X, p.Y, p.Z), shape:Vertex(q.X, q.Y, q.Z)
		end
	end
	local function quad(a: number, b: number, c: number, d: number, owner: number)
		shape:Quad(a, b, c, d, colour, 0.35, owner)
	end
	for r = 0, rows - 1 do
		for i = 0, many - 1 do
			quad(A[r][i], A[r][i + 1], A[r + 1][i + 1], A[r + 1][i], front)
			quad(B[r][i + 1], B[r][i], B[r + 1][i], B[r + 1][i + 1], behind)
		end
		quad(B[r][0], A[r][0], A[r + 1][0], B[r + 1][0], front)
		quad(A[r][many], B[r][many], B[r + 1][many], A[r + 1][many], front)
	end
	for i = 0, many - 1 do
		quad(B[0][i], B[0][i + 1], A[0][i + 1], A[0][i], front)
		-- One bundle of bristles: it goes on alone, thinner, and stops where it wants.
		local stop = if far
			then 1 - 0.3 * ragged * (i % 2)
			else last + ragged * (0.35 + 0.65 * hash(i, seed, 7))
		local a, b = i / many * 2 - 1, (i + 1) / many * 2 - 1
		local m, e = (a + b) / 2, (b - a) / 2 * 0.52
		local h = high(stop, m) * 0.6
		local tip = {}
		for k, one in { { m - e, h }, { m + e, h }, { m + e, -h * 0.7 }, { m - e, -h * 0.7 } } do
			local p = at(stop, one[1], one[2])
			tip[k] = shape:Vertex(p.X, p.Y, p.Z)
		end
		local a1, a2, b1, b2 = A[rows][i], A[rows][i + 1], B[rows][i], B[rows][i + 1]
		quad(a1, a2, tip[2], tip[1], front)
		quad(b2, b1, tip[4], tip[3], behind)
		quad(b1, a1, tip[1], tip[4], front)
		quad(a2, b2, tip[3], tip[2], front)
		quad(tip[1], tip[2], tip[3], tip[4], front)
	end
	-- ── What the brush has left in it ──
	local list = o.colours
	local px, py, pz, sx, sy, sz, wx, wy, wz = {}, {}, {}, {}, {}, {}, {}, {}, {}
	for i = 1, N do
		px[i], py[i], pz[i] = line[i].X, line[i].Y, line[i].Z
		sx[i], sy[i], sz[i] = side[i].X, side[i].Y, side[i].Z
		local d = line[i + 1] - line[i]
		wx[i], wy[i], wz[i] = d.X, d.Y, d.Z
	end
	local step = (wx[1] ^ 2 + wy[1] ^ 2 + wz[1] ^ 2)
	Paint.on(w, shape, function(x, y, z)
		local near, best, t = 9e9, 1, 0
		for i = 1, N do
			local dx, dy, dz = x - px[i], y - py[i], z - pz[i]
			local k = clamp((dx * wx[i] + dy * wy[i] + dz * wz[i]) / step, 0, 1)
			local d = (dx - wx[i] * k) ^ 2 + (dy - wy[i] * k) ^ 2 + (dz - wz[i] * k) ^ 2
			if d < near then
				near, best, t = d, i, k
			end
		end
		local s = (best - 1 + t) / N
		local across = ((x - px[best]) * sx[best] + (y - py[best]) * sy[best] + (z - pz[best]) * sz[best])
			/ max(half[best], 1e-3)
		-- Which colour: one runs out, the next one is under it, bristle by bristle.
		local bristle = floor((across * 0.5 + 0.5) * HAIRS)
		local k = clamp(s + 0.24 * (hash(bristle, seed, 5) - 0.5), 0, 0.999) * #list
		local i = floor(k)
		local own = list[i + 1]
		if far then
			return own
		end
		if i + 2 <= #list and k - i > 0.8 then
			own = Paint.mix(w, own, list[i + 2], 0.45)
		end
		return hair(own, clamp(across, -1, 1), s * 2 - 1, seed)
	end)
	return shape
end

return Paint
