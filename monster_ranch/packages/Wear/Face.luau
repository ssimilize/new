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

function Face.uv(x: number, y: number): (number, number)
	return (-x - VIEW.left) / WIDE, (VIEW.top - y) / WIDE
end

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

local function brow(b: Any, c: Any, look: Any, side: number)
	local row = Brows[c.brows or "soft"] or Brows.soft
	local eyes = Eyes[c.eyes or "star"] or Eyes.star
	local lift, turn = Eye.brow(eyes, side)
	if look.brow then
		lift, turn = lift + look.brow[1], turn + look.brow[2]
	end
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
	for s = -1, 1, 2 do
		local kind = look.eyes or "open"
		if type(kind) == "table" then
			kind = if s < 0 then kind[1] else kind[2]
		end
		Eye.paint(b, c, eyes, look, s, kind, before)
		brow(b, c, look, s)
	end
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
	return b.pixels
end

return Face
