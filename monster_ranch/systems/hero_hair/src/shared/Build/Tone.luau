--!native
--[[
	Tone: shades of hair that hold for every colour a player can pick. A style is drawn in one colour, and its shades are mixed
	for that one: ginger towards dark red. On white hair the same mixture is brown, on rose it is grey. So each style names its
	own colour; there the drawn shade stays as it is, and every other hair gets one of the same strength, made of itself.

		Tone.mix(w, own, before, goal, much) -> colour      instead of w.Colour.mix(before, goal, much)
		Tone.line(w, own, before, goal, much) -> colour     the same for lines between locks: on hair as dark as night they are lighter
		Tone.glint(w, own, drawn?) -> colour                a spot of light: the tip's colour where that is lighter than the hair, or a pale
		                                                    version of the hair with a breath of it (a red spot on white hair is no light)
		Tone.under(w, own, drawn, share?) -> colour                 what hangs below: the tip's colour if it is darker, or a dark of the hair
		Tone.dark(w, own, drawn, share?) -> colour          a dark of the hair with so much of its light: roots, short shaved hair
	own = the hair colour the style was drawn in, drawn = the colour it has there.
]]

local Tone = {}

local floor, sqrt = math.floor, math.sqrt

local function parts(c: number): (number, number, number)
	return floor(c / 65536), floor(c / 256) % 256, c % 256
end

local function light(c: number): number
	local r, g, b = parts(c)
	return 0.3 * r + 0.59 * g + 0.11 * b
end

-- 1: the hair she wears is the one it was drawn in; 0: another one.
local function same(a: number, b: number): number
	local r, g, l = parts(a)
	local x, y, z = parts(b)
	local far = sqrt((r - x) ^ 2 + (g - y) ^ 2 + (l - z) ^ 2)
	return math.clamp((95 - far) / 60, 0, 1)
end

-- `before` made darker until only `share` of its light is left: one step with the rules of the paint, which also turn its colour a
-- little; then straight towards a dark of that same colour. More steps of the paint would turn rose into neon violet.
local function down(w: any, before: number, share: number): number
	local goal = light(before) * share
	local step = w.Cut.shade(before, 1)
	local from, to = before, step
	if light(step) > goal then
		local h, s = w.Cut.toHsl(step)
		from, to = step, w.Cut.fromHsl(h, math.min(s, 0.55), 0.13)
	end
	local a, b = light(from), light(to)
	if a - b < 0.5 then
		return to
	end
	return w.Colour.mix(from, to, math.clamp((a - goal) / (a - b), 0, 1))
end

local function mixed(w: any, own: number, before: number, goal: number, much: number, line: boolean): number
	local drawn = w.Colour.mix(before, goal, much)
	local near = same(w.colours.hair, own)
	if near >= 1 then
		return drawn
	end
	-- How much light the drawn shade takes from its own colour; on dark hair a little more, or nobody sees it.
	local share = math.clamp(light(w.Colour.mix(own, goal, much)) / math.max(light(own), 1), 0.3, 0.9)
	local out
	local lit = light(before)
	if line and lit < 62 then
		out = w.Colour.mix(before, 0xA79CF0, 0.3)
	else
		if line then
			share = math.min(share, 0.62)
		end
		out = down(w, before, share)
	end
	return if near > 0 then w.Colour.mix(out, drawn, near) else out
end

function Tone.mix(w: any, own: number, before: number, goal: number, much: number): number
	return mixed(w, own, before, goal, much, false)
end

function Tone.line(w: any, own: number, before: number, goal: number, much: number): number
	return mixed(w, own, before, goal, much, true)
end

local function near(w: any, own: number, drawn: number, other: number): number
	local much = same(w.colours.hair, own)
	return if much > 0 then w.Colour.mix(other, drawn, much) else other
end

function Tone.glint(w: any, own: number, drawn: number?): number
	local c = w.colours
	local from, tip = light(c.hair), light(c.tip)
	local out = if tip > from + 12 then c.tip else w.Colour.mix(w.Cut.lit(c.hair, 0.12), c.tip, 0.24)
	return if drawn then near(w, own, drawn, out) else out
end

function Tone.under(w: any, own: number, drawn: number, share: number?): number
	local c = w.colours
	local from, tip = light(c.hair), light(c.tip)
	return near(
		w,
		own,
		drawn,
		if tip < from - 25 or from < 60 and tip > from + 25 then c.tip else down(w, c.hair, share or 0.45)
	)
end

function Tone.dark(w: any, own: number, drawn: number, share: number?): number
	return near(w, own, drawn, down(w, w.colours.hair, share or 0.42))
end

return Tone
