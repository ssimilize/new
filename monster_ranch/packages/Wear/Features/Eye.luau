--!native
--!optimize 2
--[[
	Eye: paints one eye of a row of Features/Eyes in one look.

		Eye.paint(b, c, row, look, side, kind, before?)     side: -1 = left as seen, 1 = right; kind: open, shut, arcs, spiral;
		                                                    before(e): paints on the lid before the eye comes (make-up)
	e = { cu, cv, put, upper, lower, lid, side, look, shut } and, once the ball is there, { iu, iv, ru, rv, white, ring }.
	c.layers = { iris, pupil, shade, lights, top }: brushes that take these parts instead of b, for eyes that move (Gaze). Each is
	told which mask is the ball (.ball); .eye gets e. e.still: the brush for what never moves, also then.
	A style paints the iris: function(b, c, e). whole = true: it paints everything between the lids, also closed.
]]
local Brush = require(script.Parent.Parent.Brush)
local Cut = require(script.Parent.Parent.Cut)
local Shape = require(script.Parent.Parent.Parent.Shape)
local Pupils = require(script.Parent.Pupils)
local Shapes = require(script.Parent.Shapes)

type Any = any

local Eye = {}
local mix = Shape.Colour.mix
local smooth, oval, star = Brush.smooth, Brush.oval, Brush.star
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi

local LAYERS = { "iris", "pupil", "shade", "lights", "top" }

-- What of the eye can be seen through: the ball, or the glass of a screen.
local function window(e: Any, mask: Any)
	for _, name in if e.layers then LAYERS else {} do
		e.layers[name].ball = mask
	end
	e.window = mask
end

-- ─── The iris ───────────────────────────────────────────────────────────────────────

local function rays(b: Any, c: Any, e: Any)
	local iu, iv, ru, rv = e.iu, e.iv, e.ru, e.rv
	b:Fill(
		oval(iu, iv - rv * 0.5, ru * 0.62, rv * 0.34),
		mix(c.eye2, 0xFFFFFF, 0.35),
		{ inside = e.white, alpha = 0.55 }
	)
	for i = -3, 3 do
		local a = rad(-90 + i * 24)
		local p, q = cos(a), sin(a)
		b:Stroke(
			{ { iu + p * ru * 0.62, iv + q * rv * 0.62 }, { iu + p * ru * 0.82, iv + q * rv * 0.82 } },
			{ 0.008, 0.016 },
			mix(c.eye2, 0xFFFFFF, 0.6),
			{ inside = e.white, alpha = 0.9 }
		)
	end
end

local function plain(b: Any, c: Any, e: Any)
	local iu, iv, ru, rv = e.iu, e.iv, e.ru, e.rv
	local within = { inside = e.white }
	local power = e.look.power
	local deep = if power then mix(c.glow, 0x2A3BFF, 0.35) else mix(c.eye, 0x3B0E55, 0.72)
	-- The rim, then the colours from dark above to light below.
	b:Fill(
		oval(iu, iv, ru, rv),
		if power then mix(c.glow, 0x1B2A8F, 0.6) else mix(c.eye, 0x2A0B3F, 0.82),
		within
	)
	b:Fill(oval(iu, iv, ru - 0.02, rv - 0.02), {
		colours = { deep, if power then c.glow else c.eye, if power then 0xFFFFFF else c.eye2 },
		from = iv + rv * 0.85,
		to = iv - rv * 0.8,
	}, within)
	if not power then
		rays(b, c, e)
	end
end

local STYLES: { [string]: Any } = {}

STYLES.crystal = {
	paint = function(b: Any, c: Any, e: Any)
		local iu, iv, ru, rv = e.iu, e.iv, e.ru, e.rv
		local within = { inside = e.white }
		local pale = mix(c.eye, 0xFFFFFF, 0.42)
		b:Fill(oval(iu, iv, ru, rv), mix(c.eye, 0x3A2A8C, 0.6), within)
		b:Fill(oval(iu, iv, ru - 0.018, rv - 0.018), {
			colours = { mix(c.eye, 0x5B46C8, 0.4), pale, 0xF4FBFF },
			from = iv + rv * 0.8,
			to = iv - rv * 0.85,
		}, within)
		local inner = { inside = e.ring, alpha = 0.5 }
		-- Cut like a stone: every second facet lighter, from the middle out.
		for i = 0, 4 do
			local a, z = rad(i * 72 + 8), rad(i * 72 + 44)
			b:Fill({
				iu,
				iv,
				iu + cos(a) * ru * 1.2,
				iv + sin(a) * rv * 1.2,
				iu + cos(z) * ru * 1.2,
				iv + sin(z) * rv * 1.2,
			}, mix(c.eye2, 0xFFFFFF, 0.72), inner)
		end
		b:Fill(Shapes.glint(iu + ru * 0.3, iv - rv * 0.62, ru * 0.26), 0xFFFFFF, { inside = e.ring })
	end,
}

STYLES.gold = {
	paint = function(b: Any, c: Any, e: Any)
		local iu, iv, ru, rv = e.iu, e.iv, e.ru, e.rv
		local within = { inside = e.white }
		b:Fill(oval(iu, iv, ru, rv), mix(c.eye, 0x2A0B1F, 0.7), within)
		b:Fill(oval(iu, iv, ru - 0.018, rv - 0.018), {
			colours = { mix(c.eye, 0x4A1A20, 0.3), c.eye, c.eye2 },
			from = iv + rv * 0.8,
			to = iv - rv * 0.7,
		}, within)
	end,
}

STYLES.galaxy = {
	fill = function(c: Any): any
		return { mix(c.eye, 0x0C0830, 0.86), mix(c.eye, 0x2A1A78, 0.72), mix(c.eye, 0x8A46C8, 0.55) }
	end,
	small = true,
	paint = function(b: Any, c: Any, e: Any)
		local iu, iv, ru, rv = e.iu, e.iv, e.ru, e.rv
		local s = e.side
		local within = { inside = e.white }
		local arm = mix(c.eye2, 0xFF7AD0, 0.4)
		b:Glow(iu, iv - 0.02, ru * 1.05, rv * 0.62, arm, 0.7, within)
		-- A milky way seen from the side, tilted alike in both eyes.
		local turn = rad(24)
		local function at(a: number, far: number): Any
			local x, y = cos(a) * far * ru * 1.02, sin(a) * far * rv * 0.4
			return { iu + x * cos(turn) - y * sin(turn), iv - 0.02 + x * sin(turn) + y * cos(turn) }
		end
		for k = 0, 1 do
			local points, widths = {}, {}
			for i = 0, 12 do
				local t = i / 12
				points[i + 1] = at(k * pi + t * 3.9, 0.14 + 0.82 * t)
				widths[i + 1] = 0.052 * (1 - t) + 0.006
			end
			b:Stroke(points, widths, mix(arm, 0xFFFFFF, 0.42), within)
		end
		b:Fill(oval(iu, iv - 0.02, ru * 0.24, rv * 0.13, 24), 0xFFF8E6, within)
		for i, p in
			{
				{ -0.5, 0.5, 0.05 },
				{ 0.46, 0.44, 0.034 },
				{ 0.62, -0.34, 0.028 },
				{ -0.62, -0.42, 0.034 },
				{ 0.06, 0.66, 0.022 },
				{ -0.16, -0.66, 0.026 },
			}
		do
			b:Fill(
				Shapes.glint(iu + p[1] * ru, iv + p[2] * rv, p[3] * (if i % 2 == 0 and s > 0 then 1.3 else 1)),
				0xFFFFFF,
				within
			)
		end
	end,
	pupil = false,
}

STYLES.dragon = {
	fill = function(c: Any): any
		return { mix(c.eye, 0x5A1408, 0.42), c.eye, c.eye2 }
	end,
	small = true,
	paint = function(b: Any, c: Any, e: Any)
		local iu, iv, ru, rv = e.iu, e.iv, e.ru, e.rv
		for i = 0, 15 do
			local a = rad(i * 22.5 + 6)
			local p, q = cos(a), sin(a)
			local far = if i % 2 == 0 then 1.15 else 0.92
			b:Stroke(
				{ { iu + p * ru * 0.52, iv + q * rv * 0.52 }, { iu + p * ru * far, iv + q * rv * far } },
				{ 0.026, 0 },
				if i % 2 == 0 then mix(c.eye2, 0xFFFFFF, 0.45) else mix(c.eye, 0x7A1E08, 0.35),
				{ inside = e.white, alpha = 0.75 }
			)
		end
	end,
}

STYLES.blank = {
	fill = function(c: Any): any
		return { mix(c.glow, 0xFFFFFF, 0.45), 0xFFFFFF, mix(c.glow, 0xFFFFFF, 0.72) }
	end,
	edge = function(c: Any): number
		return c.glow
	end,
	halo = true,
	pupil = false,
	lights = false,
	paint = function() end,
}

-- Closed lids and spirals of eyes that are no eyes.
local function thread(b: Any, points: { Any }, colour: number, wide: number)
	local widths = table.create(#points, wide)
	b:Stroke(points, widths, colour)
end

STYLES.bead = {
	whole = true,
	paint = function(b: Any, c: Any, e: Any)
		local dark = if e.look.power then c.glow else mix(c.lash, 0x000000, 0.2)
		if e.look.power then
			e.still:Glow(e.iu, e.iv, 0.24, 0.26, c.glow, 0.8)
		end
		e.still:Fill(oval(e.iu, e.iv, e.ru, e.rv), dark, { inside = e.white })
		b:Fill(
			oval(e.iu, e.iv - e.rv * 0.5, e.ru * 0.62, e.rv * 0.3),
			mix(c.eye, dark, 0.35),
			{ inside = e.white, alpha = 0.7 }
		)
		b:Fill(
			oval(e.iu - e.ru * 0.3, e.iv + e.rv * 0.36, e.ru * 0.34, e.rv * 0.3),
			0xFFFFFF,
			{ inside = e.white }
		)
		b:Fill(
			oval(e.iu + e.ru * 0.36, e.iv - e.rv * 0.3, e.ru * 0.15, e.rv * 0.13),
			0xFFFFFF,
			{ inside = e.white }
		)
	end,
}

STYLES.button = {
	whole = true,
	closed = function(b: Any, c: Any, e: Any, up: boolean)
		-- Sewn shut: a thread and three stitches across it.
		local points = {}
		for i = 0, 8 do
			local t = i / 4 - 1
			points[i + 1] =
				e.put({ 0.2 * t, (if up then 0.07 else -0.09) + (if up then -0.13 else 0.07) * t * t })
		end
		thread(b, points, c.lash, 0.034)
		for i = 2, 8, 2 do
			local p = points[i]
			b:Stroke({ { p[1] - 0.012, p[2] + 0.05 }, { p[1] + 0.012, p[2] - 0.05 } }, 0.024, c.lash)
		end
	end,
	paint = function(b: Any, c: Any, e: Any)
		local iu, iv, ru, rv = e.iu, e.iv, e.ru, e.rv
		local main = if e.look.power then c.glow else c.eye
		local within = { inside = e.white }
		local still = e.still
		if e.look.power then
			still:Glow(iu, iv, ru * 1.6, rv * 1.6, c.glow, 0.7)
		end
		still:Fill(oval(iu, iv, ru, rv), mix(main, 0x140A2A, 0.72), within)
		still:Fill(oval(iu, iv + 0.004, ru - 0.022, rv - 0.022), {
			colours = { mix(main, 0xFFFFFF, 0.3), main, mix(main, 0x1A0E3A, 0.2) },
			from = iv + rv,
			to = iv - rv,
		}, within)
		still:Fill(Shapes.ring(iu, iv, ru * 0.68, rv * 0.68, 0.02), mix(main, 0x140A2A, 0.42), within)
		if e.kind == "spiral" then
			b:Fill(Shapes.spiral(iu, iv, ru * 0.6, rv * 0.6, 2.2, 0.026), 0xFFFFFF, within)
			return
		end
		if c.pupils then
			return
		end
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				b:Fill(
					oval(iu + x * ru * 0.24, iv + y * rv * 0.24, 0.03, 0.03),
					mix(main, 0x140A2A, 0.8),
					within
				)
			end
		end
		for x = -1, 1, 2 do
			b:Stroke(
				{ { iu + x * ru * 0.24, iv + rv * 0.26 }, { iu + x * ru * 0.24, iv - rv * 0.26 } },
				0.022,
				0xFFF6E0,
				within
			)
		end
		b:Fill(
			oval(iu - ru * 0.5, iv + rv * 0.56, ru * 0.2, rv * 0.11, 40),
			0xFFFFFF,
			{ inside = e.white, alpha = 0.85 }
		)
	end,
}

STYLES.screen = {
	whole = true,
	frame = function(b: Any, c: Any, e: Any): Any
		local u, v = e.cu, e.cv
		b:Fill(oval(u, v, 0.262, 0.262, 0, 5), c.lash)
		b:Fill(
			oval(u, v, 0.24, 0.24, 0, 5),
			{ colours = { 0xC9D6E6, 0x93A5BE, 0x6D7F9C }, from = v + 0.24, to = v - 0.24 }
		)
		return b:Fill(
			oval(u, v, 0.2, 0.2, 0, 4.4),
			{ colours = { 0x0C1428, 0x14223E, 0x1C3050 }, from = v + 0.2, to = v - 0.2 }
		)
	end,
	closed = function(b: Any, c: Any, e: Any, up: boolean)
		local glass = STYLES.screen.frame(b, c, e)
		local lit = mix(c.eye, 0xFFFFFF, 0.35)
		b:Glow(e.cu, e.cv, 0.22, 0.18, c.eye, 0.6, { inside = glass })
		if up then
			b:Stroke({ { e.cu - 0.11, e.cv - 0.05 }, { e.cu, e.cv + 0.07 } }, 0.05, lit, { inside = glass })
			b:Stroke({ { e.cu, e.cv + 0.07 }, { e.cu + 0.11, e.cv - 0.05 } }, 0.05, lit, { inside = glass })
		else
			b:Stroke(
				{ { e.cu - 0.12, e.cv - 0.03 }, { e.cu + 0.12, e.cv - 0.03 } },
				0.04,
				lit,
				{ inside = glass }
			)
		end
	end,
	paint = function(b: Any, c: Any, e: Any)
		local glass = STYLES.screen.frame(e.still, c, e)
		window(e, glass)
		local u, v = e.cu, e.cv
		local main = if e.look.power then c.glow else c.eye
		local lit = mix(main, 0xFFFFFF, if e.look.power then 0.9 else 0.72)
		b:Glow(u, v, 0.3, 0.3, main, 1, { inside = glass })
		if e.kind == "spiral" then
			b:Fill(Shapes.spiral(u, v, 0.15, 0.15, 2.2, 0.026), lit, { inside = glass })
			return
		end
		if c.pupils then
			e.dark = lit
			return
		end
		-- A square of light; the lid of a look cuts it off above.
		local half = 0.1 * (if e.look.iris then 0.8 else 1)
		local top = half - e.lid * 0.2
		local lean = e.tilt * half
		b:Fill({
			u - half,
			v - half + (e.look.low or 0),
			u + half,
			v - half + (e.look.low or 0),
			u + half,
			v + top + lean * e.side,
			u - half,
			v + top - lean * e.side,
		}, lit, { inside = glass })
		b:Fill(oval(u - 0.12, v + 0.13, 0.035, 0.02, 30), 0xFFFFFF, { inside = glass, alpha = 0.6 })
	end,
}

-- ─── The eye ────────────────────────────────────────────────────────────────────────

local function of(value: any, side: number): any
	return if value and type(value[1]) == "table" then value[if side < 0 then 1 else 2] else value
end

-- What the row says about the brow in every look.
function Eye.brow(row: any, side: number): (number, number)
	local own = of(row.brow, side)
	if own then
		return own[1], own[2]
	end
	return 0, 0
end

local function spike(b: Any, line: { Any }, one: any, e: Any, colour: number, down: boolean?)
	local many = #line
	local where = 1 + one[1] * (many - 1)
	local i = math.min(math.floor(where), many - 1)
	local p, q = line[i], line[i + 1]
	local t = where - i
	local u, v = p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t
	local du, dv = u - e.cu, v - e.cv + (if down then -0.05 else 0.05)
	local far = math.max(math.sqrt(du * du + dv * dv), 1e-6)
	du, dv = du / far * one[2] + 0.016 * e.side, dv / far * one[2]
	local w = if down then 0.014 else 0.03
	b:Fill({ u - w, v, u + du, v + dv, u + w, v }, colour)
end

function Eye.paint(b: Any, c: Any, row: any, look: any, side: number, kind: string, before: any?)
	local cu, cv = row.at[1] * side, row.at[2]
	local wide = (look.wide or 1) * (row.size or 1)
	local function put(p: Any): Any
		return { cu + p[1] * side * wide, cv + p[2] * wide }
	end
	if row.pair and side > 0 then
		-- The other colour: far round the wheel, as bright as the first.
		c = table.clone(c)
		local h, s, l = Cut.toHsl(c.eye)
		c.eye = Cut.fromHsl((h + 160) % 360, s, l)
		h, s, l = Cut.toHsl(c.eye2)
		c.eye2 = Cut.fromHsl((h + 150) % 360, s, l)
	end
	local style = STYLES[row.style or ""] or {}
	local many = #row.upper
	local first, last = row.upper[1][1], row.upper[many][1]
	local e: Any = { cu = cu, cv = cv, put = put, side = side, look = look, kind = kind, row = row }
	local dark = if look.power then mix(c.lash, c.glow, 0.18) else c.lash
	if row.petals then
		for i, p in { { 52, 0.14 }, { 20, 0.16 }, { -12, 0.155 }, { -42, 0.125 } } do
			local a = rad(p[1])
			local far = 0.25 * wide + p[2] * 0.55
			local u, v = cu + cos(a) * far * side, cv + sin(a) * far
			local turn = (p[1] - 90) * side
			b:Fill(Shapes.leaf(u, v, p[2] * 0.66 + 0.016, turn, 1.1), dark)
			b:Fill(
				Shapes.leaf(u, v, p[2] * 0.66 - 0.006, turn, 1.02),
				if i % 2 == 0 then 0xFFF7E6 else 0xFFE9D2
			)
		end
	end

	if kind == "squeeze" and not style.closed then
		-- Pinched together with all her might: > and <.
		local heavy = row.weight or 1
		if before then
			e.upper, e.shut = { put({ -0.16, 0 }), put({ 0, 0.02 }), put({ 0.16, 0 }) }, true
			before(e)
		end
		local w = 0.058 * heavy
		b:Stroke(
			{ put({ 0.17, 0.105 }), put({ 0.02, 0.055 }), put({ -0.15, -0.012 }) },
			{ 0.022, w, w * 1.1 },
			c.lash
		)
		b:Stroke(
			{ put({ -0.15, -0.012 }), put({ 0.02, -0.075 }), put({ 0.16, -0.12 }) },
			{ w * 1.1, w, 0.018 },
			c.lash
		)
		return
	end

	if kind == "shut" or kind == "arcs" or kind == "squeeze" then
		-- Closed: a heavy arc, down when asleep, up when laughing.
		local up = kind == "arcs"
		if style.closed then
			style.closed(b, c, e, up)
			return
		end
		local high = if up then 0.115 else -0.085
		local base = if up then -0.075 else -0.045
		local heavy = row.weight or 1
		local from, to = first + 0.012, last - 0.016
		if to - from < 0.3 then
			from, to = -0.15, 0.15
		end
		local points, widths = {}, {}
		for i = 0, 6 do
			local t = i / 6
			points[i + 1] = put({
				from + (to - from) * t,
				base + high * (1 - (2 * t - 1) ^ 2) + (if up then 0 else 0.02 * t),
			})
			widths[i + 1] = (0.03 + 0.045 * sin(pi * (0.15 + 0.7 * t))) * heavy
		end
		widths[1], widths[7] = 0.01, 0.03 * heavy
		e.upper, e.shut = points, true
		if before then
			before(e)
		end
		b:Stroke(points, widths, c.lash)
		if row.white == false then
			return
		end
		for i = 0, if up then 0 else 2 do
			local u = to - 0.015 - i * 0.08
			local t = (u - from) / (to - from)
			local v = base + high * (1 - (2 * t - 1) ^ 2)
			local out = if up then { u + 0.085, v + 0.03 } else { u + 0.055 - i * 0.014, v - 0.06 }
			b:Stroke({ put({ u - 0.012, v }), put(out) }, { 0.036 * heavy, 0 }, c.lash)
		end
		return
	end

	-- The lids, brought down and up by the look and by the row itself.
	local lid, tilt = 0, 0
	if look.lid then
		lid, tilt = look.lid[1], look.lid[2]
	end
	local own = of(row.lids, side)
	if own then
		local hang = own[1] * (if look.wide then 0.3 else 1)
		lid, tilt = math.max(lid, hang) + math.min(lid, hang) * 0.25, tilt + own[2]
	end
	e.lid, e.tilt = lid, tilt
	local top, bottom = -1, 1
	for _, p in row.upper do
		top = math.max(top, p[2])
	end
	for _, p in row.lower do
		bottom = math.min(bottom, p[2])
	end
	local ceiling = top + 0.003 - lid * (top - bottom) * 1.038
	local function held(u: number, v: number): number
		if lid <= 0 then
			return v
		end
		local limit = ceiling + tilt * u -- the outer side is +u
		return if v > limit then limit + (v - limit) * 0.12 else v
	end
	local upper, lower = {}, {}
	for i, p in row.upper do
		-- Lids that hang by nature go up when she is surprised.
		local more = if look.wide and row.dome then 0.13 * (1 - (p[1] / 0.27) ^ 2) else 0
		upper[i] = put({ p[1], held(p[1], p[2]) + more })
	end
	local rise = look.low or 0
	for i, p in row.lower do
		lower[i] = put({ p[1], p[2] + rise * (1 - (p[1] / 0.24) ^ 2) })
	end
	e.upper, e.lower = upper, lower

	if style.halo or (look.power and row.white ~= false) then
		b:Glow(cu, cv, 0.4 * wide, 0.38 * wide, c.glow, if look.power then 0.75 else 0.55)
	end
	if row.dome and not look.wide then
		-- The lid that hangs is skin too: a shade darker, with its fold above.
		local over = {}
		for i, p in row.upper do
			local t = (p[1] - first) / (last - first) * 2 - 1
			over[i] = put({ p[1] * 0.96, p[2] + row.dome * (1 - t * t) ^ 0.62 })
		end
		local area = table.clone(over)
		for i = many, 1, -1 do
			table.insert(area, upper[i])
		end
		e.over = over
		b:Fill(smooth(area, true, 6), c.shade, { alpha = 0.45 })
		b:Stroke(over, { 0.004, 0.016, 0.02, 0.02, 0.016, 0.004 }, c.shade)
	end
	if before then
		before(e)
	end

	local round = table.clone(upper)
	for _, p in lower do
		table.insert(round, p)
	end
	local ball = smooth(round, true, 8)
	local white
	if row.white == false then
		white = b:Mask(ball)
	else
		white = b:Fill(ball, {
			colours = if style.fill then style.fill(c) else { 0xF4F1FF, 0xFFFFFF, 0xFFFFFF },
			from = cv + 0.2,
			to = cv - 0.1,
		})
	end
	e.white = white
	local within = { inside = white }
	-- Where the parts go: all on one picture, or each on a brush of its own.
	local L = c.layers
	local onIris, onPupil, onShade, onLights, onTop = b, b, b, b, b
	e.still, e.layers = b, L
	if L then
		L.eye = e
		onIris, onPupil, onShade, onLights, onTop = L.iris, L.pupil, L.shade, L.lights, L.top
		window(e, white)
	end
	local size = (look.iris or 1) * (row.size or 1)
	local iu, iv = cu + row.iris[1] * side, cv + row.iris[2] - lid * 0.08
	local ru, rv = row.iris[3] * size, row.iris[4] * size
	e.iu, e.iv, e.ru, e.rv = iu, iv, ru, rv

	if kind == "spiral" and not style.whole then
		local points, widths = {}, {}
		for i = 0, 34 do
			local t = i / 34
			local a, far = t * pi * 4.6 * side, 0.012 + 0.168 * t
			table.insert(points, { cu + cos(a) * far * 1.02, cv - 0.01 + sin(a) * far * 1.18 })
			table.insert(widths, 0.02 + 0.014 * t)
		end
		local thin = if style.fill then 0xFFFFFF else mix(c.lash, c.eye, 0.25)
		onIris:Stroke(points, widths, if row.style == "blank" then c.glow else thin, within)
	elseif kind == "spiral" then
		if row.style == "bead" then
			onIris:Fill(Shapes.spiral(cu, cv, 0.13, 0.14, 2.1, 0.026), c.lash)
		else
			style.paint(onIris, c, e)
		end
	else
		local ring = b:Mask(oval(iu, iv, ru - 0.02, rv - 0.02))
		e.ring = ring
		local power = look.power and not style.whole
		local paint = if power then plain else style.paint or plain
		paint(onIris, c, e)
		if power then
			onIris:Glow(iu, iv, ru * 1.05, rv * 0.95, 0xFFFFFF, 0.85, within)
			onPupil:Fill(star(iu, iv, rv * 0.78, 0.2, 4), 0xFFFFFF, within)
			onPupil:Fill(star(iu, iv, rv * 0.4, 0.3, 4, 45), 0xFFFFFF, within)
		end
		local small = style.small
		local chosen = if look.pupil and not style.whole
			then look.pupil
			elseif c.pupils and Pupils[c.pupils] then c.pupils
			else nil
		local id = chosen or row.mark or "round"
		if not power and (chosen or not (style.whole or style.pupil == false)) then
			local pupil = Pupils[id]
			small = small or pupil.small
			e.pupil = id
			pupil.draw(onPupil, {
				u = iu,
				v = iv,
				ru = ru,
				rv = rv,
				pu = row.pupil[1] * size,
				pv = row.pupil[2] * size,
				dark = e.dark or look.pupilColour or mix(c.eye, 0x14061F, 0.9),
				lit = mix(c.eye2, 0xFFFFFF, 0.6),
				eye = c.eye,
				eye2 = c.eye2,
				inside = white,
				side = side,
			})
		end
		if not style.whole then
			-- The shade the lid throws, then the lights: the same side in both eyes.
			local shadow = {}
			for i, p in upper do
				shadow[i] = { p[1], p[2] + 0.05 }
			end
			for i = many, 1, -1 do
				local p = upper[i]
				table.insert(
					shadow,
					{ p[1] + (cu - p[1]) * 0.05, p[2] - 0.052 - 0.03 * sin(pi * (i - 1) / (many - 1)) }
				)
			end
			onShade:Fill(
				smooth(shadow, true, 4),
				0x5B3FA0,
				{ inside = white, alpha = if power or style.halo then 0.12 else 0.34 }
			)
			if not power and style.lights ~= false then
				if small then
					onLights:Fill(
						oval(iu - ru * 0.56, iv + rv * 0.52 - lid * 0.1, ru * 0.25, rv * 0.21, 12),
						0xFFFFFF,
						{ inside = white }
					)
					onLights:Fill(
						oval(iu + ru * 0.58, iv - rv * 0.5, ru * 0.13, rv * 0.11),
						0xFFFFFF,
						{ inside = white, alpha = 0.95 }
					)
				else
					onLights:Fill(
						oval(iu - ru * 0.42, iv + rv * 0.42 - lid * 0.1, ru * 0.36, rv * 0.31, 12),
						0xFFFFFF,
						{ inside = white }
					)
					onLights:Fill(
						oval(iu + ru * 0.42, iv - rv * 0.42, ru * 0.17, rv * 0.14),
						0xFFFFFF,
						{ inside = white, alpha = 0.95 }
					)
					onLights:Fill(
						oval(iu - ru * 0.5, iv - rv * 0.12, ru * 0.1, rv * 0.08),
						0xFFFFFF,
						{ inside = white, alpha = 0.8 }
					)
					onLights:Fill(
						star(iu + ru * 0.42, iv + rv * 0.3 - lid * 0.12, ru * 0.36, 0.17, 4),
						0xFFF6CF,
						{ inside = white }
					)
				end
			end
		end
		if look.wet and not style.whole then
			-- Swimming in tears: a wavy pool with a bright edge, and one more big light.
			local pool, level = {}, cv + bottom * 0.56
			for i = 0, 8 do
				table.insert(pool, { cu - 0.27 + i * 0.0675, level + (if i % 2 == 0 then 0.014 else -0.012) })
			end
			local low = smooth(pool, false, 6)
			for _, n in { cu + 0.3, cv - 0.4, cu - 0.3, cv - 0.4 } do
				table.insert(low, n)
			end
			onTop:Fill(low, 0xBFEBFF, { inside = white, alpha = 0.6 })
			onTop:Stroke(pool, 0.014, 0xFFFFFF, within)
			onTop:Fill(oval(iu + ru * 0.36, iv + rv * 0.28, ru * 0.24, rv * 0.2), 0xFFFFFF, { inside = ring })
		end
	end

	if row.white == false then
		-- Beads, buttons, screens: only a lid where a look brings one down.
		if lid > 0.05 and row.style ~= "screen" then
			onTop:Stroke(upper, { 0.02, 0.044, 0.05, 0.05, 0.044, 0.02 }, dark)
		end
	else
		-- Lower lashes: only the outer half, thin.
		onTop:Stroke(
			{ lower[3], lower[2], lower[1], upper[many] },
			{ 0.004, 0.016, 0.022, 0.03 },
			mix(c.lash, c.skin, 0.12)
		)
		if row.outline then
			local edge = if style.edge then style.edge(c) else dark
			onTop:Fill(Brush.ring(ball, row.outline * 1.6), edge)
		end
		-- The upper lash with its wing and spikes: the heaviest line in the face.
		onTop:Stroke(upper, row.lash, dark)
		if row.wing then
			local wing = {}
			for i, p in row.wing do
				wing[i] = put({ p[1], if i <= 2 then held(p[1], p[2] - 0.02) + 0.02 else p[2] - lid * 0.12 })
			end
			local edge = {}
			for _, piece in
				{
					{ wing[1], wing[2], wing[3] },
					{ wing[3], wing[4], wing[5] },
					{ wing[5], wing[6], wing[1] },
				}
			do
				table.move(smooth(piece, false, 6), 1, 26, #edge + 1, edge)
			end
			onTop:Fill(edge, dark)
		end
		for _, one in row.spikes or {} do
			spike(onTop, upper, one, e, dark)
		end
		for _, one in row.under or {} do
			spike(onTop, lower, one, e, dark, true)
		end
		-- The fold over the eye.
		if lid < 0.3 and not row.dome then
			local fold = {}
			for i = 2, many - 1 do
				local p = row.upper[i]
				fold[i - 1] = put({ p[1] * 0.92, held(p[1], p[2]) + 0.078 })
			end
			onTop:Stroke(fold, { 0, 0.014, 0.016, 0.004 }, c.shade)
		end
	end
	if look.wet then
		local tu, tv = cu + 0.17 * side, cv - 0.31
		b:Fill(
			smooth({
				{ tu, tv + 0.07 },
				{ tu + 0.045, tv - 0.02 },
				{ tu, tv - 0.065 },
				{ tu - 0.045, tv - 0.02 },
			}, true, 6),
			0x9ADFFF
		)
		b:Fill(oval(tu - 0.014, tv - 0.015, 0.012, 0.02), 0xFFFFFF)
	end
end

return Eye
