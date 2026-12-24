--!native
--[[
	Fan: smooth hair in one piece whose lower edge is cut into points, as one draws a fringe: every point is a lock that
	swells, lies a little over its neighbour and runs up to one parting. Clean areas, one line in every cut, one wedge of
	shade: no streaks. For fringes, bobs, the nape, a cape of hair. (Shell: smooth hair without points.)

		Fan.put(w, hair, {
			name = "fringe"
			part = { turn, height }      where all locks come together (default 0, 88: the crown, out of sight)
			close = 0.2                  how much earlier than there they lean together;  sweep = 0: degrees they swing out on
			                             their way, for hair combed to one side
			cuts = { { turn, height }, ... }      n + 1 of them, turn growing: where two locks part. The outer two are the ends
			tips = { { turn, height, lean?, bend? }, ... }      n: the point of each lock; lean: degrees it swings
			                             to one side at its end; bend above 1: hollow sides, a slim point; below 1: a full one
			gap = turn                   the ring of light parts there;  stroke = true: a brush stroke on every lock instead of it
			lift = 0.13, puff = 0.06     studs above the skin; how much every lock swells
			hug = 0.5                    how thick its edge is: 1 = 0.65 of the lift (hair on hair), less = it hugs the skin
			step = 0.05                  how far one lies over the next
			fade = 10                    degrees at both ends in which it slips under the others (0: it does not)
			top = part's height          where it ends, degrees up; it slips under there
			rows = 6, across = 5         rows, columns a lock; a crown gets eight rows, for a round outline, unless round = false
			colour = 0x | fn(q, p) -> 0x      q: 0..n, the lock and how far across it; p: 0 at the points .. 1 at the parting
			shade = 0x | fn(before)      dark = 0.34 (the share of a lock that lies in the shade)
			line = 0x                    lines = 0: no strands (Flow) on the locks
			shine = 0x                   shineAt = 0.6: the ring of light (Flow.ring), so high: 0 = the ears, 1 = the crown
			throw = 0.07                 studs of shade it throws on the forehead; false = none
			rim = 0.028                  studs: the dark line along its edge, where it lies on skin or on other hair
			crown = true                 closed at the parting (for the back; a fringe slips under there)
			fall = 1                     below the ears it hangs straight down, so wide (times the head) instead of following the neck
			lining = true                its inside is seen too: for hair that hangs free
			swing = { from, many, ... } (Hem)      its edge comes after her in the wind; a fringe does so by itself; true = like a fringe, false = never
			bind, ink, dip = { colour, high, teeth }      ends dipped into another colour, `high` studs up
		}) -> line(turn) -> height
]]

local Flow = require(script.Parent.Flow)
local Hem = require(script.Parent.Hem)
local Shell = require(script.Parent.Shell)

local Fan = {}

local rad, sin, cos, abs, sqrt, max, min, floor =
	math.rad, math.sin, math.cos, math.abs, math.sqrt, math.max, math.min, math.floor
local soft = Shell.soft
local EDGE = 0.07 -- studs: how round the edge is

function Fan.put(w: any, hair: any, o: any): any
	local near, HEAD = w.Head.near, w.M.head
	local cuts, tips = o.cuts, o.tips
	local n = #tips
	local part = o.part or { 0, 88 }
	local close, sweep = o.close or 0.2, o.sweep or 0
	local top = rad(o.top or part[2])
	local lift, puff, step = o.lift or 0.13, o.puff or 0.06, o.step or 0.05
	local first, last = cuts[1][1], cuts[n + 1][1]
	local whole = last - first >= 359.9
	local fade = if whole then 0 else o.fade or 10
	local far = w.far
	local hug = o.hug or (if part[1] == 0 then 0.5 else 1)
	local rows, across = o.rows or 6, o.across or 5
	if far then
		rows, across = 3, 2
	elseif o.crown and o.round ~= false then
		-- No corner in the outline: a step of ten degrees up the head at the most.
		rows = max(rows, floor(part[2] / 10))
	end

	-- The columns: { q, turn, height, lean }. Two at every cut, one on each lock.
	local columns = {}
	local function edge(j: number, v: number): (number, number)
		local a, tip, b = cuts[j], tips[j], cuts[j + 1]
		local middle = (tip[1] - a[1]) / (b[1] - a[1])
		local turn = a[1] + (b[1] - a[1]) * v
		local t = if v < middle then v / middle else (1 - v) / (1 - middle)
		local from = if v < middle then a[2] else b[2]
		return turn, from + (tip[2] - from) * max(t, 0) ^ (tip[4] or 1.25)
	end
	for j = 1, n do
		local a, tip, b = cuts[j], tips[j], cuts[j + 1]
		local middle = (tip[1] - a[1]) / (b[1] - a[1])
		local left = max(1, floor(across * middle + 0.5))
		local right = max(1, across - left)
		for i = 0, left + right do
			local v = if i <= left then middle * i / left else middle + (1 - middle) * (i - left) / right
			local turn, high = edge(j, v)
			local t = if v < middle then v / middle else (1 - v) / (1 - middle)
			table.insert(columns, { j - 1 + v, turn, high, (tip[3] or 0) * t * t, v })
		end
	end

	local function reach(x: number, y: number, z: number): number
		local r = 1.6
		for _ = 1, 24 do
			local d = near(x * r, y * r, z * r)
			if abs(d) < 0.002 then
				break
			end
			r = max(r - d * 0.9, 0.2)
		end
		return r
	end

	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local pp, qq, hh = {}, {}, {}
	local curve = if far then 1 else 2
	local many = 0
	local starts = {}
	local widths = {} -- studs a lock is wide at its cut
	for j = 1, n do
		widths[j] = rad(cuts[j + 1][1] - cuts[j][1]) * 1.12
	end
	local tall = 0
	for i, column in columns do
		local q, turn0, high, lean, v = column[1], column[2], column[3], column[4], column[5]
		-- Where the skin is at that height.
		local s0, k0, flat = sin(rad(turn0)), cos(rad(turn0)), 1.6
		for _ = 1, 24 do
			flat = max(flat - near(s0 * flat, high, -k0 * flat) * 0.9, 0.05)
		end
		local wall = 0
		if o.fall then
			wall = 1.6
			for _ = 1, 24 do
				wall = max(wall - near(s0 * wall, -0.1, -k0 * wall) * 0.9, 0.05)
			end
			wall *= o.fall
			if high < 0 then
				flat = max(flat, wall)
			end
		end
		column[7] = wall
		local skin0 = sqrt(high * high + flat * flat)
		local start = math.atan2(high, flat)
		tall = max(tall, (top - start) * skin0)
		column[6] = (top - start) * skin0
		local held = if fade > 0 then soft(min(turn0 - first, last - turn0) / fade + 0.12) else 1
		local index = 0
		local function at(el: number, share: number, p: number)
			local u = math.clamp((el - start) / max(top - start, 0.01), 0, 1)
			-- The locks lean together towards the parting.
			local lean_ = lean * (1 - soft(u * 2.4)) + sweep * sin(math.pi * u ^ 0.8)
			local turn = part[1] + (turn0 - part[1]) * (1 - close * u ^ 1.5) + lean_
			local s, k = sin(rad(turn)), cos(rad(turn))
			local x, y, z = s * cos(el), sin(el), -k * cos(el)
			local skin = reach(x, y, z)
			if y < 0 and wall > 0 then
				skin = max(skin, wall / cos(el))
			end
			local bulge = puff
				* max(sin(math.pi * v), 0) ^ 0.7
				* (0.55 + 0.45 * soft(u * 5))
				* (1 - soft((u - 0.25) / 0.6))
			local over = step * (v - 0.35) * max(1 - 1.7 * u, 0)
			local out = lift * (0.72 + 0.28 * sin(math.pi * min(1, u * 1.5 + 0.1))) + bulge + over
			-- A crown is as high at its ends as in its middle, so that the lid meets it.
			local on = if o.crown then held + (1 - held) * soft((u - 0.55) / 0.3) else held
			local r = skin + out * share * on - 0.04 * (1 - on) + Shell.DOME * max(y, 0) ^ 2
			local id = shape:Vertex(HEAD.X + x * r, HEAD.Y + y * r, HEAD.Z + z * r)
			pp[id], qq[id], hh[id] = p, q, if share > 0.3 then 1 else 0
			index += 1
			if index == 1 then
				starts[i] = id
			end
		end
		-- Along the round edge p runs from below 0 up to 0: so far from the rim, for the line painted there.
		local thin = EDGE / skin0
		local share = EDGE / column[6]
		at(start, -0.3, -share)
		for c = 1, curve do
			local a = c / curve * math.pi / 2
			at(start + thin * (1 - cos(a)), (0.25 + 0.4 * sin(a)) * hug, -share * cos(a))
		end
		for r = 1, rows do
			local t = (r / rows) ^ 0.92
			local el = start + thin + (top - start - thin) * t
			at(
				el,
				if r == rows and not o.crown
					then -0.2
					else 0.65 * hug + (1 - 0.65 * hug) * soft(t * (2.4 + 1.6 * hug)),
				t
			)
		end
		many = index
	end
	shape.p, shape.q, shape.h, shape.long = pp, qq, hh, tall

	local colour = o.colour or hair.base or w.colours.hair
	local shade = o.shade or function(before)
		return w.Cut.shade(before, 0.85)
	end
	local line = o.line or hair.line
	local dark, lines = o.dark or 0.34, o.lines or 1
	local function paint(q: number, p: number): any
		return if type(colour) == "function" then colour(q, p) else colour
	end
	local function under(before: any): any
		return if type(shade) == "function" then shade(before) else shade
	end
	-- How wide a lock is at p, in studs.
	local function wide(q: number, p: number): number
		p = math.clamp(p, 0, 1) -- a pixel at the rim may lie a little outside
		return widths[math.clamp(floor(q) + 1, 1, n)] * max(cos(rad(80 * p)), 0.05) * (1 - close * p ^ 1.5)
	end
	-- The wedge of shade on the side that looks away from the light, broad below, gone at the parting.
	local function wedge(q: number, p: number): number
		local j = floor(q)
		local v = q - j
		local much = dark * (1 - p / 0.86) * (0.72 + 0.28 * sin(j * 2.4 + 1))
			+ 0.08 * sin(math.pi * min(1, p * 2.6))
		return min((much - v), 0.86 - p) * wide(q, p)
	end
	-- How far from the edge a place is, in studs, straight across it.
	local FINE = 24
	local edgeAt, leans = {}, {}
	if not far then
		local c = 1
		for i = 0, n * FINE do
			local q = i / FINE
			while c < #columns - 1 and columns[c + 1][1] < q do
				c += 1
			end
			local a, b = columns[c], columns[c + 1]
			local t = math.clamp((q - a[1]) / max(b[1] - a[1], 1e-6), 0, 1)
			local j = min(floor(q), n - 1)
			local v = q - j
			local _, h0 = edge(j + 1, max(v - 0.03, 0))
			local _, h1 = edge(j + 1, min(v + 0.03, 1))
			local slope = abs(h1 - h0) / max((min(v + 0.03, 1) - max(v - 0.03, 0)) * widths[j + 1], 1e-6)
			edgeAt[i], leans[i] = a[6] + (b[6] - a[6]) * t, 1 / sqrt(1 + slope * slope)
		end
	end
	local painted = not far
	local count = #columns
	for i = 1, if whole then count else count - 1 do
		local j = i % count + 1
		local a, b = starts[i], starts[j]
		local qa, qb = columns[i][1], columns[j][1]
		if qb < qa then
			qb = qa
		end
		for r = 0, many - 2 do
			local q, p = (qa + qb) / 2, (pp[a + r] + pp[a + r + 1]) / 2
			local tone = paint(q, p)
			if not painted and wedge(q, p) > 0 then
				tone = under(tone)
			end
			shape:Quad(a + r, a + r + 1, b + r + 1, b + r, tone, -1, owner)
		end
	end
	if o.crown and part[2] > 80 then
		-- The crown goes on over the parting and dives under what comes from the other side: no gap opens there, and the
		-- outline on top of the head runs through.
		local function lid(turn: number, el: number, less: number): number
			local x, y, z = sin(rad(turn)) * cos(rad(el)), sin(rad(el)), -cos(rad(turn)) * cos(rad(el))
			local r = reach(x, y, z) + lift * 0.72 + Shell.DOME * y * y - less
			local id = shape:Vertex(HEAD.X + x * r, HEAD.Y + y * r, HEAD.Z + z * r)
			pp[id], qq[id], hh[id] = 1, 0.5, 1
			return id
		end
		local from = part[1] + (last - part[1]) * (1 - close)
		local to = part[1] + 360 + (first - part[1]) * (1 - close)
		local sides, tone = if far then 3 else 6, paint(0.5, 1)
		local steps = if far then { { 74, 0.05 } } else { { 79, 0 }, { 69, 0.05 }, { 58, 0.24 } }
		local rowsOf = {}
		for k, one in steps do
			local own = {}
			for i = 0, sides do
				own[i + 1] = lid(from + (to - from) * i / sides, one[1], one[2])
			end
			rowsOf[k] = own
		end
		local middle = lid(0, 90, 0)
		for i = 1, count - 1 do -- the last two degrees up to the whorl
			shape:Triangle(middle, starts[i + 1] + many - 1, starts[i] + many - 1, tone, -1, owner)
		end
		for i = 1, sides do
			shape:Triangle(middle, rowsOf[1][i + 1], rowsOf[1][i], tone, -1, owner)
			for k = 2, #steps do
				local up, down = rowsOf[k - 1], rowsOf[k]
				shape:Quad(down[i], up[i], up[i + 1], down[i + 1], tone, -1, owner)
			end
		end
	end
	shape:Touch()

	if painted then
		shape.rules = shape.rules or {}
		local add = function(field, inside)
			table.insert(shape.rules, { field = field, inside = inside })
		end
		if type(colour) == "function" then
			add(function()
				return 1
			end, function(_, _, _, _, _, _, _, p, q)
				return colour(q, p)
			end)
		end
		if o.dip then
			local high, teeth = o.dip[2], o.dip[3] or 0.16
			add(function(_, _, _, _, _, _, p, q)
				local v = q - floor(q)
				local saw = abs((v * 2 + floor(q) * 0.3) % 1 * 2 - 1)
				return (high - p * tall + teeth * (saw - 0.5)) * 0.8
			end, o.dip[1])
		end
		if o.shine and not o.stroke then
			local band, heart = Flow.ring(w, { at = 24 + 46 * (o.shineAt or 0.6), part = o.gap })
			local glint = o.shine
			add(band, function(_, _, _, _, _, _, before)
				return w.Colour.mix(before, glint, 0.5)
			end)
			add(heart, glint)
		elseif o.shine then
			local at = o.shineAt or 0.55
			add(function(_, _, _, _, _, _, p, q)
				local j = floor(q)
				local v = q - j
				local middle = at + 0.05 * sin(j * 2.1)
				local long = (0.13 + 0.05 * sin(j * 3.3)) * tall
				local x, y = (v - 0.56) * wide(q, p), (p - middle) * tall
				local s = 1 - (y / long) ^ 2
				return if s <= 0
					then -abs(abs(y) - long) - 0.001
					else 0.2 * wide(q, p) * s - abs(x + y * 0.12)
			end, o.shine)
		end
		add(function(_, _, _, _, _, _, p, q)
			return wedge(q, p)
		end, function(_, _, _, _, _, _, before)
			return under(before)
		end)
		if line then
			-- The cut goes on as a line that runs out on its way up.
			add(function(_, _, _, _, _, _, p, q)
				local j = floor(q + 0.5)
				if (j <= 0 or j >= n) and not whole then
					return -0.2
				end
				local long = 0.5 + 0.16 * sin(j * 5.1)
				return if p > long
					then -(p - long) * tall - 0.001
					else 0.024 * (1 - p / long) ^ 0.7 - abs(q - j) * wide(q, p)
			end, line)
			if lines > 0 then
				-- Every lock has its own strands (Flow).
				local rowsOf = {}
				for j = 1, n do
					rowsOf[j] =
						Flow.set(j * 3.1 + count, if widths[j] < 0.24 then 0 else Flow.many(widths[j]))
				end
				local function strands(field: any): any
					return function(_, _, _, _, _, _, p, q)
						local j = math.clamp(floor(q) + 1, 1, n)
						return field(rowsOf[j], (q - j + 1) * 2 - 1, p, wide(q, p) / 2, tall)
					end
				end
				add(strands(Flow.slips), function(_, _, _, _, _, _, before)
					return w.Colour.mix(before, under(before), 0.6)
				end)
				add(strands(Flow.threads), function(_, _, _, _, _, _, before)
					return w.Colour.mix(before, o.shine or w.Cut.lit(before, 0), 0.3)
				end)
				add(strands(Flow.lines), function(_, _, _, _, _, _, before)
					return w.Colour.mix(before, line, 0.6)
				end)
			end
		end
	end

	local function low(turn: number): number
		for j = 1, n do
			if turn <= cuts[j + 1][1] or j == n then
				local v = math.clamp((turn - cuts[j][1]) / (cuts[j + 1][1] - cuts[j][1]), 0, 1)
				local _, high = edge(j, v)
				return high
			end
		end
		return cuts[1][2]
	end
	-- A fringe gives a little by itself; the rest when the style says so.
	local bind = o.bind
	local swings = o.swing
	if swings == nil then
		swings = abs(part[1]) < 90 and not o.crown
	end
	if swings and not bind then
		local swing = if swings == true then {} else table.clone(swings)
		swing[1], swing[2], swing.low = first, last, swing.low or low
		if swings == true then
			swing.from, swing.many, swing.most = 0.66, math.clamp(floor((last - first) / 42), 2, 4), 34
			swing.stiff, swing.wind, swing.heavy = 0.68, 0.55, 0.2
		end
		swing.out = swing.out or lift
		bind = Hem.new(w, swing)
	end

	local rim = if o.rim == nil then 0.028 else o.rim
	if painted and rim then
		table.insert(shape.rules, {
			field = function(_, _, _, _, _, _, p, q)
				local at = math.clamp(q * FINE, 0, n * FINE)
				local low = floor(at)
				local high, t = min(low + 1, n * FINE), at - low
				local long = edgeAt[low] + (edgeAt[high] - edgeAt[low]) * t
				return rim - (EDGE + p * long) * (leans[low] + (leans[high] - leans[low]) * t)
			end,
			inside = function(_, _, _, _, _, _, before, p)
				return if p < -EDGE / tall * 0.55 then under(under(before)) else w.ink
			end,
		})
	end
	w:Put(shape, {
		name = o.name or "fringe",
		finish = o.finish or hair.finish,
		bind = bind or "neck",
		home = "neck",
		line = o.ink,
		thin = false, -- the kit's saving would take the points
		tones = false,
	})
	if o.lining and not far then
		local inner = w.Shape.new()
		local part2 = inner:Part("ball")
		local base = under(under(paint(0.5, 0.3)))
		local rowsOf = {}
		for i, column in columns do
			local s, k, high = sin(rad(column[2])), cos(rad(column[2])), column[3]
			local own = {}
			for r = 0, 2 do
				local y = high + 0.03 + (max(high + 0.2, -0.1) - high) * r / 2
				local flat = 1.6
				for _ = 1, 24 do
					flat = max(flat - near(s * flat, y, -k * flat) * 0.9, 0.05)
				end
				flat = max(flat, column[7]) + lift * 0.3
				own[r + 1] = inner:Vertex(HEAD.X + s * flat, HEAD.Y + y, HEAD.Z - k * flat)
			end
			rowsOf[i] = own
		end
		for i = 1, if whole then count else count - 1 do
			local a, b = rowsOf[i], rowsOf[i % count + 1]
			for r = 1, 2 do
				inner:Quad(a[r], b[r], b[r + 1], a[r + 1], base, -1, part2)
			end
		end
		inner:Touch()
		w:Put(inner, {
			name = "lining",
			finish = o.finish or hair.finish,
			bind = bind or "neck",
			home = "neck",
			line = false,
			tones = false,
		})
	end
	if o.throw ~= false then
		Shell.shadow(w, low, o.throw or 0.07)
	end
	return low
end

return Fan
