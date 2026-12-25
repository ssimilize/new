--!native
--!optimize 2
--[[
	Face: the painted face of the hero, one picture for every look. The skin is in the picture: a baked picture knows no
	transparency. Points in studs from the middle of the head: u to the right as one looks at her, v up.

		Face.LOOKS                              names in order: neutral blink happy joy determined surprised wink sad sleepy
		                                        dizzy power, then the fine ones: smile smirk laugh tease wobble shout yawn o open
		                                        gale gale2 talk talk2 pout love sparkle shy cry angry smug squint calm kiss
		                                        squeeze effort
		Face.ground(face, side) -> Brush        skin, cheeks, nose: once for all looks
		Face.paint(face, name, side, ground?, rest?) -> buffer of side * side * 4 bytes
		Face.part(face, name, side, x, y, wide, more?) -> Brush      a square of that picture, wide texels from (x, y): the
		                                        same paint. more: { eyes = kind or { left, right }, lid = as far down at least,
		                                        layers = { left, right }: see Eye; rest = fn that lets a frame pass }
		Face.brow(face, look, side) -> lift, turn, lean     how a brow stands in a row of Face.OF: turn + lean below 0 is a frown
		Face.uv(x, y) -> u, v                   where a point of the head (from its middle, in studs) lies in the picture
		Face.PLAIN = { u, v }                   a place with nothing but skin

	face = { skin, shade, eye, eye2, lash, brow, glow, lip: colours 0xRRGGBB; eyes, pupils, brows, mouth, marks, makeup: ids of
	rows in Features/ (without: star eyes with their own pupil, soft brows, a smile with a little fang, nothing painted on) }.
	A new one is a new row there: Face.EYES, PUPILS, BROWS, SMILES, MARKS, MAKEUP = id -> { name, tier, set? ... }.
]]

local Brush = require(script.Parent.Brush)
local Cut = require(script.Parent.Cut)
local Shape = require(script.Parent.Parent.Shape)
local Features = script.Parent.Features
local Brows = require(Features.Brows)
local Eye = require(Features.Eye)
local Eyes = require(Features.Eyes)
local Makeup = require(Features.Makeup)
local Marks = require(Features.Marks)
local Mouths = require(Features.Mouths)
local Pupils = require(Features.Pupils)

type Any = any

local Face = {}

local Colour = Shape.Colour
local mix = Colour.mix
local abs, rad, sin, cos = math.abs, math.rad, math.sin, math.cos

local WIDE = 1.76
local VIEW = { left = -WIDE / 2, top = 0.7, wide = WIDE }
Face.PLAIN = { 0.012, 0.012 }
Face.WIDE, Face.VIEW = WIDE, VIEW

-- The row of her eyes.
function Face.eye(face: Any): any
	return Eyes[face.eyes or "star"] or Eyes.star
end

function Face.uv(x: number, y: number): (number, number)
	return (-x - VIEW.left) / WIDE, (VIEW.top - y) / WIDE
end

--[[
	The looks. eyes: open (default), shut, arcs, spiral, squeeze, or { left, right } as seen. lid: { how far the upper lid
	comes down, 0 to 1, tilt towards the nose }. low: how far the lower lid comes up. iris: its size. brow: { lift, turn }, or
	one for each side. pupil: a row of Pupils that takes the place of hers, pupilColour. more: what is painted on besides (ADDS).
	For eyes that move (Mood): at = where they rest, -1 to 1; big = the size of the pupil; shine = how the eyes light up.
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
	smile = { mouth = "beam", low = 0.035, brow = { 0.025, 1 }, cheeks = 1.25, big = 1.08 },
	smirk = { mouth = "smirk", lid = { 0.2, 0.1 }, low = 0.03, brow = { { -0.035, -9 }, { 0.05, 2 } } },
	laugh = {
		mouth = "laugh",
		lid = { 0.1, 0.02 },
		low = 0.07,
		brow = { 0.06, 4 },
		cheeks = 1.6,
		shine = 0.4,
	},
	tease = {
		mouth = "tease",
		low = 0.05,
		lid = { 0.08, 0.08 },
		brow = { { 0.055, 3 }, { -0.02, -6 } },
		cheeks = 1.3,
	},
	wobble = { mouth = "wobble", iris = 0.8, brow = { 0.05, 15 }, more = { "sweat" }, big = 0.8 },
	shout = { mouth = "shout", lid = { 0.08, 0.17 }, brow = { -0.055, -13 }, cheeks = 1.2, shine = 0.3 },
	yawn = { mouth = "yawning", eyes = "shut", brow = { 0.075, 9 }, more = { "yawntears" }, cheeks = 1.1 },
	o = { mouth = "o", iris = 0.94, brow = { 0.06, 3 }, big = 1.15 },
	open = { mouth = "open", iris = 1.04, brow = { 0.065, 2 }, cheeks = 1.15, shine = 0.35, big = 1.1 },
	gale = {
		mouth = "gale",
		lid = { 0.3, 0.05 },
		low = 0.09,
		brow = { 0.075, 11 },
		more = { "flaps" },
		cheeks = 1.4,
	},
	gale2 = {
		mouth = "gale2",
		lid = { 0.36, 0.05 },
		low = 0.1,
		brow = { 0.09, 13 },
		more = { "flaps2" },
		cheeks = 1.4,
	},
	talk = { mouth = "ah", brow = { 0.02, 0 }, low = 0.02 },
	talk2 = { mouth = "eh", brow = { 0.01, 0 }, low = 0.02 },
	pout = { mouth = "pout", lid = { 0.16, 0.16 }, brow = { -0.045, -11 }, cheeks = 1.7 },
	love = {
		mouth = "open",
		iris = 1.08,
		pupil = "heart",
		pupilColour = 0xF23A78,
		brow = { 0.06, 5 },
		cheeks = 1.9,
		shine = 0.5,
	},
	sparkle = {
		mouth = "open",
		iris = 1.1,
		pupil = "star",
		pupilColour = 0xFFF9D8,
		brow = { 0.075, 3 },
		more = { "stars" },
		cheeks = 1.35,
		shine = 0.7,
	},
	shy = {
		mouth = "shy",
		lid = { 0.2, -0.05 },
		brow = { 0.03, 13 },
		cheeks = 2,
		more = { "blush" },
		at = { 0.6, -0.65 },
	},
	cry = { mouth = "wail", eyes = "shut", brow = { 0.045, 19 }, more = { "streams" }, cheeks = 1.5 },
	angry = {
		mouth = "grit",
		lid = { 0.18, 0.3 },
		low = 0.02,
		brow = { -0.095, -21 },
		more = { "vein" },
		big = 0.84,
	},
	smug = {
		mouth = "smirk",
		lid = { 0.42, 0.0 },
		low = 0.03,
		brow = { { 0.03, 3 }, { 0.075, 3 } },
		cheeks = 1.2,
	},
	squint = {
		mouth = "smile",
		lid = { 0.36, 0.05 },
		low = 0.12,
		brow = { -0.04, -5 },
		cheeks = 1.2,
		big = 0.75,
	},
	calm = { mouth = "beam", eyes = "shut", brow = { 0.02, 3 }, cheeks = 1.4 },
	kiss = { mouth = "kiss", eyes = { "open", "arcs" }, brow = { 0.04, 2 }, cheeks = 1.7 },
	squeeze = { mouth = "wobble", eyes = "squeeze", brow = { -0.03, 6 }, cheeks = 1.3 },
	effort = { mouth = "grit", eyes = "squeeze", brow = { -0.06, -14 }, more = { "sweat" }, cheeks = 1.6 },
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
	"smile",
	"smirk",
	"laugh",
	"tease",
	"wobble",
	"shout",
	"yawn",
	"o",
	"open",
	"gale",
	"gale2",
	"talk",
	"talk2",
	"pout",
	"love",
	"sparkle",
	"shy",
	"cry",
	"angry",
	"smug",
	"squint",
	"calm",
	"kiss",
	"squeeze",
	"effort",
}
-- What she can be made of, for the studio: id -> { name, tier, set? ... }.
Face.EYES, Face.PUPILS, Face.BROWS, Face.SMILES = Eyes, Pupils, Brows, Mouths.Rows
Face.MARKS, Face.MAKEUP = Marks, Makeup
Face.MOUTHS, Face.OF = Mouths.Looks, LOOKS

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
	c.lip = face.lip or if deep < 0.36 then 0xD9707F else Mouths.LINE
	if abs(Colour.bright(c.brow) - deep) < 0.1 then
		c.brow = mix(c.brow, if deep < 0.5 then 0xE2A878 else 0x000000, 0.42)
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
		b:Glow(side * 0.6, -0.47, 0.25, 0.14, 0xFF6F7E, math.min(0.55 * much, 0.92))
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

-- She is friendly. In a look that has no anger in it the inner end of a brow never lies lower than the outer one, whatever eyes and brows
-- she has chosen, and it does not sit on the lid either: what is stern about her comes out when a look asks for it.
local KIND, LEAST = 3, -0.028 -- degrees the inner end is up at least; studs a brow comes down at most
-- { how far a brow is up, how it is turned, what its form adds to that }. face: her eyes and brows; side: -1 her right one, 1 her left one.
function Face.brow(face: Any, look: Any, side: number): (number, number, number)
	local row = Brows[face.brows or "soft"] or Brows.soft
	local eyes = Eyes[face.eyes or "star"] or Eyes.star
	local lift, turn = Eye.brow(eyes, side)
	local more = look.brow
	if more then
		if type(more[1]) == "table" then
			more = more[if side < 0 then 1 else 2]
		end
	end
	local up, bend = if more then more[1] else 0, if more then more[2] else 0
	if bend >= 0 and up > -0.03 then
		lift, turn = math.max(lift, LEAST), math.max(turn, KIND - (row.lean or 0))
	end
	return lift + up, turn + bend, row.lean or 0
end

local function brow(b: Any, c: Any, look: Any, side: number)
	local row = Brows[c.brows or "soft"] or Brows.soft
	local eyes = Eyes[c.eyes or "star"] or Eyes.star
	local lift, turn = Face.brow(c, look, side)
	local cu, cv = eyes.at[1] * side, eyes.at[2]
	local s, k = sin(rad(turn)), cos(rad(turn))
	local function put(p: Any): Any
		local u, v = p[1], p[2] - 0.42
		-- turn above 0: the inner end goes up (sad), below 0 down (angry)
		return { cu + (u * k + v * s) * side, cv + 0.42 + lift + v * k - u * s }
	end
	if row.draw then
		row.draw(b, c, put, side)
		return
	end
	local points = {}
	for i, p in row.points do
		points[i] = put(p)
	end
	b:Stroke(points, row.widths, c.brow)
end

-- What a feeling paints on besides: a drop of sweat, tears, stars beside the eyes. at = the middle of each eye.
local function drop(b: Any, u: number, v: number, r: number, lean: number)
	local function p(x: number, y: number): Any
		return { u + (x + y * lean) * r, v + y * r }
	end
	b:Fill(
		Brush.smooth(
			{ p(0, 1.5), p(0.62, 0.1), p(0.5, -0.62), p(0, -0.86), p(-0.5, -0.62), p(-0.62, 0.1) },
			true,
			5
		),
		0x5DAFE8
	)
	b:Fill(
		Brush.smooth(
			{ p(0, 1.05), p(0.4, 0.05), p(0.3, -0.45), p(0, -0.6), p(-0.3, -0.45), p(-0.4, 0.05) },
			true,
			5
		),
		{ colours = { 0xE9FAFF, 0xAEE6FF, 0x8AD4FA }, from = v + r, to = v - r }
	)
	b:Fill(Brush.oval(u - r * 0.16, v - r * 0.16, r * 0.12, r * 0.2), 0xFFFFFF)
end

local ADDS = {}

function ADDS.sweat(b: Any)
	drop(b, 0.7, 0.2, 0.062, -0.12)
end

function ADDS.yawntears(b: Any, _c: Any, at: any)
	for s = -1, 1, 2 do
		drop(b, (at[1] + 0.27) * s, at[2] - 0.09, 0.036, -0.35 * s)
	end
end

local function flaps(b: Any, c: Any, up: number)
	for s = -1, 1, 2 do
		for i = 0, 1 do
			local u, v = s * (0.31 + i * 0.1), -0.53 + 0.02 * up * (if i == 0 then 1 else -1)
			b:Stroke({
				{ u, v + 0.075 },
				{ u + s * 0.036, v + 0.03 * up },
				{ u, v - 0.03 },
				{ u + s * 0.02, v - 0.08 },
			}, { 0.004, 0.018, 0.018, 0.004 }, c.shade)
		end
	end
end

function ADDS.flaps(b: Any, c: Any)
	flaps(b, c, 1)
end

function ADDS.flaps2(b: Any, c: Any)
	flaps(b, c, -1)
end

function ADDS.stars(b: Any, _c: Any, at: any)
	for s = -1, 1, 2 do
		local u, v = (at[1] + 0.29) * s, at[2] + 0.23
		b:Fill(Brush.star(u, v, 0.13, 0.2, 4), 0xFFE066)
		b:Fill(Brush.star(u, v, 0.075, 0.24, 4), 0xFFFFFF)
		b:Fill(Brush.star(u + 0.07 * s, v - 0.15, 0.065, 0.2, 4), 0xFFE066)
	end
end

function ADDS.blush(b: Any)
	b:Glow(0, -0.42, 0.62, 0.17, 0xFF5F78, 0.5)
	for i = -2, 2 do
		b:Stroke(
			{ { i * 0.052 - 0.014, -0.425 }, { i * 0.052 + 0.016, -0.355 } },
			{ 0.01, 0.014 },
			0xF2667C,
			{ alpha = 0.8 }
		)
	end
end

function ADDS.streams(b: Any, _c: Any, at: any)
	for s = -1, 1, 2 do
		local u, v = at[1] * s, at[2] - 0.06
		local side = { { u - 0.085, v }, { u - 0.07, v - 0.2 }, { u - 0.1, v - 0.5 }, { u - 0.13, v - 0.8 } }
		local path = Brush.smooth(side, false, 6)
		local other = Brush.smooth(
			{ { u + 0.13, v - 0.8 }, { u + 0.1, v - 0.5 }, { u + 0.07, v - 0.2 }, { u + 0.085, v } },
			false,
			6
		)
		table.move(other, 1, #other, #path + 1, path)
		local inside = b:Fill(path, { colours = { 0xCDF1FF, 0x9FDEFF, 0x7CC9F8 }, from = v, to = v - 0.6 })
		b:Fill(Brush.ring(path, 0.014), 0x5DAFE8)
		b:Stroke(
			{ { u - 0.03, v - 0.04 }, { u - 0.02, v - 0.24 }, { u - 0.05, v - 0.6 } },
			{ 0.02, 0.034, 0.016 },
			0xFFFFFF,
			{ inside = inside, alpha = 0.9 }
		)
	end
end

-- The cross of a swollen vein, as in every comic.
function ADDS.vein(b: Any)
	local u, v, r = 0.58, 0.3, 0.075
	for i = 0, 3 do
		local a = rad(i * 90 + 14)
		local x, y = cos(a), sin(a)
		b:Stroke({
			{ u + (x * 0.3 - y) * r, v + (y * 0.3 + x) * r },
			{ u + (x * 0.42 - y * 0.42) * r, v + (y * 0.42 + x * 0.42) * r },
			{ u + (x - y * 0.3) * r, v + (y + x * 0.3) * r },
		}, { 0.012, 0.026, 0.012 }, 0xE2304A)
	end
end

local function scene(b: Any, face: Any, name: string, more: Any)
	local look = LOOKS[name] or LOOKS.neutral
	if more.lid then
		look = table.clone(look)
		local lid = look.lid or { 0, 0 }
		look.lid = { math.max(lid[1], more.lid), lid[2] * 0.4 }
	end
	local c = colours(face)
	for _, lock in c.fringe or {} do
		if lock.area then
			b:Fill(lock.area, c.under)
		else
			b:Stroke(lock.points, lock.widths, c.under)
		end
	end
	-- The corner all skin beside the picture looks at (Face.PLAIN) stays plain.
	b:Fill({ -0.89, 0.71, -0.83, 0.71, -0.83, 0.65, -0.89, 0.65 }, c.skin)
	local makeup = c.makeup and Makeup[c.makeup]
	if makeup and makeup.skin then
		makeup.skin(b, c, look)
	end
	cheeks(b, look.cheeks or 1)
	nose(b, c)
	-- Marks: one id, or a list of ids and of functions(b, c, look).
	local marks = c.marks or {}
	for _, one in if type(marks) == "table" then marks else { marks } do
		local draw = if type(one) == "function" then one else Marks[one] and Marks[one].draw
		if draw then
			draw(b, c, look)
		end
	end
	local before = makeup and makeup.lid and function(e: Any)
		makeup.lid(b, c, e)
	end
	local eyes = Eyes[c.eyes or "star"] or Eyes.star
	local rest = more.rest or function() end
	for s = -1, 1, 2 do
		rest()
		local number = if s < 0 then 1 else 2
		local kind = more.eyes or look.eyes or "open"
		if type(kind) == "table" then
			kind = kind[number]
		end
		c.layers = more.layers and more.layers[number]
		Eye.paint(b, c, eyes, look, s, kind, before)
		c.layers = nil
		brow(b, c, look, s)
	end
	rest()
	-- Her own mouth where nothing happens, and what it brings to all others: teeth, the colour of the lips, a moustache.
	local own = c.mouth and Mouths.Rows[c.mouth]
	if own then
		c.teeth, c.tooth, c.lip = own.teeth, own.tooth, own.lip or c.lip
	end
	if makeup and makeup.lips then
		c.lipColour, c.lip = makeup.lips, mix(makeup.lips, 0x3A0820, 0.4)
	end
	if look.mouth == "smile" and makeup and makeup.lips and (not own or own.line) then
		-- Lipstick needs lips: they take the place of a mouth that is only a line.
		Mouths.Rows.lips.draw(b, c, look)
	elseif own and look.mouth == "smile" then
		own.draw(b, c, look)
	else
		Mouths.Looks[look.mouth](b, c)
	end
	if own and own.over then
		own.over(b, c, look)
	end
	for _, one in look.more or {} do
		ADDS[one](b, c, eyes.at)
	end
end

function Face.paint(face: Any, name: string, side: number, ground: Any?, rest: (() -> ())?): buffer
	local b = if ground then ground:Copy() else Face.ground(face, side)
	scene(b, face, name, { rest = rest })
	return b.pixels
end

function Face.part(face: Any, name: string, side: number, x: number, y: number, wide: number, more: Any?): Any
	local scale = side / WIDE
	local b = Brush.new(
		wide,
		{ left = VIEW.left + x / scale, top = VIEW.top - y / scale, wide = wide / scale },
		face.skin or 0xFFD9BE
	)
	scene(b, face, name, more or {})
	return b
end

return Face
