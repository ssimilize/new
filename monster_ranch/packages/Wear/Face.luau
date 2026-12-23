--!native
--!optimize 2
--[[
	Face: the painted face of the hero, one picture for every look. The skin is in the picture: a baked picture knows no
	transparency. Points in studs from the middle of the head: u to the right as one looks at her, v up.

		Face.LOOKS                              names in order: neutral blink happy joy determined surprised wink sad sleepy
		                                        dizzy power
		Face.ground(face, side) -> Brush        skin, cheeks, nose: once for all looks
		Face.paint(face, name, side, ground?) -> buffer of side * side * 4 bytes
		Face.uv(x, y) -> u, v                   where a point of the head (from its middle, in studs) lies in the picture
		Face.PLAIN = { u, v }                   a place with nothing but skin

	face = { skin, shade, eye, eye2, lash, brow, glow, eyes, pupil, mouth ... }: colours 0xRRGGBB and the ids of the features.
	Features are rows (EYES, PUPILS, MOUTHS, BROWS): a new one is a new row.
]]

local Brush = require(script.Parent.Brush)
local Cut = require(script.Parent.Cut)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Face = {}

local Colour = Shape.Colour
local mix = Colour.mix
local smooth, oval, star = Brush.smooth, Brush.oval, Brush.star
local abs, rad, sin, cos = math.abs, math.rad, math.sin, math.cos

local WIDE = 1.76
local VIEW = { left = -WIDE / 2, top = 0.7, wide = WIDE }
Face.PLAIN = { 0.012, 0.012 }

function Face.uv(x: number, y: number): (number, number)
	return (-x - VIEW.left) / WIDE, (VIEW.top - y) / WIDE
end

-- ─── Features ───────────────────────────────────────────────────────────────────────

-- An eye: its upper lid from the inner to the outer corner, its lower lid back again, from its own middle; the lash is a
-- line along the upper lid with a width at every point and a wing that leaves it.
local EYES = {
	star = {
		at = { 0.45, -0.15 },
		size = 1.1,
		upper = {
			{ -0.212, 0.02 },
			{ -0.165, 0.16 },
			{ -0.062, 0.25 },
			{ 0.068, 0.262 },
			{ 0.182, 0.182 },
			{ 0.246, 0.035 },
		},
		lower = { { 0.225, -0.115 }, { 0.13, -0.235 }, { 0, -0.268 }, { -0.128, -0.21 }, { -0.198, -0.095 } },
		lash = { 0.012, 0.05, 0.072, 0.08, 0.078, 0.034 },
		-- The wing: from the lash above, out to the tip, back to the corner.
		wing = {
			{ 0.15, 0.232 },
			{ 0.262, 0.176 },
			{ 0.366, 0.158 },
			{ 0.3, 0.085 },
			{ 0.252, 0.0 },
			{ 0.215, 0.09 },
		},
		spikes = { { 0.52, 0.075 }, { 0.7, 0.085 } },
		iris = { -0.002, -0.008, 0.172, 0.236 },
		pupil = { 0.074, 0.11 },
	},
}

local BROWS = {
	soft = { points = { { -0.15, 0.4 }, { 0.02, 0.455 }, { 0.2, 0.395 } }, widths = { 0.042, 0.05, 0.012 } },
}

local LIPS = 0x7A2440
local MOUTH = 0x9E2B48
local TONGUE = 0xFF7F92
local TEETH = 0xFFFFFF

-- Mouths: function(b, face) with (0, 0) at MOUTH_AT.
local MU, MV = 0, -0.56

local function at(points: { Any }): { Any }
	local out = {}
	for i, p in points do
		out[i] = { p[1] + MU, p[2] + MV }
	end
	return out
end

local function at2(flat: { number }): { number }
	local out = {}
	for i = 1, #flat, 2 do
		out[i], out[i + 1] = flat[i] + MU, flat[i + 1] + MV
	end
	return out
end

local function open(b: Any, face: Any, shape: any, tongue: Any?, teeth: number?, fang: number?)
	local path = if type(shape[1]) == "number" then at2(shape) else smooth(at(shape), true, 8)
	local inside = b:Fill(path, face.mouthDark or MOUTH)
	if tongue then
		b:Fill(oval(MU + tongue[1], MV + tongue[2], tongue[3], tongue[4]), TONGUE, { inside = inside })
	end
	if teeth then
		b:Fill(
			{ MU - 0.4, MV + 0.3, MU + 0.4, MV + 0.3, MU + 0.4, MV + teeth, MU - 0.4, MV + teeth },
			TEETH,
			{ inside = inside }
		)
	end
	if fang then
		b:Fill(
			{ MU + fang, MV + 0.2, MU + fang + 0.052, MV + 0.2, MU + fang + 0.026, MV - 0.045 },
			TEETH,
			{ inside = inside }
		)
	end
	b:Fill(Brush.ring(path, 0.022), face.lip or LIPS)
end

local MOUTHS = {
	smile = function(b, face)
		b:Stroke(
			at({ { -0.115, 0.022 }, { -0.055, -0.018 }, { 0, -0.026 }, { 0.055, -0.018 }, { 0.115, 0.022 } }),
			{ 0.014, 0.022, 0.024, 0.022, 0.014 },
			face.lip or LIPS
		)
		-- One small tooth peeps out, unless face.tooth = false.
		if face.tooth == false then
			return
		end
		b:Fill(smooth(at({ { 0.045, -0.02 }, { 0.09, 0.0 }, { 0.07, -0.05 } }), true, 4), TEETH)
		b:Stroke(
			at({ { 0.047, -0.022 }, { 0.068, -0.052 }, { 0.09, -0.002 } }),
			{ 0.008, 0.012, 0.008 },
			face.lip or LIPS
		)
	end,
	open = function(b, face)
		open(b, face, {
			{ -0.15, 0.05 },
			{ 0, 0.028 },
			{ 0.15, 0.05 },
			{ 0.105, -0.075 },
			{ 0, -0.125 },
			{ -0.105, -0.075 },
		}, { 0.0, -0.13, 0.085, 0.062 }, 0.008)
	end,
	laugh = function(b, face)
		open(
			b,
			face,
			{ { -0.2, 0.08 }, { 0, 0.05 }, { 0.2, 0.08 }, { 0.15, -0.09 }, { 0, -0.17 }, { -0.15, -0.09 } },
			{ 0.0, -0.165, 0.115, 0.085 },
			0.022
		)
	end,
	smirk = function(b, face)
		b:Stroke(
			at({ { -0.09, -0.02 }, { 0.0, -0.022 }, { 0.09, 0.012 }, { 0.135, 0.05 } }),
			{ 0.014, 0.024, 0.026, 0.012 },
			face.lip or LIPS
		)
		b:Fill(at2({ 0.03, -0.018, 0.085, 0.004, 0.068, -0.052 }), TEETH)
		b:Stroke(
			at({ { 0.032, -0.02 }, { 0.066, -0.056 }, { 0.086, 0.004 } }),
			{ 0.008, 0.012, 0.008 },
			face.lip or LIPS
		)
	end,
	o = function(b, face)
		open(b, face, oval(0, -0.03, 0.062, 0.085), { 0, -0.115, 0.05, 0.045 })
	end,
	tease = function(b, face)
		b:Stroke(
			at({ { -0.125, 0.03 }, { -0.06, -0.018 }, { 0, -0.024 }, { 0.07, -0.012 }, { 0.13, 0.04 } }),
			{ 0.014, 0.022, 0.024, 0.022, 0.014 },
			face.lip or LIPS
		)
		b:Fill(
			smooth(
				at({
					{ 0.012, -0.022 },
					{ 0.098, -0.006 },
					{ 0.1, -0.07 },
					{ 0.06, -0.105 },
					{ 0.022, -0.075 },
				}),
				true,
				6
			),
			TONGUE
		)
		b:Stroke(
			at({ { 0.012, -0.024 }, { 0.022, -0.078 }, { 0.06, -0.108 }, { 0.1, -0.07 }, { 0.1, -0.006 } }),
			{ 0.012, 0.018, 0.018, 0.018, 0.012 },
			face.lip or LIPS
		)
		b:Stroke(at({ { 0.056, -0.03 }, { 0.06, -0.072 } }), { 0.012, 0.006 }, 0xE0546E)
	end,
	sad = function(b, face)
		b:Stroke(
			at({ { -0.09, -0.045 }, { -0.045, -0.008 }, { 0, -0.016 }, { 0.045, -0.008 }, { 0.09, -0.045 } }),
			{ 0.012, 0.022, 0.024, 0.022, 0.012 },
			face.lip or LIPS
		)
	end,
	yawn = function(b, face)
		open(b, face, oval(0, -0.02, 0.046, 0.058), { 0, -0.085, 0.04, 0.035 })
		b:Fill(
			smooth(at({ { 0.062, -0.045 }, { 0.092, -0.1 }, { 0.068, -0.13 }, { 0.042, -0.1 } }), true, 5),
			0xBFEBFF
		)
	end,
	wobble = function(b, face)
		b:Stroke(
			at({
				{ -0.15, 0.0 },
				{ -0.1, 0.032 },
				{ -0.05, -0.02 },
				{ 0, 0.03 },
				{ 0.05, -0.02 },
				{ 0.1, 0.032 },
				{ 0.15, 0.0 },
			}),
			{ 0.012, 0.022, 0.024, 0.024, 0.024, 0.022, 0.012 },
			face.lip or LIPS
		)
	end,
	shout = function(b, face)
		open(
			b,
			face,
			{ { -0.14, 0.07 }, { 0, 0.05 }, { 0.14, 0.07 }, { 0.15, -0.07 }, { 0, -0.135 }, { -0.15, -0.07 } },
			{ 0.0, -0.13, 0.1, 0.06 },
			0.024,
			0.062
		)
	end,
}

--[[
	The looks. eyes: open (default), shut, arcs, spiral, or { left, right } as seen. lid: { how far the upper lid comes
	down, 0 to 1, tilt towards the nose }. low: how far the lower lid comes up. iris: its size. brow: { lift, turn }.
]]
local LOOKS = {
	neutral = { mouth = "smile" },
	blink = { mouth = "smile", eyes = "shut", brow = { -0.012, 0 } },
	happy = { mouth = "open", low = 0.05, brow = { 0.035, 0 }, cheeks = 1.2 },
	joy = { mouth = "laugh", eyes = "arcs", brow = { 0.05, 2 }, cheeks = 1.6 },
	determined = { mouth = "smirk", lid = { 0.17, 0.24 }, low = 0.03, brow = { -0.075, -15 } },
	surprised = { mouth = "o", iris = 0.74, wide = 1.05, brow = { 0.085, 4 } },
	wink = { mouth = "tease", eyes = { "open", "arcs" }, brow = { 0.03, 0 }, cheeks = 1.3 },
	sad = { mouth = "sad", lid = { 0.12, -0.16 }, brow = { 0.02, 17 }, wet = true, cheeks = 0.8 },
	sleepy = { mouth = "yawn", lid = { 0.46, -0.03 }, brow = { 0.045, 6 }, cheeks = 0.9 },
	dizzy = { mouth = "wobble", eyes = "spiral", brow = { 0.03, 14 } },
	power = { mouth = "shout", lid = { 0.12, 0.2 }, brow = { -0.06, -15 }, power = true },
}
Face.LOOKS = {
	"neutral",
	"blink",
	"happy",
	"joy",
	"determined",
	"surprised",
	"wink",
	"sad",
	"sleepy",
	"dizzy",
	"power",
}
Face.EYES, Face.BROWS, Face.MOUTHS, Face.OF = EYES, BROWS, MOUTHS, LOOKS

-- ─── Painting ───────────────────────────────────────────────────────────────────────

local function colours(face: Any): Any
	local c = table.clone(face)
	c.skin = face.skin or 0xFFD9BE
	c.shade = face.shade or Cut.skin(c.skin)
	c.eye = face.eye or 0xFF8A3C
	c.eye2 = face.eye2 or 0xFFD65A
	c.lash = face.lash or 0x24133A
	c.brow = face.brow or c.lash
	c.glow = face.glow or 0x59F3FF
	-- On deep skin a dark line is lost: there lips are a light rose, and brows near the skin a step lighter.
	local deep = Colour.bright(c.skin)
	c.lip = face.lip or if deep < 0.36 then 0xD9707F else LIPS
	if abs(Colour.bright(c.brow) - deep) < 0.1 then
		c.brow = Colour.mix(c.brow, if deep < 0.5 then 0xFFFFFF else 0x000000, 0.3)
	end
	c.under = Cut.skin(c.skin)
	return c
end

function Face.ground(face: Any, side: number): Any
	local c = colours(face)
	return Brush.new(side, VIEW, c.skin)
end

local function cheeks(b: Any, much: number)
	for side = -1, 1, 2 do
		b:Glow(side * 0.6, -0.47, 0.25, 0.14, 0xFF6F7E, 0.55 * much)
		for i = -1, 1 do
			local u = side * 0.61 + i * 0.06
			b:Stroke(
				{ { u - 0.014, -0.505 }, { u + 0.018, -0.445 } },
				{ 0.012, 0.016 },
				0xF2667C,
				{ alpha = math.min(0.75 * much, 0.95) }
			)
		end
	end
end

local function nose(b: Any, c: Any)
	b:Stroke(
		{ { -0.022, -0.372 }, { 0.006, -0.386 }, { 0.026, -0.366 } },
		{ 0.004, 0.022, 0.004 },
		mix(c.shade, 0xB0425A, 0.25)
	)
end

-- One eye. side: -1 = left as seen, 1 = right.
local function eye(b: Any, c: Any, look: Any, side: number, kind: string)
	local row = EYES[c.eyes or "star"] or EYES.star
	local cu, cv = row.at[1] * side, row.at[2]
	local wide = (look.wide or 1) * (row.size or 1)
	local function put(p: Any): Any
		return { cu + p[1] * side * wide, cv + p[2] * wide }
	end
	local many = #row.upper

	if kind == "shut" or kind == "arcs" then
		-- Closed: a heavy arc, down when asleep, up when laughing.
		local up = kind == "arcs"
		local high = if up then 0.115 else -0.085
		local base = if up then -0.075 else -0.045
		local points, widths = {}, {}
		for i = 0, 6 do
			local t = i / 6
			local u = -0.2 + 0.43 * t
			points[i + 1] = put({ u, base + high * (1 - (2 * t - 1) ^ 2) + (if up then 0 else 0.02 * t) })
			widths[i + 1] = 0.03 + 0.045 * math.sin(math.pi * (0.15 + 0.7 * t))
		end
		widths[1], widths[7] = 0.01, 0.03
		b:Stroke(points, widths, c.lash)
		for i = 0, if up then 0 else 2 do
			local u = 0.215 - i * 0.08
			local t = (u + 0.2) / 0.43
			local v = base + high * (1 - (2 * t - 1) ^ 2)
			local out = if up then { u + 0.085, v + 0.03 } else { u + 0.055 - i * 0.014, v - 0.06 }
			b:Stroke({ put({ u - 0.012, v }), put(out) }, { 0.036, 0 }, c.lash)
		end
		return
	end

	-- The lids, brought down and up by the look.
	local lid, tilt = 0, 0
	if look.lid then
		lid, tilt = look.lid[1], look.lid[2]
	end
	local ceiling = 0.265 - lid * 0.55
	local function held(u: number, v: number): number
		if lid <= 0 then
			return v
		end
		local limit = ceiling + tilt * u -- the outer side is +u
		return if v > limit then limit + (v - limit) * 0.12 else v
	end
	local upper, lower = {}, {}
	for i, p in row.upper do
		upper[i] = put({ p[1], held(p[1], p[2]) })
	end
	local rise = look.low or 0
	for i, p in row.lower do
		lower[i] = put({ p[1], p[2] + rise * (1 - (p[1] / 0.24) ^ 2) })
	end
	local round = table.clone(upper)
	for _, p in lower do
		table.insert(round, p)
	end
	local white = b:Fill(
		smooth(round, true, 8),
		{ colours = { 0xF4F1FF, 0xFFFFFF, 0xFFFFFF }, from = cv + 0.2, to = cv - 0.1 }
	)
	local within = { inside = white }

	if kind == "spiral" then
		local points, widths = {}, {}
		for i = 0, 34 do
			local t = i / 34
			local a, far = t * math.pi * 4.6 * side, 0.012 + 0.168 * t
			table.insert(points, { cu + cos(a) * far * 1.02, cv - 0.01 + sin(a) * far * 1.18 })
			table.insert(widths, 0.02 + 0.014 * t)
		end
		b:Stroke(points, widths, mix(c.lash, c.eye, 0.25), within)
	else
		local size = (look.iris or 1) * (row.size or 1)
		local iu, iv = cu + row.iris[1] * side, cv + row.iris[2] - lid * 0.08
		local ru, rv = row.iris[3] * size, row.iris[4] * size
		local power = look.power
		local deep = if power then mix(c.glow, 0x2A3BFF, 0.35) else mix(c.eye, 0x3B0E55, 0.72)
		local main = if power then c.glow else c.eye
		local low = if power then 0xFFFFFF else c.eye2
		-- The rim, then the colours from dark above to light below.
		b:Fill(
			oval(iu, iv, ru, rv),
			if power then mix(c.glow, 0x1B2A8F, 0.6) else mix(c.eye, 0x2A0B3F, 0.82),
			within
		)
		local ring = b:Mask(oval(iu, iv, ru - 0.02, rv - 0.02))
		local inner = { inside = white }
		b:Fill(
			oval(iu, iv, ru - 0.02, rv - 0.02),
			{ colours = { deep, main, low }, from = iv + rv * 0.85, to = iv - rv * 0.8 },
			inner
		)
		-- Short rays around the lower half, and a bowl of light.
		if not power then
			b:Fill(
				oval(iu, iv - rv * 0.5, ru * 0.62, rv * 0.34),
				mix(c.eye2, 0xFFFFFF, 0.35),
				{ inside = white, alpha = 0.55 }
			)
			for i = -3, 3 do
				local a = rad(-90 + i * 24)
				local p, q = cos(a), sin(a)
				b:Stroke(
					{ { iu + p * ru * 0.62, iv + q * rv * 0.62 }, { iu + p * ru * 0.82, iv + q * rv * 0.82 } },
					{ 0.008, 0.016 },
					mix(c.eye2, 0xFFFFFF, 0.6),
					{ inside = white, alpha = 0.9 }
				)
			end
		end
		local pu, pv = row.pupil[1] * size, row.pupil[2] * size
		if power then
			b:Glow(iu, iv, ru * 1.05, rv * 0.95, 0xFFFFFF, 0.85, within)
			b:Fill(star(iu, iv, rv * 0.78, 0.2, 4), 0xFFFFFF, within)
			b:Fill(star(iu, iv, rv * 0.4, 0.3, 4, 45), 0xFFFFFF, within)
		else
			b:Fill(oval(iu, iv + 0.012, pu, pv), mix(c.eye, 0x14061F, 0.9), within)
		end
		-- The shade the lid throws, then the lights: the same side in both eyes.
		local shadow = {}
		for i, p in upper do
			shadow[i] = { p[1], p[2] + 0.05 }
		end
		for i = many, 1, -1 do
			local p = upper[i]
			table.insert(
				shadow,
				{ p[1] + (cu - p[1]) * 0.05, p[2] - 0.052 - 0.03 * sin(math.pi * (i - 1) / (many - 1)) }
			)
		end
		b:Fill(smooth(shadow, true, 4), 0x5B3FA0, { inside = white, alpha = if power then 0.12 else 0.34 })
		if not power then
			b:Fill(
				oval(iu - ru * 0.42, iv + rv * 0.42 - lid * 0.1, ru * 0.36, rv * 0.31, 12),
				0xFFFFFF,
				{ inside = ring }
			)
			b:Fill(
				oval(iu + ru * 0.42, iv - rv * 0.42, ru * 0.17, rv * 0.14),
				0xFFFFFF,
				{ inside = ring, alpha = 0.95 }
			)
			b:Fill(
				oval(iu - ru * 0.5, iv - rv * 0.12, ru * 0.1, rv * 0.08),
				0xFFFFFF,
				{ inside = ring, alpha = 0.8 }
			)
			b:Fill(
				star(iu + ru * 0.42, iv + rv * 0.3 - lid * 0.12, ru * 0.36, 0.17, 4),
				0xFFF6CF,
				{ inside = ring }
			)
		end
		if look.wet then
			-- Swimming in tears: a wavy pool with a bright edge, and one more big light.
			local pool, level = {}, cv - 0.15
			for i = 0, 8 do
				table.insert(pool, { cu - 0.27 + i * 0.0675, level + (if i % 2 == 0 then 0.014 else -0.012) })
			end
			local low_ = smooth(pool, false, 6)
			for _, n in { cu + 0.3, cv - 0.4, cu - 0.3, cv - 0.4 } do
				table.insert(low_, n)
			end
			b:Fill(low_, 0xBFEBFF, { inside = white, alpha = 0.6 })
			b:Stroke(pool, 0.014, 0xFFFFFF, within)
			b:Fill(oval(iu + ru * 0.36, iv + rv * 0.28, ru * 0.24, rv * 0.2), 0xFFFFFF, { inside = ring })
		end
	end

	-- Lower lashes: only the outer half, thin.
	b:Stroke(
		{ lower[3], lower[2], lower[1], upper[many] },
		{ 0.004, 0.016, 0.022, 0.03 },
		mix(c.lash, c.skin, 0.12)
	)
	-- The upper lash with its wing and spikes: the heaviest line in the face.
	local dark = if look.power then mix(c.lash, c.glow, 0.18) else c.lash
	b:Stroke(upper, row.lash, dark)
	local wing = {}
	for i, p in row.wing do
		wing[i] = put({ p[1], if i <= 2 then held(p[1], p[2] - 0.02) + 0.02 else p[2] - lid * 0.12 })
	end
	local edge = {}
	for _, piece in
		{ { wing[1], wing[2], wing[3] }, { wing[3], wing[4], wing[5] }, { wing[5], wing[6], wing[1] } }
	do
		table.move(smooth(piece, false, 6), 1, 26, #edge + 1, edge)
	end
	b:Fill(edge, dark)
	for _, spike in row.spikes do
		local where = 1 + spike[1] * (many - 1)
		local i = math.floor(where)
		local p, q = upper[i], upper[math.min(i + 1, many)]
		local t = where - i
		local u, v = p[1] + (q[1] - p[1]) * t, p[2] + (q[2] - p[2]) * t
		local du, dv = u - cu, v - cv + 0.05
		local far = math.max(math.sqrt(du * du + dv * dv), 1e-6)
		du, dv = du / far * spike[2] + 0.016 * side, dv / far * spike[2]
		b:Fill({ u - 0.03, v, u + du, v + dv, u + 0.03, v }, dark)
	end
	-- The fold over the eye.
	if lid < 0.3 then
		local fold = {}
		for i = 2, many - 1 do
			local p = row.upper[i]
			fold[i - 1] = put({ p[1] * 0.92, held(p[1], p[2]) + 0.078 })
		end
		b:Stroke(fold, { 0, 0.014, 0.016, 0.004 }, c.shade)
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

local function brow(b: Any, c: Any, look: Any, side: number)
	local row = BROWS[c.brows or "soft"] or BROWS.soft
	local lift, turn = 0, 0
	if look.brow then
		lift, turn = look.brow[1], look.brow[2]
	end
	local eyes = EYES[c.eyes or "star"] or EYES.star
	local cu, cv = eyes.at[1] * side, eyes.at[2]
	local s, k = sin(rad(turn)), cos(rad(turn))
	local points = {}
	for i, p in row.points do
		local u, v = p[1], p[2] - 0.42
		-- turn above 0: the inner end goes up (sad), below 0 down (angry)
		points[i] = { cu + (u * k + v * s) * side, cv + 0.42 + lift + v * k - u * s }
	end
	b:Stroke(points, row.widths, c.brow)
end

function Face.paint(face: Any, name: string, side: number, ground: Any?): buffer
	local look = LOOKS[name] or LOOKS.neutral
	local c = colours(face)
	local b = if ground then ground:Copy() else Face.ground(face, side)
	for _, lock in c.fringe or {} do
		if lock.area then
			b:Fill(lock.area, c.under)
		else
			b:Stroke(lock.points, lock.widths, c.under)
		end
	end
	-- The corner all skin beside the picture looks at (Face.PLAIN) stays plain.
	b:Fill({ -0.89, 0.71, -0.83, 0.71, -0.83, 0.65, -0.89, 0.65 }, c.skin)
	cheeks(b, look.cheeks or 1)
	nose(b, c)
	for _, mark in c.marks or {} do
		mark(b, c, look)
	end
	for s = -1, 1, 2 do
		local kind = look.eyes or "open"
		if type(kind) == "table" then
			kind = if s < 0 then kind[1] else kind[2]
		end
		eye(b, c, look, s, kind)
		brow(b, c, look, s)
	end
	MOUTHS[look.mouth](b, c)
	return b.pixels
end

return Face
